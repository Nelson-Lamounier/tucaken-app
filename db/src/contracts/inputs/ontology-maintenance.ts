/**
 * @format
 * Contracts for the ontology-importer's maintenance reads and writes outside
 * the import-run repositories: the prose-safe alias tagging pass and the
 * curated technology rows the skill import derives from.
 */

/** A technology alias with no prose_safe verdict yet, plus its canonical. */
export interface UntaggedAlias {
    readonly alias:     string;
    readonly canonical: string;
    readonly category:  string;
}

/** technology_aliases.prose_safe: list the untagged, record a verdict. */
export interface IAliasProseSafeRepository {
    /** Untagged aliases, shortest first, at most `limit`. */
    listUntagged(limit: number): Promise<UntaggedAlias[]>;
    /** true = prose-safe, false = structured-only, null = unclassified. */
    setProseSafe(alias: string, proseSafe: boolean | null): Promise<void>;
}

/** An active curated technology with its aliases. */
export interface CuratedTechnologyRow {
    readonly canonical_name: string;
    readonly category:       string;
    readonly aliases:        readonly string[];
}

/** The curated technology_ontology rows the skill vocabulary derives from. */
export interface ICuratedTechnologyReader {
    listCuratedTechnologies(): Promise<CuratedTechnologyRow[]>;
}
