/**
 * @format
 * Runs against the local stack: `just stack-up && just db-it`.
 * Loads a user's project evidence: archived projects excluded, case-study
 * rows mapped, and repo evidence joined through the component links.
 */
import { randomInt, randomUUID } from 'node:crypto';

import { afterAll, beforeAll, describe, expect, it } from '@jest/globals';

import { testPool } from '../../client/test-pool';
import { createTestUser, type TestUser } from '../../client/test-fixtures';
import { RdsProjectEvidenceRepository } from './RdsProjectEvidenceRepository';

describe('RdsProjectEvidenceRepository (integration)', () => {
    const pool = testPool();
    let user: TestUser;
    let projectId: string;
    let repoName: string;

    const one = async (sql: string, params: unknown[]): Promise<string> =>
        (await pool.query<{ id: string }>(sql, params)).rows[0].id;

    beforeAll(async () => {
        user = await createTestUser(pool);
        repoName = `it-owner/it-${randomUUID()}`;
        projectId = await one(
            `INSERT INTO projects (user_id, slug, name, tagline) VALUES ($1, $2, 'Live', 'tag') RETURNING id`,
            [user.id, `it-${randomUUID()}`],
        );
        await one(
            `INSERT INTO projects (user_id, slug, name, status) VALUES ($1, $2, 'Old', 'archived') RETURNING id`,
            [user.id, `it-${randomUUID()}`],
        );
        const componentId = await one(
            `INSERT INTO project_components (user_id, project_id, name, kind) VALUES ($1, $2, 'api', 'backend') RETURNING id`,
            [user.id, projectId],
        );
        const repositoryId = await one(
            `INSERT INTO repositories (user_id, provider, full_name, github_repo_id) VALUES ($1, 'github', $2, $3) RETURNING id`,
            [user.id, repoName, randomInt(1, 2 ** 47)],
        );
        await pool.query(
            `INSERT INTO project_repositories (user_id, project_component_id, repository_id) VALUES ($1, $2, $3)`,
            [user.id, componentId, repositoryId],
        );
        await pool.query(
            `INSERT INTO project_decisions (user_id, project_id, title, decision) VALUES ($1, $2, 'Use PG', 'yes')`,
            [user.id, projectId],
        );
        await pool.query(`INSERT INTO project_tags (user_id, project_id, tag) VALUES ($1, $2, 'infra')`, [user.id, projectId]);
        const techId = (await pool.query<{ id: string }>(`SELECT id FROM technology_ontology LIMIT 1`)).rows[0].id;
        await pool.query(
            `INSERT INTO technology_evidence (user_id, repo_full_name, commit_sha, raw_name, source_layer,
                                              file_path, extracted_at_ontology_version, technology_id, line_start)
             VALUES ($1, $2, 'sha', 'pg', 'syft', 'package.json', 1, $3, 4)`,
            [user.id, repoName, techId],
        );
    });

    afterAll(async () => {
        await user.cleanup();
        await pool.end();
    });

    it('loads non-archived projects with their rows, repos and repo evidence', async () => {
        const input = await new RdsProjectEvidenceRepository(pool).load(user.id);

        expect(input.projects).toEqual([{ id: projectId, name: 'Live', tagline: 'tag', pitch: null, repos: [repoName] }]);
        expect(input.components).toEqual([expect.objectContaining({ projectId, name: 'api', kind: 'backend' })]);
        expect(input.decisions).toEqual([expect.objectContaining({ projectId, title: 'Use PG', decision: 'yes', context: null })]);
        expect(input.tags).toEqual([{ projectId, tag: 'infra' }]);
        expect(input.repoEvidence).toEqual([
            expect.objectContaining({ projectId, source: 'tech_evidence', rawName: 'pg', fileLine: 'package.json:4' }),
        ]);
    });
});
