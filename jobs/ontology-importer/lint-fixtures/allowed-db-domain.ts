/** @format */
// Must PASS: a repointed job may use @tucaken/db's published subpaths
// (domain types, contracts) — only deep imports into db/src are forbidden.
import type { RawImportEntry } from '@tucaken/db/domain/ontology-import';
import type { IAliasProseSafeRepository } from '@tucaken/db/contracts';

export type Fixture = [RawImportEntry, IAliasProseSafeRepository];
