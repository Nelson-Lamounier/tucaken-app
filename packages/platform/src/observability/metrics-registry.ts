/**
 * @format
 * Hand-off point for the job's Prometheus registry.
 *
 * `bootstrapK8sObservability` publishes the registry it pushes to Pushgateway
 * on exit; code outside platform (e.g. the Bedrock/LLM usage counters) listens
 * so its metrics land on that same registry. This keeps the dependency
 * one-way: platform never imports the code that wants the registry.
 */
import type { Registry } from 'prom-client';

export type MetricsRegistryListener = (registry: Registry) => void;

const listeners = new Set<MetricsRegistryListener>();
let current: Registry | undefined;

/** Subscribe; called at once if a registry is already published. */
export const onMetricsRegistry = (listener: MetricsRegistryListener): void => {
    listeners.add(listener);
    if (current) listener(current);
};

/** Publish (or swap) the active registry and notify every listener. */
export const publishMetricsRegistry = (registry: Registry): void => {
    current = registry;
    for (const listener of listeners) listener(registry);
};

/** Test-only: forget listeners and the published registry. */
export const resetMetricsRegistryForTests = (): void => {
    listeners.clear();
    current = undefined;
};
