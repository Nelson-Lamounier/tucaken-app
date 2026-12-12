/** @format */
import { describe, it, expect, jest, beforeEach } from '@jest/globals';

type Sent = { kind: string; input: Record<string, unknown> };
const send = jest.fn<(command: Sent) => Promise<Record<string, unknown>>>();

jest.mock('@aws-sdk/client-bedrock', () => ({
    BedrockClient: jest.fn(() => ({ send })),
    CreateModelInvocationJobCommand: jest.fn((input: unknown) => ({ kind: 'create', input })),
    GetModelInvocationJobCommand: jest.fn((input: unknown) => ({ kind: 'get', input })),
    StopModelInvocationJobCommand: jest.fn((input: unknown) => ({ kind: 'stop', input })),
}));

import { createBedrockBatchJobs } from './bedrock-batch-jobs';

const spec = {
    jobName: 'ontology-importer-import-1',
    roleArn: 'arn:aws:iam::1:role/batch',
    modelId: 'anthropic.claude-haiku',
    inputS3Uri: 's3://b/batch/input/import-1.jsonl',
    outputS3Uri: 's3://b/batch/output/import-1/',
};

describe('createBedrockBatchJobs', () => {
    beforeEach(() => {
        send.mockReset();
    });

    it('creates a JSONL job from the S3 URIs and returns its ARN', async () => {
        send.mockResolvedValue({ jobArn: 'arn:job' });
        await expect(createBedrockBatchJobs('eu-west-1').create(spec)).resolves.toBe('arn:job');
        expect(send.mock.calls[0][0]).toEqual({
            kind: 'create',
            input: {
                jobName: spec.jobName,
                roleArn: spec.roleArn,
                modelId: spec.modelId,
                inputDataConfig: { s3InputDataConfig: { s3Uri: spec.inputS3Uri, s3InputFormat: 'JSONL' } },
                outputDataConfig: { s3OutputDataConfig: { s3Uri: spec.outputS3Uri } },
            },
        });
    });

    it('fails when Bedrock returns no job ARN', async () => {
        send.mockResolvedValue({});
        await expect(createBedrockBatchJobs('eu-west-1').create(spec)).rejects.toThrow('returned no jobArn');
    });

    it('reports the status, Unknown when absent, and stops by ARN', async () => {
        const jobs = createBedrockBatchJobs('eu-west-1');
        send.mockResolvedValueOnce({ status: 'Completed' }).mockResolvedValueOnce({}).mockResolvedValueOnce({});
        await expect(jobs.status('arn:job')).resolves.toBe('Completed');
        await expect(jobs.status('arn:job')).resolves.toBe('Unknown');
        await jobs.stop('arn:job');
        expect(send.mock.calls.map((c) => c[0])).toEqual([
            { kind: 'get', input: { jobIdentifier: 'arn:job' } },
            { kind: 'get', input: { jobIdentifier: 'arn:job' } },
            { kind: 'stop', input: { jobIdentifier: 'arn:job' } },
        ]);
    });
});
