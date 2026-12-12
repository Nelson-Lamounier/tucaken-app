/** @format */
import { describe, it, expect, jest, beforeEach } from '@jest/globals';

const send = jest.fn<(command: { input: { modelId: string; body: Uint8Array } }) => Promise<{ body: Uint8Array }>>();

jest.mock('@aws-sdk/client-bedrock-runtime', () => ({
    BedrockRuntimeClient: jest.fn(() => ({ send })),
    InvokeModelCommand: jest.fn((input: unknown) => ({ input })),
}));

import { createTitanTextEmbedder, TITAN_TEXT_EMBED_MODEL_ID } from './titan-text-embedder';

const reply = (body: object): { body: Uint8Array } => ({ body: Buffer.from(JSON.stringify(body)) });

describe('createTitanTextEmbedder', () => {
    beforeEach(() => {
        send.mockReset();
    });

    it('sends the text at the configured dimension, normalised, and returns the token count', async () => {
        send.mockResolvedValue(reply({ embedding: [0.1, 0.2], inputTextTokenCount: 7 }));
        const out = await createTitanTextEmbedder('eu-west-1', 512)('hello');

        expect(out).toEqual({ embedding: [0.1, 0.2], inputTokens: 7 });
        const { input } = send.mock.calls[0][0];
        expect(input.modelId).toBe(TITAN_TEXT_EMBED_MODEL_ID);
        expect(JSON.parse(Buffer.from(input.body).toString('utf-8'))).toEqual({
            inputText: 'hello', dimensions: 512, normalize: true,
        });
    });

    it('reports zero tokens when Bedrock omits the count', async () => {
        send.mockResolvedValue(reply({ embedding: [1] }));
        expect((await createTitanTextEmbedder('eu-west-1', 1024)('x')).inputTokens).toBe(0);
    });
});
