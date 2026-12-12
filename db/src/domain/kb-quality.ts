/** @format */

/**
 * Minimal per-chunk view for quality scoring. Two interchangeable shapes:
 * an in-memory RawChunk (carries `content`) or a lite DB row loaded via
 * IVectorStore.loadQualityInputs (carries `contentChars` from char_length,
 * so the full corpus can be scored without shipping chunk content).
 */
export type KbQualityInput = {
    readonly filePath: string;
    readonly tags?: readonly string[];
    readonly fileType?: string;
    readonly skills?: readonly string[];
} & ({ readonly content: string } | { readonly contentChars: number });
