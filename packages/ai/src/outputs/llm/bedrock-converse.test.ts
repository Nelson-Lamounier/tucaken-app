/** @format */
import { describe, it, expect, jest } from '@jest/globals';

const send = jest.fn<(command: { input: Record<string, unknown> }) => Promise<Record<string, unknown>>>();

jest.mock('@aws-sdk/client-bedrock-runtime', () => ({
    BedrockRuntimeClient: jest.fn(() => ({ send })),
    ConverseCommand: jest.fn((input: unknown) => ({ input })),
}));

import { createBedrockConverse, type ConverseToolRequest } from './bedrock-converse';

describe('createBedrockConverse', () => {
    it('sends the request under the given model and returns the response', async () => {
        const reply = { output: { message: { content: [{ toolUse: { name: 'tag_alias', input: { prose_safe: 'yes' } } }] } } };
        send.mockResolvedValue(reply);
        const request: ConverseToolRequest = {
            system: [{ text: 'sys' }],
            messages: [{ role: 'user', content: [{ text: 'Alias: go' }] }],
            toolConfig: {
                tools: [{ toolSpec: { name: 'tag_alias', description: 'd', inputSchema: { json: { type: 'object' } } } }],
                toolChoice: { tool: { name: 'tag_alias' } },
            },
            inferenceConfig: { maxTokens: 200, temperature: 0 },
        };

        await expect(createBedrockConverse('eu-west-1')('model-x', request)).resolves.toBe(reply);
        expect(send.mock.calls[0][0].input).toEqual({ modelId: 'model-x', ...request });
    });
});
