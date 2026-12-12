/**
 * @format
 * Shared wiring for the job's run-*.ts composition roots: the pool, the logger
 * shape the controllers take, and bounded teardown. Called only from run-*.ts.
 */
import { createPool } from '@tucaken/db';

export type JobPool = ReturnType<typeof createPool>;

export interface PgEnv {
    readonly host:     string;
    readonly port:     number;
    readonly database: string;
    readonly user:     string;
    readonly password: string;
}

/** One pool per run: PgBouncer leg, so TLS stays off as before. */
export const createJobPool = (pg: PgEnv, applicationName: string, max: number): JobPool =>
    createPool({ ...pg, ssl: false, max, applicationName });

/** The structured-logger surface the controllers use (the platform's pino logger satisfies it). */
export interface JobLog {
    debug(obj: object, msg?: string): void;
    info(obj: object, msg?: string): void;
    warn(obj: object, msg?: string): void;
    error(obj: object, msg?: string): void;
}

/** Await a teardown step for at most `ms`; a timeout or failure is logged, never thrown. */
export const withTimeout = async (p: Promise<unknown>, ms: number, label: string, log: JobLog): Promise<void> => {
    let timer: NodeJS.Timeout | undefined;
    const timeout = new Promise<void>((resolve) => {
        timer = setTimeout(() => { log.warn({ label }, 'teardown timed out'); resolve(); }, ms);
    });
    try {
        await Promise.race([p.then(() => undefined).catch(() => undefined), timeout]);
    } finally {
        if (timer) clearTimeout(timer);
    }
};
