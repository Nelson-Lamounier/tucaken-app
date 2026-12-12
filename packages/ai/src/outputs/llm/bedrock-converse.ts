/**
 * @format
 * One Bedrock Converse call with a forced tool choice. The transport only —
 * callers build the request (prompt, tool schema) and parse the tool_use from
 * the response. Keeps the Bedrock runtime SDK out of the jobs (boundary rule).
 */
import { BedrockRuntimeClient, ConverseCommand, type ToolConfiguration } from '@aws-sdk/client-bedrock-runtime';

export interface ConverseToolRequest {
    readonly system:   Array<{ text: string }>;
    readonly messages: Array<{ role: 'user'; content: Array<{ text: string }> }>;
    readonly toolConfig: {
        tools: Array<{ toolSpec: { name: string; description: string; inputSchema: { json: unknown } } }>;
        toolChoice: { tool: { name: string } };
    };
    readonly inferenceConfig: { maxTokens: number; temperature: number };
}

/** The part of a Converse response a tool-forcing caller reads. */
export interface ConverseToolResponse {
    output?: { message?: { content?: Array<{ toolUse?: { name?: string; input?: unknown } }> } };
}

export type ConverseCall = (modelId: string, request: ConverseToolRequest) => Promise<ConverseToolResponse>;

export const createBedrockConverse = (region: string): ConverseCall => {
    const client = new BedrockRuntimeClient({ region });
    return async (modelId, request) => client.send(new ConverseCommand({
        modelId,
        system: request.system,
        messages: request.messages,
        // inputSchema.json is the SDK's DocumentType; the caller's JSON schema is one.
        toolConfig: request.toolConfig as ToolConfiguration,
        inferenceConfig: request.inferenceConfig,
    }));
};
