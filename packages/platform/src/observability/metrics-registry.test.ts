/** @format */
import { Registry } from 'prom-client';

import { onMetricsRegistry, publishMetricsRegistry, resetMetricsRegistryForTests } from './metrics-registry';

describe('metrics registry hook', () => {
    afterEach(() => resetMetricsRegistryForTests());

    it('hands a published registry to listeners registered earlier', () => {
        const seen: Registry[] = [];
        onMetricsRegistry((r) => seen.push(r));
        const registry = new Registry();
        publishMetricsRegistry(registry);
        expect(seen).toEqual([registry]);
    });

    it('hands the current registry to a listener registered after publication', () => {
        const registry = new Registry();
        publishMetricsRegistry(registry);
        const seen: Registry[] = [];
        onMetricsRegistry((r) => seen.push(r));
        expect(seen).toEqual([registry]);
    });

    it('re-notifies every listener when the registry is swapped', () => {
        const seen: Registry[] = [];
        onMetricsRegistry((r) => seen.push(r));
        const first = new Registry();
        const second = new Registry();
        publishMetricsRegistry(first);
        publishMetricsRegistry(second);
        expect(seen).toEqual([first, second]);
    });
});
