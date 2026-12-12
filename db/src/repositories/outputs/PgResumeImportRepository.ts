/** @format */
import type { Pool } from 'pg';

import type { IResumeImportRepository, ResumeImportStatusExtras } from '../../contracts/outputs/resume-import';

/** [column, value] pairs for the extras that are set, in a fixed order. */
const extraColumns = (extras: ResumeImportStatusExtras | undefined): Array<[string, unknown]> => {
    if (!extras) return [];
    const pairs: Array<[string, unknown]> = [
        ['raw_extracted_text',       extras.rawExtractedText],
        ['extraction_method',        extras.extractionMethod],
        ['career_entries_created',   extras.careerEntriesCreated],
        ['embeddings_created_count', extras.embeddingsCreatedCount],
        ['completed_at',             extras.completedAt],
        ['error_code',               extras.errorCode],
        ['error_details',            extras.errorDetails],
    ];
    return pairs.filter(([, value]) => value !== undefined);
};

/** resume_imports status, failure and gap-report writes. */
export class PgResumeImportRepository implements IResumeImportRepository {
    constructor(private readonly pool: Pool) {}

    async updateStatus(
        importId: string,
        status: string,
        currentStep: string,
        extras?: ResumeImportStatusExtras,
    ): Promise<void> {
        const setParts = ['status = $1', 'current_step = $2', 'updated_at = NOW()'];
        const values: unknown[] = [status, currentStep];
        let idx = 3;
        for (const [column, value] of extraColumns(extras)) {
            setParts.push(`${column} = $${idx++}`);
            values.push(value);
        }
        values.push(importId);
        await this.pool.query(
            `UPDATE resume_imports SET ${setParts.join(', ')} WHERE id = $${idx}::uuid`,
            values,
        );
    }

    async markFailed(importId: string, errorCode: string, errorDetailsJson: string): Promise<void> {
        await this.pool.query(
            `UPDATE resume_imports
          SET status = 'failed',
              error_code = $3,
              error_details = $1,
              completed_at = NOW()
        WHERE id = $2::uuid`,
            [errorDetailsJson, importId, errorCode],
        );
    }

    async saveGapReport(importId: string, reportJson: string): Promise<void> {
        await this.pool.query(
            `UPDATE resume_imports
                SET gap_report = $1::jsonb,
                    gap_report_generated_at = NOW(),
                    updated_at = NOW()
              WHERE id = $2::uuid`,
            [reportJson, importId],
        );
    }
}
