/** @format */
import * as shared from './index';

// Safety net for the ai-shared -> platform/db/ai move: every runtime name the
// package exported before the move must still be exported until the facade is
// deliberately deleted (see docs/superpowers/plans/2026-12-10-ai-db-layer-restructure.md).
describe('ai-shared facade', () => {
    it('exports the same runtime names', () => {
        expect(Object.keys(shared).sort()).toMatchSnapshot();
    });
});
