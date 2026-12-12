/**
 * @format
 * Observability hub for the ai-shared facade: K8s/OTel bootstrap, Pushgateway
 * and tracing live in @tucaken/platform; the GenAI and Bedrock usage
 * telemetry lives in @tucaken/ai (telemetry/).
 */

export {
    bootstrapK8sObservability,
    pushFinalMetrics,
    jobLogger,
    activeTraceContext,
    withSpan,
    captureAwsClient,
    currentTraceContext,
    withWorkflowTrace,
    type ObservabilityHandle,
    type BootstrapOptions,
    type JobLogger,
    type WorkflowTrace,
} from '@tucaken/platform';
export { recordGenAiInvocationSpan, type GenAiInvocationSpan } from '@tucaken/ai';
export {
    recordBedrockUsage,
    setBedrockMetricsRegistry,
    type BedrockUsage,
    type RecordBedrockUsageArgs,
} from '@tucaken/ai';
