/**
 * @format
 * Prose-safe tagging use case: page through every alias with no prose_safe
 * verdict, tag each via the model, and write the verdict back. Resumable: each
 * page re-queries the untagged set, which shrinks as verdicts are written, so a
 * crashed run picks up where it stopped. One failed alias does not stop the
 * rest; a page where every alias failed aborts the run.
 */
import type { IAliasProseSafeRepository } from '@tucaken/db/contracts';
import type { AliasItem, ProseSafeTagger } from '../ai/outputs/agents/ProseSafeTagger.js';
import { verdictToProseSafe } from '../ai/outputs/agents/ProseSafeTagger.js';
import type { JobLog } from '../composition.js';

export interface TagProseSafeDeps {
    readonly aliases: IAliasProseSafeRepository;
    readonly tagger:  Pick<ProseSafeTagger, 'tag'>;
    readonly log:     JobLog;
}

export interface TagProseSafeOptions {
    /** Aliases tagged in parallel. */
    readonly concurrency: number;
    /** Aliases fetched per page. */
    readonly batchSize:   number;
}

export interface TagCounts {
    yes: number;
    no: number;
    maybe: number;
    errors: number;
}

const emptyTagCounts = (): TagCounts => ({ yes: 0, no: 0, maybe: 0, errors: 0 });

/** Tag one page with a worker pool of size `concurrency`. */
const tagBatch = async (deps: TagProseSafeDeps, items: AliasItem[], concurrency: number): Promise<TagCounts> => {
    const { aliases, tagger, log } = deps;
    const counts = emptyTagCounts();
    let cursor = 0;
    const worker = async (): Promise<void> => {
        while (cursor < items.length) {
            const i = cursor++;
            const item = items[i];
            try {
                const { verdict, reasoning } = await tagger.tag(item);
                await aliases.setProseSafe(item.alias, verdictToProseSafe(verdict));
                if (verdict === 'yes') counts.yes++;
                else if (verdict === 'no') counts.no++;
                else counts.maybe++;
                if ((counts.yes + counts.no + counts.maybe) % 50 === 0) {
                    log.info({ done: counts.yes + counts.no + counts.maybe, total: items.length, ...counts }, 'prose-tag.progress');
                }
                if (i < 3 || verdict === 'maybe') log.debug({ alias: item.alias, verdict, reasoning }, 'prose-tag.row');
            } catch (err) {
                counts.errors++;
                log.warn({ alias: item.alias, err: String(err) }, 'prose-tag.row_failed');
            }
        }
    };
    await Promise.all(Array.from({ length: Math.min(concurrency, items.length) }, worker));
    return counts;
};

/** Tag every untagged alias; returns the totals across all pages. */
export const runProseSafeTagging = async (deps: TagProseSafeDeps, opts: TagProseSafeOptions): Promise<TagCounts> => {
    const total = emptyTagCounts();
    for (;;) {
        const rows = await deps.aliases.listUntagged(opts.batchSize);
        if (rows.length === 0) break;
        deps.log.info({ batch: rows.length }, 'prose-tag.batch.start');
        const counts = await tagBatch(deps, rows.map((r) => ({ alias: r.alias, canonical: r.canonical, category: r.category })), opts.concurrency);
        total.yes += counts.yes; total.no += counts.no; total.maybe += counts.maybe; total.errors += counts.errors;
        deps.log.info({ batch: rows.length, ...counts, total }, 'prose-tag.batch.complete');
        if (counts.errors === rows.length) {
            deps.log.error({}, 'prose-tag.batch.all_failed_abort');
            break;
        }
    }
    deps.log.info({ ...total }, 'prose-tag.complete');
    return total;
};
