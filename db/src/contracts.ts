/** @format */
// Types-only entry point: `@tucaken/db/contracts`.
// Record types and repository interfaces. No runtime code and no `pg` import:
// @tucaken/ai depends on this file with `import type` only. Shared record
// types live per module under @tucaken/db/domain/<name> (two modules define
// different RoleFamily / CompanyType types, so they are not merged here).
export type * from './contracts/inputs/ICareerHistoryReadRepository';
export type * from './contracts/inputs/IDiagnosticInputsReadRepository';
export type * from './contracts/inputs/IOAuthConnectionsRepository';
export type * from './contracts/inputs/ISyncStateRepository';
export type * from './contracts/inputs/project-context';
export type * from './contracts/inputs/project-ontology';
export type * from './contracts/inputs/repo-activity';
export type * from './contracts/inputs/stage-prep-evidence';
export type * from './contracts/inputs/stage-prep-topics';
export type * from './contracts/inputs/ontology-maintenance';
export type * from './contracts/inputs/IVectorStore';
export type * from './contracts/inputs/skill-vector';
export type * from './contracts/inputs/vector-search';
export type * from './contracts/outputs/IUserProfileRollupRepository';
export type * from './contracts/outputs/article-topic-candidates';
export type * from './contracts/outputs/case-study';
export type * from './contracts/outputs/clustering';
export type * from './contracts/outputs/confirmed-project';
export type * from './contracts/outputs/evidence-stamp';
export type * from './contracts/outputs/ontology-gap';
export type * from './contracts/outputs/story-candidates';
export type * from './contracts/outputs/system-tour';
export type * from './contracts/outputs/semantic-cache';
export type * from './contracts/outputs/resume-import';
export type * from './contracts/outputs/usage';
export type * from './contracts/scoped-repository';

