/** @format */
import { describe, expect, it } from '@jest/globals';

import { checkBudget } from './budget';

const reader = (spend: number, limit = 500, pct = 80) => ({
    monthToDateCents: async () => spend,
    getOrCreateBudget: async () => ({ monthlyLimitCents: limit, alertThresholdPct: pct }),
});

describe('checkBudget', () => {
    it('is ok below the alert threshold', async () => {
        expect(await checkBudget(reader(399), 'u')).toEqual({ level: 'ok', spendCents: 399, limitCents: 500, pct: 80 });
    });

    it('is approaching at the threshold', async () => {
        expect((await checkBudget(reader(400), 'u')).level).toBe('approaching');
    });

    it('is exceeded at the limit', async () => {
        expect((await checkBudget(reader(500), 'u')).level).toBe('exceeded');
    });
});
