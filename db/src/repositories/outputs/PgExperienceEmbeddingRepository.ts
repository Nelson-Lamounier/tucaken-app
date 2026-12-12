/** @format */
import type { Pool } from 'pg';

import type { ExperienceEmbeddingWrite, IExperienceEmbeddingRepository } from '../../contracts/outputs/resume-import';

/** experience_embeddings: content-hash dedupe check and chunk insert. */
export class PgExperienceEmbeddingRepository implements IExperienceEmbeddingRepository {
    constructor(private readonly pool: Pool) {}

    async hasChunk(careerEntryId: string, contentHash: string): Promise<boolean> {
        const exists = await this.pool.query<{ id: string }>(
            `SELECT id FROM experience_embeddings
        WHERE career_entry_id = $1::uuid AND content_hash = $2`,
            [careerEntryId, contentHash],
        );
        return exists.rows[0] !== undefined;
    }

    async insert(write: ExperienceEmbeddingWrite): Promise<void> {
        await this.pool.query(
            `INSERT INTO experience_embeddings
             (user_id, career_entry_id, chunk_type, content, content_hash, embedding, metadata)
       VALUES ($1::uuid, $2::uuid, $3, $4, $5, $6::vector, $7)`,
            [
                write.userId,
                write.careerEntryId,
                write.chunkType,
                write.content,
                write.contentHash,
                JSON.stringify(write.embedding),
                JSON.stringify(write.metadata),
            ],
        );
    }
}
