/** @format */
import { describe, it, expect, jest } from '@jest/globals';
import type { UntaggedAlias } from '@tucaken/db/contracts';
import type { AliasItem, ProseSafeResult } from '../../ai/outputs/agents/ProseSafeTagger.js';
import { runProseSafeTagging, type TagProseSafeDeps } from '../tag-prose-safe.controller.js';

const log = { debug: jest.fn(), info: jest.fn(), warn: jest.fn(), error: jest.fn() };
const row = (alias: string): UntaggedAlias => ({ alias, canonical: alias, category: 'language' });

/** An in-memory alias table mirroring the SQL: an alias stays untagged until it gets a non-null verdict. */
const aliasTable = (aliases: string[]): TagProseSafeDeps['aliases'] & { written: Map<string, boolean | null> } => {
    const written = new Map<string, boolean | null>();
    return {
        written,
        listUntagged: jest.fn(async (limit: number) =>
            aliases.filter((a) => (written.get(a) ?? null) === null).slice(0, limit).map(row)),
        setProseSafe: jest.fn(async (alias: string, value: boolean | null) => { written.set(alias, value); }),
    };
};

describe('runProseSafeTagging', () => {
    it('pages through every untagged alias, writing each verdict, and totals them', async () => {
        const aliases = aliasTable(['kubernetes', 'go', 'react']);
        const verdicts: Record<string, ProseSafeResult> = {
            kubernetes: { verdict: 'yes', reasoning: '' },
            go: { verdict: 'no', reasoning: '' },
            react: { verdict: 'no', reasoning: '' },
        };
        const tagger = { tag: jest.fn(async (item: AliasItem) => verdicts[item.alias]) };

        const total = await runProseSafeTagging({ aliases, tagger, log }, { concurrency: 2, batchSize: 2 });

        expect(total).toEqual({ yes: 1, no: 2, maybe: 0, errors: 0 });
        expect(Object.fromEntries(aliases.written)).toEqual({ kubernetes: true, go: false, react: false });
        expect(aliases.listUntagged).toHaveBeenCalledWith(2);
    });

    it('stops when every alias on a page fails, so a dead model cannot loop forever', async () => {
        const aliases = aliasTable(['a', 'b']);
        const tagger = { tag: jest.fn(async (): Promise<ProseSafeResult> => { throw new Error('throttled'); }) };

        const total = await runProseSafeTagging({ aliases, tagger, log }, { concurrency: 2, batchSize: 10 });

        expect(total).toEqual({ yes: 0, no: 0, maybe: 0, errors: 2 });
        expect(aliases.setProseSafe).not.toHaveBeenCalled();
        expect(aliases.listUntagged).toHaveBeenCalledTimes(1);
        expect(log.error).toHaveBeenCalledWith({}, 'prose-tag.batch.all_failed_abort');
    });
});
