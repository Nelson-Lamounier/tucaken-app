// Must pass: the leaf package is fine to load lazily from ai.
/* eslint-disable @typescript-eslint/no-require-imports */
export const loadPlatform = (): unknown => require('@tucaken/platform');
