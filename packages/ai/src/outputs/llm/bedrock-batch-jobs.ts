/**
 * @format
 * Bedrock batch inference jobs: create, poll and stop. The transport only —
 * callers own the JSONL records and the S3 input/output objects, and pass the
 * S3 URIs in. Keeps the Bedrock SDK out of the jobs (boundary rule).
 */
import {
    BedrockClient,
    CreateModelInvocationJobCommand,
    GetModelInvocationJobCommand,
    StopModelInvocationJobCommand,
} from '@aws-sdk/client-bedrock';

export interface BatchJobSpec {
    /** Must already satisfy Bedrock's job-name pattern. */
    readonly jobName:     string;
    readonly roleArn:     string;
    readonly modelId:     string;
    /** s3://bucket/key of the JSONL input. */
    readonly inputS3Uri:  string;
    /** s3://bucket/prefix/ the job writes its output under. */
    readonly outputS3Uri: string;
}

export interface BedrockBatchJobs {
    /** Creates the job; resolves to its ARN. */
    create(spec: BatchJobSpec): Promise<string>;
    /** The job's status, e.g. InProgress, Completed, Failed; 'Unknown' when absent. */
    status(jobArn: string): Promise<string>;
    stop(jobArn: string): Promise<void>;
}

export const createBedrockBatchJobs = (region: string): BedrockBatchJobs => {
    const bedrock = new BedrockClient({ region });
    return {
        create: async (spec) => {
            const res = await bedrock.send(new CreateModelInvocationJobCommand({
                jobName: spec.jobName,
                roleArn: spec.roleArn,
                modelId: spec.modelId,
                inputDataConfig:  { s3InputDataConfig: { s3Uri: spec.inputS3Uri, s3InputFormat: 'JSONL' } },
                outputDataConfig: { s3OutputDataConfig: { s3Uri: spec.outputS3Uri } },
            }));
            if (!res.jobArn) throw new Error('CreateModelInvocationJob returned no jobArn');
            return res.jobArn;
        },
        status: async (jobArn) => {
            const res = await bedrock.send(new GetModelInvocationJobCommand({ jobIdentifier: jobArn }));
            return res.status ?? 'Unknown';
        },
        stop: async (jobArn) => {
            await bedrock.send(new StopModelInvocationJobCommand({ jobIdentifier: jobArn }));
        },
    };
};
