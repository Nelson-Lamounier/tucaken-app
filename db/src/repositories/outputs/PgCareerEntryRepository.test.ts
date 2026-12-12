/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import type { Pool } from 'pg';

import type { CareerEntryWrite } from '../../contracts/outputs/resume-import';
import { careerIdentityKey, PgCareerEntryRepository } from './PgCareerEntryRepository';

interface Call { sql: string; params: unknown[] }

const makeClient = (opts: { failOnInsert?: boolean } = {}) => {
    const calls: Call[] = [];
    let inserted = 0;
    const query = jest.fn(async (sql: unknown, params?: unknown[]) => {
        const text = String(sql);
        calls.push({ sql: text, params: params ?? [] });
        if (text.includes('INSERT INTO user_career_history')) {
            if (opts.failOnInsert) throw new Error('boom');
            inserted += 1;
            return { rows: [{ id: `id-${inserted}` }] };
        }
        return { rows: [] };
    });
    return { calls, client: { query, release: jest.fn() } };
};

const repoOver = (client: unknown): PgCareerEntryRepository =>
    new PgCareerEntryRepository({ connect: jest.fn(async () => client) } as unknown as Pool);

describe('careerIdentityKey', () => {
    it('normalises case and whitespace for experience company+title', () => {
        expect(careerIdentityKey('experience', { company: '  Amazon  Web Services ', title: 'ENGINEER ' }))
            .toBe('amazon web services|engineer');
    });

    it('keys each entry type on its identity fields', () => {
        expect(careerIdentityKey('education', { degree: 'BSc', institution: 'CCT' })).toBe('bsc|cct');
        expect(careerIdentityKey('certification', { name: 'AWS DevOps Pro' })).toBe('aws devops pro');
        expect(careerIdentityKey('skill', { category: 'Kubernetes & GitOps' })).toBe('kubernetes & gitops');
        expect(careerIdentityKey('project', { name: 'Platform' })).toBe('platform');
        expect(careerIdentityKey('achievement', { achievement: 'Did X' })).toBe('did x');
    });

    it('returns null when identity fields are blank or the type is unknown', () => {
        expect(careerIdentityKey('experience', { company: ' ', title: '' })).toBeNull();
        expect(careerIdentityKey('certification', {})).toBeNull();
        expect(careerIdentityKey('mystery', { name: 'x' })).toBeNull();
    });
});

describe('PgCareerEntryRepository.replaceForImport', () => {
    const entries: CareerEntryWrite[] = [
        { entryType: 'experience', rawData: { company: 'AWS', title: 'Associate', period: '2022 -' }, displayOrder: 0 },
        { entryType: 'skill', rawData: { category: 'Kubernetes & GitOps', skills: ['kubeadm'] }, displayOrder: 0 },
        { entryType: 'certification', rawData: { name: 'AWS DevOps Pro', year: '2025', issuer: 'AWS' }, displayOrder: 0 },
    ];

    it('runs one transaction: import-scoped delete, identity deletes, inserts, ledger update', async () => {
        const { calls, client } = makeClient();
        const ids = await repoOver(client).replaceForImport('user-1', 'import-1', entries);

        expect(ids).toEqual(['id-1']);
        const sqls = calls.map((c) => c.sql);
        expect(sqls[0]).toBe('BEGIN');
        expect(sqls[sqls.length - 1]).toBe('COMMIT');

        const importDelete = calls.find((c) => c.sql.includes('import_id = $2::uuid') && c.sql.startsWith('DELETE'));
        expect(importDelete?.params).toEqual(['user-1', 'import-1']);

        const identityDeletes = calls.filter((c) => c.sql.includes('= ANY($3::text[])'));
        expect(identityDeletes.map((c) => c.params[1]).sort()).toEqual(['certification', 'experience', 'skill']);
        const expDelete = identityDeletes.find((c) => c.params[1] === 'experience');
        expect(expDelete?.params[2]).toEqual(['aws|associate']);

        const lastDeleteIdx = sqls.reduce((acc, s, i) => (s.startsWith('DELETE') ? i : acc), -1);
        const firstInsertIdx = sqls.findIndex((s) => s.includes('INSERT INTO user_career_history'));
        expect(lastDeleteIdx).toBeLessThan(firstInsertIdx);

        const ledger = calls.find((c) => c.sql.includes('UPDATE resume_imports'));
        expect(ledger?.params).toEqual([['id-1'], 'import-1']);
    });

    it('skips identity deletion for blank-identity entries but still inserts them', async () => {
        const { calls, client } = makeClient();
        await repoOver(client).replaceForImport('user-1', 'import-1', [
            { entryType: 'achievement', rawData: { achievement: '   ' }, displayOrder: 0 },
        ]);

        expect(calls.some((c) => c.sql.includes('= ANY($3::text[])'))).toBe(false);
        expect(calls.some((c) => c.sql.includes('INSERT INTO user_career_history'))).toBe(true);
    });

    it('rolls back and rethrows when a statement fails, then releases the client', async () => {
        const { calls, client } = makeClient({ failOnInsert: true });
        await expect(repoOver(client).replaceForImport('user-1', 'import-1', entries)).rejects.toThrow('boom');
        expect(calls.map((c) => c.sql)).toContain('ROLLBACK');
        expect(calls.map((c) => c.sql)).not.toContain('COMMIT');
        expect(client.release).toHaveBeenCalled();
    });

    it('times the reconcile step and each insert through the injected timer', async () => {
        const { client } = makeClient();
        const ops: string[] = [];
        await repoOver(client).replaceForImport('user-1', 'import-1', entries, (op) => {
            ops.push(op);
            return () => undefined;
        });
        expect(ops).toEqual(['reconcile_career', 'insert_career', 'insert_career', 'insert_career']);
    });
});
