/**
 * @format
 * Composition root for the skill vocabulary import Job (spec 001, US1).
 *
 * Sources (research D7/D7a — O*NET dropped):
 *   - curated:              the project's engineering vocabulary (PRIMARY)
 *   - technology_ontology:  the curated tech canonicals, derived into skills
 *
 * Env (contracts/skill-importer.md): PG_*, AWS_REGION, SKILL_IMPORT_SOURCES,
 * DRY_RUN (=1 → fetch + count, write nothing), DEDUP_AUTO_MERGE_THRESHOLD,
 * DEDUP_REVIEW_FLOOR. Reference data — global, no RLS.
 *
 * Exit: 0 = complete (per-entry skips are non-fatal), 1 = fatal (env/DB/Bedrock).
 */
import { join } from 'node:path';

import { bootstrapK8sObservability, pushFinalMetrics } from '@tucaken/platform';
import { TitanEmbeddingProvider } from '@tucaken/ai';
import {
    OntologyImportRunRepository,
    PgCuratedTechnologyReader,
    SkillOntologyRepository,
    SkillOntologyWriteRepository,
} from '@tucaken/db';

import { createJobPool, type JobPool, type PgEnv } from './composition.js';
import { runSkillImport } from './controllers/import-skills.controller.js';
import { CuratedSkillSource } from './sources/CuratedSkillSource.js';
import { TechnologyDerivedSkillSource } from './sources/TechnologyDerivedSkillSource.js';
import type { SkillSource } from './sources/SkillSource.js';

const obs = bootstrapK8sObservability({ serviceName: 'skill-import' });
const log = obs.logger;

/** The resolver index is vector(1024); the backfill must match. */
const EMBEDDING_DIMENSION = 1024;

const requireEnv = (name: string): string => {
    const v = process.env[name];
    if (!v) throw new Error(`Missing required env var: ${name}`);
    return v;
};

const pgEnv = (): PgEnv => ({
    host: requireEnv('PG_HOST'), port: Number.parseInt(process.env['PG_PORT'] ?? '5432', 10),
    database: requireEnv('PG_DATABASE'), user: requireEnv('PG_USER'), password: requireEnv('PG_PASSWORD'),
});

/** Build the enabled sources from SKILL_IMPORT_SOURCES (default: both). */
const buildSources = (pool: JobPool, enabled: ReadonlySet<string>): SkillSource[] => {
    const sources: SkillSource[] = [];
    if (enabled.has('curated')) sources.push(new CuratedSkillSource(join(__dirname, '../data/curated-skills.json')));
    if (enabled.has('technology_ontology')) {
        const reader = new PgCuratedTechnologyReader(pool);
        sources.push(new TechnologyDerivedSkillSource(() => reader.listCuratedTechnologies()));
    }
    return sources;
};

const main = async (): Promise<void> => {
    const pool = createJobPool(pgEnv(), 'skill-import', 3);
    const dryRun = process.env['DRY_RUN'] === '1';
    const region = process.env['AWS_REGION'] ?? process.env['AWS_DEFAULT_REGION'] ?? 'eu-west-1';
    const enabled = new Set((process.env['SKILL_IMPORT_SOURCES'] ?? 'curated,technology_ontology').split(',').map((s) => s.trim()));

    log.info({ event: 'skill_import.start', dryRun, sources: [...enabled] }, 'starting skill vocabulary import');
    try {
        const { counts, embedded } = await runSkillImport(
            {
                runs: new OntologyImportRunRepository(pool),
                write: new SkillOntologyWriteRepository(pool),
                skills: new SkillOntologyRepository(pool),
                embedder: new TitanEmbeddingProvider(region, EMBEDDING_DIMENSION),
                log,
            },
            {
                sources: buildSources(pool, enabled),
                dryRun,
                autoMergeThreshold: Number.parseFloat(process.env['DEDUP_AUTO_MERGE_THRESHOLD'] ?? '0.85'),
                reviewFloor:        Number.parseFloat(process.env['DEDUP_REVIEW_FLOOR'] ?? '0.70'),
            },
        );
        log.info({ event: 'skill_import.complete', dryRun, counts, embedded }, `imported ${counts.entriesInserted} canonical(s), ${counts.aliasMerges} alias(es); embedded ${embedded}`);
    } finally {
        await pool.end().catch(() => { /* best-effort drain */ });
        await pushFinalMetrics(obs.registry, 'skill-import', 'global').catch(() => { /* best-effort */ });
        await obs.shutdown().catch(() => { /* flush spans */ });
    }
};

main().then(() => process.exit(0)).catch((err) => { log.error({ err }, 'skill_import.failed'); process.exit(1); });
