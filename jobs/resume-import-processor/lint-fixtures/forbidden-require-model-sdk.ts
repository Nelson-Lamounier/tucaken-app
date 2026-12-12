/** @format */
// Boundary lint fixture: must FAIL lint — a lazy require() of a model SDK.
/* eslint-disable @typescript-eslint/no-require-imports */
export const load = (): unknown => require('@aws-sdk/client-bedrock-runtime');
