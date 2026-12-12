/** @format */
import { Registry } from 'prom-client';
import { publishMetricsRegistry } from '@tucaken/platform';

import { recordBedrockUsage } from './bedrock.js';

// bootstrapK8sObservability (platform) publishes the job registry; the Bedrock
// counters must land on it so they are pushed to Pushgateway on exit.
describe('bedrock usage metrics', () => {
    it('bind to the registry published by the platform bootstrap', async () => {
        const registry = new Registry();
        publishMetricsRegistry(registry);

        recordBedrockUsage({
            model: 'm',
            service: 'svc',
            route: 'r',
            usage: { inputTokens: 3, outputTokens: 2 },
        });

        const calls = await registry.getSingleMetricAsString('bedrock_calls_total');
        expect(calls).toContain('bedrock_calls_total{model="m",service="svc",route="r",outcome="success"} 1');
    });
});
