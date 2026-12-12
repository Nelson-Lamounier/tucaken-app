/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Covers the resume-import job's writes: import status + extras, terminal
 * failure, gap report; the career-entry transaction and enrichment statuses;
 * experience-embedding dedupe; and the search-result cache.
 */
import { randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, unitVector, type TestUser } from '../../client/test-fixtures';
import { PgCareerEntryRepository } from './PgCareerEntryRepository';
import { PgExperienceEmbeddingRepository } from './PgExperienceEmbeddingRepository';
import { PgResumeImportRepository } from './PgResumeImportRepository';
import { PgSearchCacheStore } from './PgSearchCacheStore';

describe('resume-import repositories (integration)', () => {
    const pool = testPool();
    const imports = new PgResumeImportRepository(pool);
    const careers = new PgCareerEntryRepository(pool);
    const embeddings = new PgExperienceEmbeddingRepository(pool);
    let user: TestUser;

    const newImport = async (): Promise<string> => {
        const { rows } = await pool.query<{ id: string }>(
            `INSERT INTO resume_imports (user_id, s3_key, original_filename, content_type, file_size_bytes)
             VALUES ($1, 'k', 'cv.pdf', 'application/pdf', 1) RETURNING id`,
            [user.id],
        );
        return rows[0].id;
    };

    beforeAll(async () => {
        user = await createTestUser(pool);
    });

    afterAll(async () => {
        await user.cleanup();
        await pool.end();
    });

    it('updates status with only the extras given, then records failure and the gap report', async () => {
        const importId = await newImport();
        await imports.updateStatus(importId, 'extracting_career', 'Extracting', {
            rawExtractedText: 'text', extractionMethod: 'mammoth',
        });
        let row = (await pool.query(`SELECT * FROM resume_imports WHERE id = $1`, [importId])).rows[0];
        expect(row.status).toBe('extracting_career');
        expect(row.raw_extracted_text).toBe('text');
        expect(row.extraction_method).toBe('mammoth');
        expect(row.completed_at).toBeNull();

        await imports.saveGapReport(importId, JSON.stringify({ report: { perRole: [] } }));
        await imports.markFailed(importId, 'PIPELINE_ERROR', JSON.stringify({ message: 'x' }));
        row = (await pool.query(`SELECT * FROM resume_imports WHERE id = $1`, [importId])).rows[0];
        expect(row.gap_report).toEqual({ report: { perRole: [] } });
        expect(row.gap_report_generated_at).not.toBeNull();
        expect(row.status).toBe('failed');
        expect(row.error_code).toBe('PIPELINE_ERROR');
        expect(row.error_details).toEqual({ message: 'x' });
        expect(row.completed_at).not.toBeNull();
    });

    it('replaces a prior import\'s matching entries but keeps the ones the new resume omits', async () => {
        const first = await newImport();
        await careers.replaceForImport(user.id, first, [
            { entryType: 'experience', rawData: { company: 'AWS', title: 'Engineer' }, displayOrder: 0 },
            { entryType: 'experience', rawData: { company: 'Old Co', title: 'Dev' }, displayOrder: 1 },
        ]);
        const second = await newImport();
        const ids = await careers.replaceForImport(user.id, second, [
            { entryType: 'experience', rawData: { company: ' aws ', title: 'ENGINEER' }, displayOrder: 0 },
        ]);

        const { rows } = await pool.query<{ import_id: string; company: string }>(
            `SELECT import_id, raw_data->>'company' AS company FROM user_career_history WHERE user_id = $1 ORDER BY company`,
            [user.id],
        );
        expect(rows).toEqual([
            { import_id: second, company: ' aws ' },
            { import_id: first, company: 'Old Co' },
        ]);
        const ledger = await pool.query(`SELECT career_entries_created FROM resume_imports WHERE id = $1`, [second]);
        expect(ledger.rows[0].career_entries_created).toEqual(ids);
        expect(await careers.listExperienceEntries(second, user.id)).toEqual([
            { id: ids[0], raw_data: { company: ' aws ', title: 'ENGINEER' } },
        ]);
    });

    it('walks an entry through the enrichment statuses and counts completed ones', async () => {
        const importId = await newImport();
        const [id] = await careers.replaceForImport(user.id, importId, [
            { entryType: 'experience', rawData: { company: 'Enrich Co', title: 'SRE' }, displayOrder: 0 },
        ]);
        const status = async () => (await pool.query(
            `SELECT enrichment_status, enrichment_skipped_reason, enriched_data FROM user_career_history WHERE id = $1`, [id],
        )).rows[0];

        const before = await careers.countEnrichedExperience(user.id);
        await careers.markEnriching(id);
        expect((await status()).enrichment_status).toBe('enriching');
        await careers.markEnrichmentSkipped(id, 'no_search_results');
        expect(await status()).toMatchObject({ enrichment_status: 'skipped', enrichment_skipped_reason: 'no_search_results' });
        await careers.markEnrichmentFailed(id);
        expect((await status()).enrichment_status).toBe('failed');
        await careers.markEnrichmentComplete(id, JSON.stringify({ careerLevel: 'senior' }));
        expect(await status()).toMatchObject({ enrichment_status: 'complete', enriched_data: { careerLevel: 'senior' } });
        expect(await careers.countEnrichedExperience(user.id)).toBe(before + 1);
    });

    it('dedupes experience embeddings by content hash per entry', async () => {
        const importId = await newImport();
        const [entryId] = await careers.replaceForImport(user.id, importId, [
            { entryType: 'experience', rawData: { company: 'Embed Co', title: 'Dev' }, displayOrder: 0 },
        ]);
        expect(await embeddings.hasChunk(entryId, 'h1')).toBe(false);
        await embeddings.insert({
            userId: user.id, careerEntryId: entryId, chunkType: 'role_description',
            content: 'Dev at Embed Co', contentHash: 'h1', embedding: unitVector(3), metadata: { title: 'Dev' },
        });
        expect(await embeddings.hasChunk(entryId, 'h1')).toBe(true);
        expect(await embeddings.hasChunk(entryId, 'h2')).toBe(false);
    });

    it('caches search results with a TTL, counts hits, and refreshes on upsert', async () => {
        const cache = new PgSearchCacheStore<{ url: string }>(pool);
        const hash = `it-${randomUUID()}`;
        try {
            expect(await cache.getFresh(hash, 7)).toBeNull();
            await cache.upsert(hash, 'q', 5, [{ url: 'a' }]);
            expect(await cache.getFresh(hash, 7)).toEqual([{ url: 'a' }]);
            await cache.recordHit(hash);
            await cache.upsert(hash, 'q2', 5, [{ url: 'b' }]);
            const row = (await pool.query(`SELECT query_text, hit_count FROM tavily_cache WHERE query_hash = $1`, [hash])).rows[0];
            expect(row).toEqual({ query_text: 'q2', hit_count: 0 });
            await pool.query(`UPDATE tavily_cache SET fetched_at = NOW() - interval '8 days' WHERE query_hash = $1`, [hash]);
            expect(await cache.getFresh(hash, 7)).toBeNull();
        } finally {
            await pool.query(`DELETE FROM tavily_cache WHERE query_hash = $1`, [hash]);
        }
    });
});
