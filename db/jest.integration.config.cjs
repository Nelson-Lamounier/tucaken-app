// Integration suites only (*.integration.test.ts), against the local stack.
// Run: `just stack-up && just db-it`.
const { cjsConfig } = require('../jest.config.base.cjs');

module.exports = {
    ...cjsConfig,
    testMatch: ['**/*.integration.test.ts'],
    testPathIgnorePatterns: ['/node_modules/', '/dist/'],
};
