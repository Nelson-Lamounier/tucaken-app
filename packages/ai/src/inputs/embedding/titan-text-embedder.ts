/**
 * @format
 * Single-shot Titan Text Embeddings v2 call that also reports the input token
 * count, for callers that book their own usage (e.g. the resume jobs, which
 * attribute embedding spend to an import). Unlike `TitanEmbeddingProvider` it
 * neither truncates nor retries, and books nothing itself.
 */
import {
    BedrockRuntimeClient,
    InvokeModelCommand,
} from '@aws-sdk/client-bedrock-runtime';

export const TITAN_TEXT_EMBED_MODEL_ID = 'amazon.titan-embed-text-v2:0';

export interface TextEmbedding {
    readonly embedding:   number[];
    readonly inputTokens: number;
}

export type TextEmbedder = (text: string) => Promise<TextEmbedding>;

/** Build an embedder over one Bedrock client in `region`, at `dimension` dimensions. */
export const createTitanTextEmbedder = (region: string, dimension: number): TextEmbedder => {
    const client = new BedrockRuntimeClient({ region });
    return async (text: string): Promise<TextEmbedding> => {
        const command = new InvokeModelCommand({
            modelId:     TITAN_TEXT_EMBED_MODEL_ID,
            contentType: 'application/json',
            accept:      'application/json',
            body: Buffer.from(JSON.stringify({
                inputText:  text,
                dimensions: dimension,
                normalize:  true,
            })),
        });
        const response = await client.send(command);
        const parsed = JSON.parse(Buffer.from(response.body).toString('utf-8')) as {
            embedding:            number[];
            inputTextTokenCount?: number;
        };
        return {
            embedding:   parsed.embedding,
            inputTokens: parsed.inputTextTokenCount ?? 0,
        };
    };
};
