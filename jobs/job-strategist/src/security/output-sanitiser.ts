/**
 * @format
 * Output Sanitiser — Deprecated Facade
 *
 * ⚠️  DEPRECATED: This module is a compatibility shim. All consumers
 * should import `OutputSanitiser` from `@tucaken/ai-shared`
 * (or `@tucaken/ai-shared`).
 *
 * Preserved temporarily for any transient imports during migration.
 * Will be removed in the next cleanup pass.
 */

import { OutputSanitiser } from '@tucaken/ai-shared';

const _sanitiser = new OutputSanitiser();

/**
 * @deprecated Use `new OutputSanitiser().sanitise()` from `@tucaken/ai-shared`.
 */
export function sanitiseOutput(raw: string): string {
    return _sanitiser.sanitise(raw);
}
