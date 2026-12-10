-- =============================================================================
-- 000_baseline.sql -- full schema, squashed from 124 migrations (2026-12-10)
-- =============================================================================
-- Generated with pg_dump --schema-only from a database built by the original
-- 003..123 migrations (now in db/migrations-archive/), then post-processed
-- for the node-pg runner and Cloud SQL:
--   * psql-only \restrict / \unrestrict lines removed
--   * COMMENT ON EXTENSION removed (needs extension ownership)
--   * ALTER DEFAULT PRIVILEGES no longer pinned to the local "postgres" role
--   * RESET ALL appended so pg_dump's session settings do not leak into
--     later migrations
-- The tucaken_app role is cluster-level, so pg_dump omits it; the runner's
-- DDL (db/src/bootstrap.ts) creates it before this file runs.
-- Reference data lives in 001_reference_data.sql. New migrations start at 002.
-- =============================================================================

--
-- PostgreSQL database dump
--


-- Dumped from database version 18.6 (Debian 18.6-1.pgdg12+2)
-- Dumped by pg_dump version 18.6 (Debian 18.6-1.pgdg12+2)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: vector; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS vector WITH SCHEMA public;


--
-- Name: company_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.company_type_enum AS ENUM (
    'saas',
    'infra_provider',
    'fintech',
    'hardware',
    'agency',
    'enterprise',
    'marketplace',
    'other'
);


--
-- Name: role_class_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.role_class_enum AS ENUM (
    'customer_facing',
    'builder',
    'ops',
    'hybrid'
);


--
-- Name: role_curation_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.role_curation_enum AS ENUM (
    'curated',
    'auto_imported',
    'candidate'
);


--
-- Name: bump_ontology_version(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.bump_ontology_version() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    UPDATE ontology_version SET version = version + 1 WHERE singleton = TRUE;
    RETURN NULL;  -- AFTER STATEMENT trigger
END;
$$;


--
-- Name: portfolio_owner_id(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.portfolio_owner_id() RETURNS uuid
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$ SELECT id FROM users WHERE is_portfolio_owner = true LIMIT 1 $$;


--
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_evidence; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_evidence (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    commit_sha text NOT NULL,
    ai_topic text NOT NULL,
    signal text NOT NULL,
    raw_name text NOT NULL,
    file_path text NOT NULL,
    line_start integer NOT NULL,
    confidence real NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: ai_scanned_commits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_scanned_commits (
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    commit_sha text NOT NULL,
    match_count integer DEFAULT 0 NOT NULL,
    scanned_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: ai_topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_topics (
    canonical_name text NOT NULL,
    display_name text NOT NULL,
    category text NOT NULL,
    jd_signal_keywords jsonb DEFAULT '[]'::jsonb NOT NULL,
    source text NOT NULL,
    as_of date NOT NULL
);


--
-- Name: api_keys; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.api_keys (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    name text NOT NULL,
    key_hash text NOT NULL,
    key_prefix text NOT NULL,
    scopes text[],
    last_used_at timestamp with time zone,
    expires_at timestamp with time zone,
    is_active boolean DEFAULT true NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: app_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_config (
    key text NOT NULL,
    value jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: application_stage_feedback; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.application_stage_feedback (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    job_application_id uuid NOT NULL,
    user_id uuid NOT NULL,
    stage_type text NOT NULL,
    user_category text,
    user_note text,
    company_feedback text,
    company_feedback_verbatim boolean DEFAULT false NOT NULL,
    prep_self_rating smallint,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: article_comments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.article_comments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    article_slug text NOT NULL,
    name text NOT NULL,
    email text NOT NULL,
    body text NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    ip_address text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT article_comments_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'approved'::text, 'rejected'::text])))
);


--
-- Name: article_likes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.article_likes (
    article_slug text NOT NULL,
    session_id text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: article_topic_candidates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.article_topic_candidates (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    github_repo_id bigint NOT NULL,
    repo_full_name text,
    project_id uuid,
    source_pipeline_run_id uuid,
    title text NOT NULL,
    problem text NOT NULL,
    angle text,
    primary_keyword text,
    evidence_refs jsonb DEFAULT '[]'::jsonb NOT NULL,
    verified_metrics jsonb DEFAULT '[]'::jsonb NOT NULL,
    skills text[] DEFAULT '{}'::text[] NOT NULL,
    status text DEFAULT 'suggested'::text NOT NULL,
    used_article_slug text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT article_topic_candidates_status_check CHECK ((status = ANY (ARRAY['suggested'::text, 'used'::text, 'dismissed'::text])))
);


--
-- Name: articles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.articles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    slug text NOT NULL,
    title text NOT NULL,
    excerpt text,
    content_md text NOT NULL,
    content_tsv tsvector GENERATED ALWAYS AS (to_tsvector('english'::regconfig, ((((title || ' '::text) || COALESCE(excerpt, ''::text)) || ' '::text) || content_md))) STORED,
    tags text[],
    author_id uuid NOT NULL,
    status text DEFAULT 'draft'::text NOT NULL,
    ai_generated boolean DEFAULT false NOT NULL,
    ai_model text,
    published_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    cover_image text,
    destinations text[] DEFAULT ARRAY['portfolio'::text] NOT NULL
);


--
-- Name: chat_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_messages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    session_id uuid NOT NULL,
    user_id uuid NOT NULL,
    role text NOT NULL,
    content text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT chat_messages_role_check CHECK ((role = ANY (ARRAY['user'::text, 'assistant'::text])))
);


--
-- Name: chat_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chat_sessions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    title text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: chunk_enrichment_cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.chunk_enrichment_cache (
    user_id uuid NOT NULL,
    content_hash text NOT NULL,
    skills text[] DEFAULT '{}'::text[] NOT NULL,
    model_id text NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: coaching_content; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coaching_content (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    job_application_id uuid NOT NULL,
    stage_type text NOT NULL,
    topics_to_study jsonb,
    expected_questions jsonb,
    personal_highlights jsonb,
    source_chunk_ids uuid[],
    generated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: comp_benchmarks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comp_benchmarks (
    id text NOT NULL,
    role_family text NOT NULL,
    seniority text NOT NULL,
    region text NOT NULL,
    currency text NOT NULL,
    range_min integer NOT NULL,
    range_p50 integer NOT NULL,
    range_max integer NOT NULL,
    source text NOT NULL,
    as_of date NOT NULL,
    CONSTRAINT comp_benchmarks_seniority_check CHECK ((seniority = ANY (ARRAY['junior'::text, 'mid'::text, 'senior'::text, 'staff'::text, 'principal'::text])))
);


--
-- Name: company_interview_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_interview_profiles (
    company_key text NOT NULL,
    display_name text NOT NULL,
    company_type text NOT NULL,
    leadership_principles jsonb DEFAULT '[]'::jsonb NOT NULL,
    process_shape jsonb DEFAULT '[]'::jsonb NOT NULL,
    values_taxonomy jsonb DEFAULT '[]'::jsonb NOT NULL,
    source text NOT NULL,
    as_of date NOT NULL
);


--
-- Name: company_type_framing; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.company_type_framing (
    company_type public.company_type_enum NOT NULL,
    framing_note text DEFAULT ''::text NOT NULL
);


--
-- Name: concept_evidence; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.concept_evidence (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    github_repo_id bigint,
    skill_id uuid NOT NULL,
    detector text NOT NULL,
    file_path text NOT NULL,
    line_start integer,
    confidence real DEFAULT 1.0 NOT NULL,
    commit_sha text NOT NULL,
    extracted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: devops_topic_mappings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.devops_topic_mappings (
    canonical_topic_name text NOT NULL,
    display_name text NOT NULL,
    topic_group text NOT NULL,
    mapped_ontology_categories jsonb DEFAULT '[]'::jsonb NOT NULL,
    mapped_canonicals jsonb DEFAULT '[]'::jsonb NOT NULL,
    jd_signal_keywords jsonb DEFAULT '[]'::jsonb NOT NULL,
    source text NOT NULL,
    as_of date NOT NULL
);


--
-- Name: document_embeddings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.document_embeddings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    file_path text NOT NULL,
    heading text,
    content text NOT NULL,
    content_tsv tsvector GENERATED ALWAYS AS (to_tsvector('english'::regconfig, content)) STORED,
    file_type text,
    tags text[],
    chunk_index integer NOT NULL,
    total_chunks integer NOT NULL,
    content_hash text NOT NULL,
    embedding public.vector(1024) NOT NULL,
    last_synced_at timestamp with time zone DEFAULT now() NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    skills text[] DEFAULT '{}'::text[] NOT NULL,
    technologies text[] DEFAULT '{}'::text[] NOT NULL,
    github_repo_id bigint
);


--
-- Name: dsa_evidence; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dsa_evidence (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    commit_sha text NOT NULL,
    dsa_topic text NOT NULL,
    signal text NOT NULL,
    raw_name text NOT NULL,
    file_path text NOT NULL,
    line_start integer NOT NULL,
    confidence real NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: dsa_scanned_commits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dsa_scanned_commits (
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    commit_sha text NOT NULL,
    match_count integer DEFAULT 0 NOT NULL,
    scanned_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: dsa_topics; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dsa_topics (
    canonical_name text NOT NULL,
    display_name text NOT NULL,
    category text NOT NULL,
    jd_signal_keywords jsonb DEFAULT '[]'::jsonb NOT NULL,
    prerequisites jsonb DEFAULT '[]'::jsonb NOT NULL,
    practice_pointer text,
    source text NOT NULL,
    as_of date NOT NULL
);


--
-- Name: evidence_provenance; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.evidence_provenance (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    pipeline_run_id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    target_role text,
    target_company text,
    agent text NOT NULL,
    repo_full_name text NOT NULL,
    file_path text NOT NULL,
    cosine real,
    rerank real,
    passed_floor boolean,
    usage_status text NOT NULL,
    demotion_reason text,
    github_repo_id bigint,
    CONSTRAINT evidence_provenance_agent_check CHECK ((agent = ANY (ARRAY['research'::text, 'coach'::text]))),
    CONSTRAINT evidence_provenance_demotion_reason_check CHECK ((demotion_reason = ANY (ARRAY['vendor_provenance'::text, 'code_truth'::text]))),
    CONSTRAINT evidence_provenance_usage_status_check CHECK ((usage_status = ANY (ARRAY['retrieved'::text, 'cited_verified'::text, 'cited_partial'::text, 'demoted'::text])))
);


--
-- Name: experience_embeddings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.experience_embeddings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    career_entry_id uuid NOT NULL,
    chunk_type text NOT NULL,
    content text NOT NULL,
    content_hash text NOT NULL,
    embedding public.vector(1024) NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: ingestion_audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ingestion_audit_log (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    triggered_by text,
    status text NOT NULL,
    duration_ms integer,
    chunks_embedded integer,
    chunks_skipped integer,
    chunks_pruned integer,
    error_message text,
    triggered_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: interview_stages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.interview_stages (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    job_application_id uuid NOT NULL,
    stage_type text NOT NULL,
    scheduled_at timestamp with time zone,
    completed_at timestamp with time zone,
    outcome text,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_state jsonb DEFAULT '{}'::jsonb NOT NULL,
    coach_run_id uuid,
    prep_status text DEFAULT 'none'::text NOT NULL,
    stage_status text DEFAULT 'upcoming'::text NOT NULL,
    outcome_at timestamp with time zone,
    last_activity_at timestamp with time zone
);


--
-- Name: job_applications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.job_applications (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    company text NOT NULL,
    role text NOT NULL,
    job_url text,
    job_description text NOT NULL,
    job_description_tsv tsvector GENERATED ALWAYS AS (to_tsvector('english'::regconfig, ((((company || ' '::text) || role) || ' '::text) || job_description))) STORED,
    kanban_status text DEFAULT 'saved'::text NOT NULL,
    applied_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    interview_stage text DEFAULT 'applied'::text NOT NULL,
    user_annotations jsonb DEFAULT '{}'::jsonb NOT NULL,
    cover_letter_override jsonb DEFAULT 'null'::jsonb NOT NULL
);


--
-- Name: leadership_principles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.leadership_principles (
    principle_id text NOT NULL,
    framework text NOT NULL,
    name text NOT NULL,
    interpretation text NOT NULL,
    signal_keywords jsonb DEFAULT '[]'::jsonb NOT NULL,
    story_shapes jsonb DEFAULT '[]'::jsonb NOT NULL,
    probing_patterns jsonb DEFAULT '[]'::jsonb NOT NULL,
    failure_modes jsonb DEFAULT '[]'::jsonb NOT NULL,
    display_order smallint DEFAULT 0 NOT NULL,
    source text NOT NULL,
    as_of date NOT NULL
);


--
-- Name: oauth_connections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.oauth_connections (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    provider text NOT NULL,
    provider_user_id text NOT NULL,
    username text NOT NULL,
    access_token_enc text NOT NULL,
    scopes text[],
    connected_at timestamp with time zone DEFAULT now() NOT NULL,
    installation_id text,
    avatar_url text,
    access_token_ciphertext bytea,
    access_token_dek bytea,
    access_token_iv bytea,
    access_token_tag bytea,
    revoked_at timestamp with time zone,
    suspended_at timestamp with time zone
);


--
-- Name: ontology_resolution_gap; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ontology_resolution_gap (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    kind text NOT NULL,
    raw_phrase text NOT NULL,
    method text NOT NULL,
    resolved_canonical text,
    similarity numeric(5,4),
    user_id uuid,
    repo_full_name text,
    model_id text,
    ontology_version integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: ontology_gap_candidates; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.ontology_gap_candidates AS
 SELECT kind,
    raw_phrase,
    count(*) AS occurrences,
    count(DISTINCT user_id) AS distinct_users,
    count(DISTINCT repo_full_name) AS distinct_repos,
    avg(similarity) AS avg_similarity,
    max(created_at) AS last_seen
   FROM public.ontology_resolution_gap
  GROUP BY kind, raw_phrase;


--
-- Name: ontology_import_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ontology_import_runs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    source text NOT NULL,
    triggered_by text NOT NULL,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    status text NOT NULL,
    entries_fetched integer DEFAULT 0 NOT NULL,
    entries_inserted integer DEFAULT 0 NOT NULL,
    entries_updated integer DEFAULT 0 NOT NULL,
    entries_deactivated integer DEFAULT 0 NOT NULL,
    alias_merges integer DEFAULT 0 NOT NULL,
    unresolved_count integer DEFAULT 0 NOT NULL,
    review_queue_added integer DEFAULT 0 NOT NULL,
    llm_batch_id text,
    llm_batch_status text,
    llm_batch_completed_at timestamp with time zone,
    category_accuracy_score real,
    error_summary text,
    notes jsonb,
    CONSTRAINT ontology_import_runs_llm_batch_status_check CHECK ((llm_batch_status = ANY (ARRAY['pending'::text, 'completed'::text, 'failed'::text]))),
    CONSTRAINT ontology_import_runs_status_check CHECK ((status = ANY (ARRAY['running'::text, 'success'::text, 'failed'::text, 'partial'::text]))),
    CONSTRAINT ontology_import_runs_triggered_by_check CHECK ((triggered_by = ANY (ARRAY['cronjob'::text, 'manual'::text, 'backfill'::text])))
);


--
-- Name: ontology_import_sources; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ontology_import_sources (
    technology_id uuid NOT NULL,
    source text NOT NULL,
    source_identifier text NOT NULL,
    first_imported_at timestamp with time zone DEFAULT now() NOT NULL,
    last_seen_at timestamp with time zone DEFAULT now() NOT NULL,
    consecutive_misses integer DEFAULT 0 NOT NULL,
    popularity_in_source integer,
    source_metadata jsonb
);


--
-- Name: ontology_review_queue; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ontology_review_queue (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    raw_name text NOT NULL,
    ecosystem text NOT NULL,
    source text NOT NULL,
    reason text NOT NULL,
    suggested_category text,
    suggested_canonical uuid,
    llm_reasoning text,
    source_metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    resolved_at timestamp with time zone,
    resolved_by text,
    resolution text,
    CONSTRAINT ontology_review_queue_reason_check CHECK ((reason = ANY (ARRAY['llm_maybe'::text, 'uncategorized'::text, 'merge_candidate'::text, 'category_low_confidence'::text]))),
    CONSTRAINT ontology_review_queue_resolution_check CHECK ((resolution = ANY (ARRAY['promoted'::text, 'skipped'::text, 'aliased'::text, 'merged'::text])))
);


--
-- Name: ontology_skipped_imports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ontology_skipped_imports (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    raw_name text NOT NULL,
    ecosystem text NOT NULL,
    source text NOT NULL,
    llm_decision text NOT NULL,
    llm_reasoning text,
    llm_run_id text,
    skipped_at timestamp with time zone DEFAULT now() NOT NULL,
    reviewed_at timestamp with time zone,
    override_action text,
    CONSTRAINT ontology_skipped_imports_override_action_check CHECK ((override_action = ANY (ARRAY['promoted'::text, 'confirmed_skip'::text])))
);


--
-- Name: ontology_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ontology_version (
    singleton boolean DEFAULT true NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    CONSTRAINT ontology_version_singleton_check CHECK (singleton)
);


--
-- Name: pending_subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pending_subscriptions (
    email text NOT NULL,
    stripe_customer_id text NOT NULL,
    stripe_subscription_id text NOT NULL,
    plan text NOT NULL,
    subscription_status text DEFAULT 'active'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT pending_subscriptions_plan_check CHECK ((plan = ANY (ARRAY['pro'::text, 'premium'::text]))),
    CONSTRAINT pending_subscriptions_subscription_status_check CHECK ((subscription_status = ANY (ARRAY['active'::text, 'trialing'::text, 'past_due'::text, 'unpaid'::text])))
);


--
-- Name: TABLE pending_subscriptions; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.pending_subscriptions IS 'Holds Stripe subscriptions for guest checkouts until the buyer signs up. Drained by user-provision middleware on first authenticated request.';


--
-- Name: pipeline_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pipeline_runs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    pipeline_type text NOT NULL,
    reference_id text,
    status text DEFAULT 'queued'::text NOT NULL,
    error_message text,
    metadata jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: plan_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.plan_events (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    event_type text NOT NULL,
    from_plan text,
    to_plan text,
    stripe_event text,
    reason text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: prep_scaffolds; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prep_scaffolds (
    id text NOT NULL,
    kind text NOT NULL,
    title text NOT NULL,
    structure jsonb DEFAULT '{}'::jsonb NOT NULL,
    source text NOT NULL,
    as_of date NOT NULL,
    CONSTRAINT prep_scaffolds_kind_check CHECK ((kind = ANY (ARRAY['story_scaffold'::text, 'gap_handling'::text])))
);


--
-- Name: project_archetypes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_archetypes (
    id text NOT NULL,
    name text NOT NULL,
    description text NOT NULL,
    classification_signals jsonb DEFAULT '{}'::jsonb NOT NULL,
    expected_sections jsonb DEFAULT '[]'::jsonb NOT NULL,
    expected_artifacts jsonb DEFAULT '[]'::jsonb NOT NULL,
    pillar_weights jsonb DEFAULT '{}'::jsonb NOT NULL
);


--
-- Name: project_architecture; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_architecture (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    diagram_format text DEFAULT 'mermaid'::text NOT NULL,
    diagram_source text DEFAULT ''::text NOT NULL,
    nodes jsonb DEFAULT '[]'::jsonb NOT NULL,
    edges jsonb DEFAULT '[]'::jsonb NOT NULL,
    generated_at timestamp with time zone DEFAULT now() NOT NULL,
    is_user_edited boolean DEFAULT false NOT NULL,
    pipeline_run_id uuid,
    CONSTRAINT project_architecture_diagram_format_check CHECK ((diagram_format = ANY (ARRAY['mermaid'::text, 'svg'::text])))
);


--
-- Name: project_challenges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_challenges (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    problem text NOT NULL,
    solution text,
    source_signals jsonb DEFAULT '[]'::jsonb NOT NULL,
    order_index integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    content_hash text,
    pipeline_run_id uuid
);


--
-- Name: project_components; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_components (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    name text NOT NULL,
    kind text NOT NULL,
    order_index integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT project_components_kind_check CHECK ((kind = ANY (ARRAY['frontend'::text, 'backend'::text, 'infra'::text, 'mobile'::text, 'data'::text, 'ml'::text, 'docs'::text, 'shared'::text])))
);


--
-- Name: project_decisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_decisions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    title text NOT NULL,
    context text,
    decision text,
    consequences text,
    source_signals jsonb DEFAULT '[]'::jsonb NOT NULL,
    confidence text DEFAULT 'medium'::text NOT NULL,
    is_user_confirmed boolean DEFAULT false NOT NULL,
    order_index integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    content_hash text,
    pipeline_run_id uuid,
    CONSTRAINT project_decisions_confidence_check CHECK ((confidence = ANY (ARRAY['high'::text, 'medium'::text, 'low'::text])))
);


--
-- Name: project_depth_markers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_depth_markers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    has_tests boolean DEFAULT false NOT NULL,
    test_coverage_signal text DEFAULT 'none'::text NOT NULL,
    has_ci boolean DEFAULT false NOT NULL,
    ci_maturity text DEFAULT 'none'::text NOT NULL,
    documentation_density text DEFAULT 'none'::text NOT NULL,
    has_deployment_evidence boolean DEFAULT false NOT NULL,
    deployment_url text,
    refactor_count integer DEFAULT 0 NOT NULL,
    computed_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT project_depth_markers_ci_maturity_check CHECK ((ci_maturity = ANY (ARRAY['none'::text, 'basic'::text, 'deploys_to_prod'::text, 'multi_env'::text]))),
    CONSTRAINT project_depth_markers_documentation_density_check CHECK ((documentation_density = ANY (ARRAY['none'::text, 'readme_only'::text, 'docs_dir'::text, 'comprehensive'::text]))),
    CONSTRAINT project_depth_markers_test_coverage_signal_check CHECK ((test_coverage_signal = ANY (ARRAY['none'::text, 'light'::text, 'moderate'::text, 'strong'::text])))
);


--
-- Name: project_highlights; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_highlights (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    title text NOT NULL,
    description text,
    order_index integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    content_hash text,
    pipeline_run_id uuid,
    source_signals jsonb DEFAULT '[]'::jsonb NOT NULL
);


--
-- Name: project_repositories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_repositories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_component_id uuid NOT NULL,
    repository_id uuid NOT NULL,
    subpath text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: project_resume_bullets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_resume_bullets (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    angle text NOT NULL,
    bullets jsonb DEFAULT '[]'::jsonb NOT NULL,
    generated_at timestamp with time zone DEFAULT now() NOT NULL,
    pipeline_run_id uuid,
    CONSTRAINT project_resume_bullets_angle_check CHECK ((angle = ANY (ARRAY['backend'::text, 'frontend'::text, 'infrastructure'::text, 'fullstack'::text, 'data_ml'::text, 'product_leadership'::text])))
);


--
-- Name: project_stack_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_stack_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    category text NOT NULL,
    name text NOT NULL,
    used_in_component_id uuid,
    justification text,
    order_index integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    content_hash text,
    pipeline_run_id uuid,
    source_signals jsonb DEFAULT '[]'::jsonb NOT NULL,
    CONSTRAINT project_stack_items_category_check CHECK ((category = ANY (ARRAY['language'::text, 'framework'::text, 'database'::text, 'infrastructure'::text, 'observability'::text, 'ci_cd'::text, 'external_service'::text])))
);


--
-- Name: project_stage_overlays; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_stage_overlays (
    archetype_id text NOT NULL,
    stage text NOT NULL,
    priority_sections jsonb DEFAULT '[]'::jsonb NOT NULL,
    priority_artifacts jsonb DEFAULT '[]'::jsonb NOT NULL,
    deemphasized_sections jsonb DEFAULT '[]'::jsonb NOT NULL,
    required_pillars jsonb DEFAULT '[]'::jsonb NOT NULL,
    stage_suggestions jsonb DEFAULT '[]'::jsonb NOT NULL,
    CONSTRAINT project_stage_overlays_stage_check CHECK ((stage = ANY (ARRAY['junior'::text, 'mid'::text, 'senior'::text, 'staff'::text])))
);


--
-- Name: project_system_tours; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_system_tours (
    user_id uuid NOT NULL,
    project_id uuid NOT NULL,
    content jsonb NOT NULL,
    content_hash text NOT NULL,
    generated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: project_tags; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.project_tags (
    project_id uuid NOT NULL,
    user_id uuid NOT NULL,
    tag text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: projects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.projects (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    slug text NOT NULL,
    name text NOT NULL,
    tagline text,
    pitch text,
    type text DEFAULT 'side_project'::text NOT NULL,
    shape text DEFAULT 'single_repo'::text NOT NULL,
    status text DEFAULT 'active'::text NOT NULL,
    role_exhibited text DEFAULT 'sole_builder'::text NOT NULL,
    visibility text DEFAULT 'private'::text NOT NULL,
    started_at timestamp with time zone,
    ended_at timestamp with time zone,
    last_activity_at timestamp with time zone,
    is_ai_suggested boolean DEFAULT false NOT NULL,
    is_user_confirmed boolean DEFAULT false NOT NULL,
    summary_embedding public.vector(1024),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    proposal_pipeline_run_id uuid,
    proposal_reasoning text,
    proposal_confidence text,
    case_study_status text,
    case_study_generated_at timestamp with time zone,
    case_study_pipeline_run_id uuid,
    case_study_model text,
    case_study_input_hash text,
    user_overrides jsonb DEFAULT '{}'::jsonb NOT NULL,
    computed_archetype text,
    computed_stage text,
    archetype_computed_at timestamp with time zone,
    product_description text,
    post_sync_action text,
    post_sync_target_project_id uuid,
    CONSTRAINT projects_case_study_status_check CHECK (((case_study_status IS NULL) OR (case_study_status = ANY (ARRAY['pending'::text, 'generating'::text, 'complete'::text, 'failed'::text])))),
    CONSTRAINT projects_post_sync_action_chk CHECK (((post_sync_action IS NULL) OR (post_sync_action = ANY (ARRAY['build'::text, 'link'::text])))),
    CONSTRAINT projects_proposal_confidence_check CHECK (((proposal_confidence IS NULL) OR (proposal_confidence = ANY (ARRAY['high'::text, 'medium'::text, 'low'::text])))),
    CONSTRAINT projects_role_exhibited_check CHECK ((role_exhibited = ANY (ARRAY['sole_builder'::text, 'lead'::text, 'contributor'::text, 'maintainer'::text]))),
    CONSTRAINT projects_shape_check CHECK ((shape = ANY (ARRAY['single_repo'::text, 'multi_repo'::text, 'monorepo_subset'::text]))),
    CONSTRAINT projects_status_check CHECK ((status = ANY (ARRAY['active'::text, 'stable'::text, 'dormant'::text, 'archived'::text]))),
    CONSTRAINT projects_type_check CHECK ((type = ANY (ARRAY['side_project'::text, 'open_source'::text, 'production_saas'::text, 'client_work'::text, 'internal_tool'::text, 'learning_project'::text]))),
    CONSTRAINT projects_visibility_check CHECK ((visibility = ANY (ARRAY['private'::text, 'unlisted'::text, 'public'::text])))
);


--
-- Name: prompt_feedback; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prompt_feedback (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    invocation_id uuid,
    user_id uuid NOT NULL,
    rating smallint NOT NULL,
    feedback_text text,
    feedback_categories text[] DEFAULT '{}'::text[] NOT NULL,
    admin_reviewed boolean DEFAULT false NOT NULL,
    admin_notes text,
    admin_severity text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT prompt_feedback_rating_check CHECK ((rating = ANY (ARRAY['-1'::integer, 1])))
);


--
-- Name: prompt_invocations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.prompt_invocations (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    pipeline text NOT NULL,
    agent text NOT NULL,
    model_id text NOT NULL,
    prompt_version text,
    prompt_id text,
    system_prompt_hash text NOT NULL,
    output_hash text,
    system_prompt_tokens integer DEFAULT 0 NOT NULL,
    user_message_tokens integer DEFAULT 0 NOT NULL,
    output_tokens integer DEFAULT 0 NOT NULL,
    cache_tokens_saved integer DEFAULT 0 NOT NULL,
    input_cost_cents numeric(12,4) DEFAULT 0 NOT NULL,
    output_cost_cents numeric(12,4) DEFAULT 0 NOT NULL,
    total_cost_cents numeric(12,4) DEFAULT 0 NOT NULL,
    latency_ms integer NOT NULL,
    cache_hit boolean DEFAULT false NOT NULL,
    trace_id text,
    parent_invocation_id uuid,
    user_id uuid,
    resume_generation_id uuid,
    invoked_at timestamp with time zone DEFAULT now() NOT NULL,
    import_id uuid,
    repo_name text,
    application_id uuid,
    project_id uuid,
    sync_kind text,
    github_repo_id bigint
);


--
-- Name: rag_eval_results; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_eval_results (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    run_id uuid NOT NULL,
    query_id text NOT NULL,
    kind text NOT NULL,
    recall_at_k double precision,
    context_relevance double precision DEFAULT 0 NOT NULL,
    retrieved_count integer DEFAULT 0 NOT NULL,
    max_cosine double precision DEFAULT 0 NOT NULL
);


--
-- Name: rag_eval_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rag_eval_runs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    run_at timestamp with time zone DEFAULT now() NOT NULL,
    tool text NOT NULL,
    dataset_version integer,
    generate_answers boolean DEFAULT false NOT NULL,
    k integer,
    min_cosine double precision,
    query_count integer DEFAULT 0 NOT NULL,
    positive_count integer DEFAULT 0 NOT NULL,
    negative_count integer DEFAULT 0 NOT NULL,
    mean_recall_at_k double precision,
    mean_relevance_positive double precision,
    mean_relevance_negative double precision,
    mean_max_cosine double precision,
    notes text
);


--
-- Name: repo_commit_files; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_commit_files (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repository_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    github_repo_id bigint,
    commit_sha text NOT NULL,
    file_path text NOT NULL,
    status text NOT NULL,
    previous_filename text,
    additions integer DEFAULT 0 NOT NULL,
    deletions integer DEFAULT 0 NOT NULL,
    changes integer DEFAULT 0 NOT NULL,
    patch text,
    patch_truncated boolean DEFAULT false NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: repo_commit_perf; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_commit_perf (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repository_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    github_repo_id bigint,
    commit_sha text NOT NULL,
    metric_name text NOT NULL,
    value numeric NOT NULL,
    unit text NOT NULL,
    source text NOT NULL,
    measured_at timestamp with time zone DEFAULT now() NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: repo_commits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_commits (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repository_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    sha text NOT NULL,
    author_name text NOT NULL,
    author_login text,
    authored_at timestamp with time zone NOT NULL,
    message text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint,
    additions integer,
    deletions integer,
    files_changed integer,
    stats_fetched_at timestamp with time zone
);


--
-- Name: repo_contributors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_contributors (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repository_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    login text NOT NULL,
    contributions integer DEFAULT 0 NOT NULL,
    github_repo_id bigint,
    fetched_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: repo_evidence_quality; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_evidence_quality (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    pipeline_run_id uuid NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    target_role text,
    passages_retrieved integer DEFAULT 0 NOT NULL,
    passages_cited integer DEFAULT 0 NOT NULL,
    demoted_count integer DEFAULT 0 NOT NULL,
    cite_rate real DEFAULT 0 NOT NULL,
    code_tech_count integer DEFAULT 0 NOT NULL,
    github_repo_id bigint
);


--
-- Name: repo_facts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_facts (
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    github_repo_id bigint,
    role text NOT NULL,
    classification text,
    facts jsonb NOT NULL,
    fact_version integer DEFAULT 1 NOT NULL,
    computed_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT repo_facts_role_check CHECK ((role = ANY (ARRAY['frontend'::text, 'backend'::text, 'infra'::text, 'mobile'::text, 'data'::text, 'ml'::text, 'docs'::text, 'shared'::text])))
);


--
-- Name: repo_file_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_file_state (
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    file_path text NOT NULL,
    blob_sha text NOT NULL,
    size_bytes integer DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: repo_profile; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_profile (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    pipeline_run_id uuid NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    repo_type text NOT NULL,
    frameworks text[] DEFAULT '{}'::text[] NOT NULL,
    services text[] DEFAULT '{}'::text[] NOT NULL,
    concepts text[] DEFAULT '{}'::text[] NOT NULL,
    summary text,
    github_repo_id bigint
);


--
-- Name: repo_pull_requests; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_pull_requests (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repository_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    number integer NOT NULL,
    title text NOT NULL,
    body text,
    state text NOT NULL,
    author_login text,
    created_at_gh timestamp with time zone NOT NULL,
    merged_at timestamp with time zone,
    html_url text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint,
    CONSTRAINT repo_pull_requests_state_check CHECK ((state = ANY (ARRAY['open'::text, 'closed'::text, 'merged'::text])))
);


--
-- Name: repo_sync_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repo_sync_state (
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    sync_status text DEFAULT 'pending'::text NOT NULL,
    last_synced_at timestamp with time zone,
    file_count integer DEFAULT 0 NOT NULL,
    chunk_count integer DEFAULT 0 NOT NULL,
    error_message text,
    kb_quality_score numeric(4,2),
    kb_quality_breakdown jsonb,
    last_sync_triggered_at timestamp with time zone,
    retrieval_score numeric(4,2),
    retrieval_breakdown jsonb,
    embedded_count integer,
    embed_total integer,
    phase text,
    phase_done integer,
    phase_total integer,
    archetype_signals jsonb,
    last_synced_commit_sha text,
    last_sync_type text,
    evidence_topology jsonb,
    github_repo_id bigint,
    enrichment_mode text,
    enrichment_model text
);


--
-- Name: repositories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repositories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    provider text NOT NULL,
    full_name text NOT NULL,
    description text,
    primary_language text,
    topics text[],
    is_private boolean DEFAULT false NOT NULL,
    index_status text DEFAULT 'pending'::text NOT NULL,
    indexed_at timestamp with time zone,
    error_message text,
    added_at timestamp with time zone DEFAULT now() NOT NULL,
    default_branch text DEFAULT 'main'::text NOT NULL,
    github_repo_id bigint NOT NULL
);


--
-- Name: repository_profile_embeddings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repository_profile_embeddings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    profile_id uuid NOT NULL,
    chunk_type text NOT NULL,
    content text NOT NULL,
    content_hash text NOT NULL,
    embedding public.vector(1024) NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    last_synced_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT repository_profile_embeddings_chunk_type_check CHECK ((chunk_type = ANY (ARRAY['one_liner'::text, 'description'::text, 'highlight'::text, 'lifecycle'::text])))
);


--
-- Name: repository_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.repository_profiles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repository_id uuid,
    repo_full_name text NOT NULL,
    extracted jsonb DEFAULT '{}'::jsonb NOT NULL,
    user_overrides jsonb DEFAULT '{}'::jsonb NOT NULL,
    quality_score numeric(3,2) DEFAULT 0 NOT NULL,
    quality_breakdown jsonb DEFAULT '{}'::jsonb NOT NULL,
    classification text DEFAULT 'project'::text NOT NULL,
    is_featured boolean DEFAULT false NOT NULL,
    feature_rank integer,
    is_hidden boolean DEFAULT false NOT NULL,
    extraction_status text DEFAULT 'pending'::text NOT NULL,
    extraction_error text,
    extracted_at timestamp with time zone,
    reviewed_at timestamp with time zone,
    extractor_model text,
    extractor_version text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint,
    profile_input_hash text,
    CONSTRAINT repository_profiles_classification_check CHECK ((classification = ANY (ARRAY['project'::text, 'fork'::text, 'tutorial'::text, 'abandoned'::text, 'noise'::text, 'stale'::text]))),
    CONSTRAINT repository_profiles_extraction_status_check CHECK ((extraction_status = ANY (ARRAY['pending'::text, 'extracting'::text, 'ready_for_review'::text, 'completed'::text, 'failed'::text]))),
    CONSTRAINT repository_profiles_quality_score_check CHECK (((quality_score >= (0)::numeric) AND (quality_score <= (1)::numeric)))
);


--
-- Name: resume_import_corrections; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resume_import_corrections (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    import_id uuid NOT NULL,
    career_entry_id uuid NOT NULL,
    user_id uuid NOT NULL,
    entry_type text NOT NULL,
    field_path text NOT NULL,
    extracted_value jsonb,
    corrected_value jsonb,
    model_id text,
    prompt_version text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: resume_imports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resume_imports (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    s3_key text NOT NULL,
    original_filename text NOT NULL,
    content_type text NOT NULL,
    file_size_bytes integer NOT NULL,
    status text DEFAULT 'awaiting_upload'::text NOT NULL,
    status_message text,
    current_step text,
    total_steps integer,
    raw_extracted_text text,
    extraction_method text,
    career_entries_created uuid[] DEFAULT '{}'::uuid[] NOT NULL,
    embeddings_created_count integer DEFAULT 0 NOT NULL,
    error_code text,
    error_details jsonb,
    retry_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    started_at timestamp with time zone,
    completed_at timestamp with time zone,
    updated_at timestamp with time zone,
    gap_report jsonb,
    gap_report_generated_at timestamp with time zone
);


--
-- Name: resumes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.resumes (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    job_application_id uuid,
    version integer DEFAULT 1 NOT NULL,
    content_json jsonb NOT NULL,
    rendered_html text,
    source_chunk_ids uuid[],
    generated_at timestamp with time zone DEFAULT now() NOT NULL,
    is_active boolean DEFAULT false NOT NULL,
    label text DEFAULT ''::text NOT NULL,
    pdf_s3_key text,
    ats_check_json jsonb
);


--
-- Name: retrieval_probe_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.retrieval_probe_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    probed_at timestamp with time zone DEFAULT now() NOT NULL,
    sync_type text,
    retrieval_mode text,
    sampled integer,
    recall_at_3 numeric(4,3),
    mrr numeric(4,3),
    mean_top_similarity numeric(5,4),
    score numeric(4,3),
    breakdown jsonb DEFAULT '{}'::jsonb NOT NULL,
    github_repo_id bigint
);


--
-- Name: role_aliases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_aliases (
    alias text NOT NULL,
    family_key text NOT NULL,
    curation public.role_curation_enum DEFAULT 'curated'::public.role_curation_enum NOT NULL,
    source text DEFAULT 'seed'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: role_learning_candidates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_learning_candidates (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    family_key text NOT NULL,
    candidate_type text NOT NULL,
    value text NOT NULL,
    contributing_user_id uuid NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT role_learning_candidates_candidate_type_check CHECK ((candidate_type = ANY (ARRAY['alias'::text, 'vocabulary'::text, 'transferable_skill'::text, 'family'::text])))
);


--
-- Name: role_ontology; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_ontology (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    family_key text NOT NULL,
    display_name text NOT NULL,
    role_class public.role_class_enum NOT NULL,
    canonical_responsibilities text[] DEFAULT '{}'::text[] NOT NULL,
    vocabulary text[] DEFAULT '{}'::text[] NOT NULL,
    transferable_skills text[] DEFAULT '{}'::text[] NOT NULL,
    industry_notes text DEFAULT ''::text NOT NULL,
    curation public.role_curation_enum DEFAULT 'curated'::public.role_curation_enum NOT NULL,
    popularity_score integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    source text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: semantic_cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.semantic_cache (
    id bigint NOT NULL,
    scope text NOT NULL,
    kb_tag text NOT NULL,
    query_text text NOT NULL,
    query_embedding public.vector(1024) NOT NULL,
    response jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    hit_count integer DEFAULT 0 NOT NULL
);


--
-- Name: semantic_cache_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.semantic_cache_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: semantic_cache_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.semantic_cache_id_seq OWNED BY public.semantic_cache.id;


--
-- Name: skill_aliases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.skill_aliases (
    alias text NOT NULL,
    skill_id uuid NOT NULL,
    source text
);


--
-- Name: skill_ontology; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.skill_ontology (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    canonical_name text NOT NULL,
    display_name text NOT NULL,
    category text NOT NULL,
    curation_level text DEFAULT 'curated'::text NOT NULL,
    source text,
    is_active boolean DEFAULT true NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    embedding public.vector(1024),
    source_licence text,
    source_url text,
    CONSTRAINT skill_ontology_category_check CHECK ((category = ANY (ARRAY['language'::text, 'backend'::text, 'frontend'::text, 'infrastructure'::text, 'devops'::text, 'data'::text, 'ml'::text, 'observability'::text, 'security'::text, 'testing'::text, 'api'::text, 'database'::text, 'architecture'::text, 'cloud'::text, 'other'::text]))),
    CONSTRAINT skill_ontology_curation_level_check CHECK ((curation_level = ANY (ARRAY['curated'::text, 'auto_imported'::text, 'candidate'::text])))
);


--
-- Name: stage_expectations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.stage_expectations (
    id text NOT NULL,
    company_type text NOT NULL,
    role_family text NOT NULL,
    stage text NOT NULL,
    focus_areas jsonb DEFAULT '[]'::jsonb NOT NULL,
    question_patterns jsonb DEFAULT '[]'::jsonb NOT NULL,
    expectation_note text,
    source text NOT NULL,
    as_of date NOT NULL
);


--
-- Name: story_candidates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.story_candidates (
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    story_type text NOT NULL,
    anchor_key text NOT NULL,
    anchors jsonb NOT NULL,
    confidence real NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: system_design_concerns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.system_design_concerns (
    concern_id text NOT NULL,
    category text NOT NULL,
    concern_question text NOT NULL,
    why_interviewers_ask text NOT NULL,
    detection_signals jsonb DEFAULT '[]'::jsonb NOT NULL,
    implementation_patterns jsonb DEFAULT '[]'::jsonb NOT NULL,
    follow_up_questions jsonb DEFAULT '[]'::jsonb NOT NULL,
    gap_signals jsonb DEFAULT '[]'::jsonb NOT NULL,
    jd_signal_keywords jsonb DEFAULT '[]'::jsonb NOT NULL,
    importance smallint DEFAULT 5 NOT NULL,
    source text NOT NULL,
    as_of date NOT NULL
);


--
-- Name: tavily_cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tavily_cache (
    query_hash text NOT NULL,
    query_text text NOT NULL,
    max_results smallint NOT NULL,
    results jsonb NOT NULL,
    fetched_at timestamp with time zone DEFAULT now() NOT NULL,
    hit_count integer DEFAULT 0 NOT NULL
);


--
-- Name: tech_skill_map; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tech_skill_map (
    tech_canonical text NOT NULL,
    skill_canonical text NOT NULL,
    source text DEFAULT 'seed'::text NOT NULL,
    confidence real DEFAULT 1.0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: technology_aliases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.technology_aliases (
    alias text NOT NULL,
    technology_id uuid NOT NULL,
    source text,
    prose_safe boolean
);


--
-- Name: COLUMN technology_aliases.prose_safe; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.technology_aliases.prose_safe IS 'NULL=unclassified; true=safe to match in free-form prose; false=structured-context only';


--
-- Name: technology_candidates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.technology_candidates (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    raw_name text NOT NULL,
    normalized_name text NOT NULL,
    ecosystem text DEFAULT 'unknown'::text NOT NULL,
    first_seen_at timestamp with time zone DEFAULT now() NOT NULL,
    occurrence_count integer DEFAULT 0 NOT NULL,
    user_count integer DEFAULT 0 NOT NULL,
    example_repos jsonb DEFAULT '[]'::jsonb NOT NULL,
    suggested_canonical uuid,
    suggested_category text,
    resolved_at timestamp with time zone,
    resolution text,
    CONSTRAINT technology_candidates_resolution_check CHECK ((resolution = ANY (ARRAY['promoted'::text, 'aliased'::text, 'ignored'::text, 'duplicate'::text])))
);


--
-- Name: technology_evidence; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.technology_evidence (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    commit_sha text NOT NULL,
    technology_id uuid,
    raw_name text NOT NULL,
    ecosystem text,
    source_layer text NOT NULL,
    file_path text NOT NULL,
    line_start integer,
    line_end integer,
    confidence real,
    extracted_at_ontology_version integer NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint,
    purl text,
    version text,
    CONSTRAINT technology_evidence_source_layer_check CHECK ((source_layer = ANY (ARRAY['syft'::text, 'treesitter'::text, 'iac'::text, 'dockerfile'::text, 'readme'::text, 'code-prose'::text, 'github-sbom'::text])))
);


--
-- Name: CONSTRAINT technology_evidence_source_layer_check ON technology_evidence; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT technology_evidence_source_layer_check ON public.technology_evidence IS 'Adds github-sbom for the GitHub dependency-graph SBOM cross-check/fallback lane (FOLLOWUP item 3, slice 5).';


--
-- Name: technology_ontology; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.technology_ontology (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    canonical_name text NOT NULL,
    display_name text NOT NULL,
    category text NOT NULL,
    curation_level text DEFAULT 'curated'::text NOT NULL,
    source text,
    popularity_score integer DEFAULT 0 NOT NULL,
    is_active boolean DEFAULT true NOT NULL,
    notes text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT technology_ontology_category_check CHECK ((category = ANY (ARRAY['language'::text, 'framework_web'::text, 'framework_mobile'::text, 'framework_ml'::text, 'runtime'::text, 'database_relational'::text, 'database_nosql'::text, 'database_vector'::text, 'database_search'::text, 'database_kv'::text, 'message_broker'::text, 'observability'::text, 'cloud_compute'::text, 'cloud_storage'::text, 'cloud_database'::text, 'cloud_serverless'::text, 'cloud_networking'::text, 'cloud_security'::text, 'iac'::text, 'ci_cd'::text, 'container_runtime'::text, 'orchestration'::text, 'api_protocol'::text, 'testing'::text, 'build_tool'::text, 'package_manager'::text, 'auth'::text, 'payment'::text, 'ai_platform'::text, 'developer_tool'::text]))),
    CONSTRAINT technology_ontology_curation_level_check CHECK ((curation_level = ANY (ARRAY['curated'::text, 'auto_imported'::text, 'candidate'::text])))
);


--
-- Name: technology_parity_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.technology_parity_runs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    commit_sha text NOT NULL,
    ontology_version integer NOT NULL,
    l1_canonical_count integer NOT NULL,
    llm_canonical_count integer NOT NULL,
    llm_unresolvable_count integer NOT NULL,
    intersection_count integer NOT NULL,
    recall real NOT NULL,
    l1_only_examples jsonb DEFAULT '[]'::jsonb NOT NULL,
    llm_only_examples jsonb DEFAULT '[]'::jsonb NOT NULL,
    ran_at timestamp with time zone DEFAULT now() NOT NULL,
    github_repo_id bigint
);


--
-- Name: technology_relationships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.technology_relationships (
    from_id uuid NOT NULL,
    to_id uuid NOT NULL,
    kind text NOT NULL,
    transfer_class text,
    transfer_tier text,
    transfer_basis text,
    CONSTRAINT technology_relationships_kind_check CHECK ((kind = ANY (ARRAY['runs_on'::text, 'implements'::text, 'part_of'::text, 'succeeds'::text, 'related_to'::text]))),
    CONSTRAINT technology_relationships_transfer_tier_check CHECK (((transfer_tier IS NULL) OR (transfer_tier = ANY (ARRAY['full'::text, 'partial'::text]))))
);


--
-- Name: tier_config; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tier_config (
    id smallint DEFAULT 1 NOT NULL,
    config jsonb NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_by uuid,
    CONSTRAINT tier_config_id_check CHECK ((id = 1))
);


--
-- Name: trial_nudges; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trial_nudges (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    nudge_day integer NOT NULL,
    delivered_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT trial_nudges_nudge_day_check CHECK ((nudge_day = ANY (ARRAY[7, 12])))
);


--
-- Name: unified_parity_runs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.unified_parity_runs (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    repo_full_name text NOT NULL,
    commit_sha text NOT NULL,
    source_layer text NOT NULL,
    legacy_count integer NOT NULL,
    unified_count integer NOT NULL,
    intersection_count integer NOT NULL,
    legacy_only_examples jsonb DEFAULT '[]'::jsonb NOT NULL,
    unified_only_examples jsonb DEFAULT '[]'::jsonb NOT NULL,
    ran_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: usage_quotas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usage_quotas (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    feature text NOT NULL,
    period_month date NOT NULL,
    count integer DEFAULT 0 NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_career_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_career_history (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    import_id uuid,
    entry_type text NOT NULL,
    raw_data jsonb DEFAULT '{}'::jsonb NOT NULL,
    enriched_data jsonb,
    enrichment_status text DEFAULT 'pending'::text NOT NULL,
    enrichment_skipped_reason text,
    display_order integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_identities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_identities (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    cognito_sub text NOT NULL,
    provider text NOT NULL,
    provider_user_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_profile_rollup; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_profile_rollup (
    user_id uuid NOT NULL,
    project_repo_count integer DEFAULT 0 NOT NULL,
    total_repo_count integer DEFAULT 0 NOT NULL,
    methodology_version integer DEFAULT 1 NOT NULL,
    rollup jsonb DEFAULT '{}'::jsonb NOT NULL,
    refreshed_at timestamp with time zone DEFAULT now() NOT NULL,
    mirror jsonb,
    reveal jsonb,
    synthesis_refreshed_at timestamp with time zone,
    direction jsonb,
    reconciliation jsonb,
    diagnostic jsonb,
    synthesis_input_hash text
);


--
-- Name: user_token_budgets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_token_budgets (
    user_id uuid NOT NULL,
    monthly_limit_cents integer DEFAULT 500 NOT NULL,
    alert_threshold_pct smallint DEFAULT 80 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    email text NOT NULL,
    full_name text,
    avatar_url text,
    plan text DEFAULT 'free'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    auth_provider text,
    role text DEFAULT 'user'::text NOT NULL,
    trial_started_at timestamp with time zone,
    trial_ends_at timestamp with time zone,
    stripe_customer_id text,
    stripe_subscription_id text,
    subscription_status text,
    cancel_at_period_end boolean DEFAULT false NOT NULL,
    current_period_end timestamp with time zone,
    deleted_at timestamp with time zone,
    deletion_reason text,
    chatbot_enabled boolean DEFAULT false NOT NULL,
    is_portfolio_owner boolean DEFAULT false NOT NULL,
    CONSTRAINT users_plan_check CHECK ((plan = ANY (ARRAY['free'::text, 'pro'::text, 'premium'::text]))),
    CONSTRAINT users_role_check CHECK ((role = ANY (ARRAY['user'::text, 'admin'::text, 'super_admin'::text]))),
    CONSTRAINT users_subscription_status_check CHECK ((subscription_status = ANY (ARRAY['active'::text, 'past_due'::text, 'canceled'::text, 'unpaid'::text, NULL::text])))
);


--
-- Name: COLUMN users.cancel_at_period_end; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.cancel_at_period_end IS 'TRUE when subscription is set to cancel at period end. Cleared on reactivate or after Stripe transitions the user to free.';


--
-- Name: COLUMN users.current_period_end; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.current_period_end IS 'End of the current Stripe billing period. Used by the billing UI to show "Cancels on…" / "Renews on…".';


--
-- Name: COLUMN users.deleted_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.deleted_at IS 'Set when the user clicks "Delete account". 410 Gone returned by admin-api for any further request. Hard-deleted by the daily sweep after 30 days.';


--
-- Name: COLUMN users.deletion_reason; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.users.deletion_reason IS 'Free-text reason captured at deletion time. Used for churn analytics; not displayed back to the user.';


--
-- Name: webhook_events_seen; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.webhook_events_seen (
    event_id text NOT NULL,
    type text NOT NULL,
    received_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: semantic_cache id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.semantic_cache ALTER COLUMN id SET DEFAULT nextval('public.semantic_cache_id_seq'::regclass);


--
-- Name: ai_evidence ai_evidence_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_evidence
    ADD CONSTRAINT ai_evidence_pkey PRIMARY KEY (id);


--
-- Name: ai_scanned_commits ai_scanned_commits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_scanned_commits
    ADD CONSTRAINT ai_scanned_commits_pkey PRIMARY KEY (user_id, repo_full_name, commit_sha);


--
-- Name: ai_topics ai_topics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_topics
    ADD CONSTRAINT ai_topics_pkey PRIMARY KEY (canonical_name);


--
-- Name: api_keys api_keys_key_hash_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_key_hash_key UNIQUE (key_hash);


--
-- Name: api_keys api_keys_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_pkey PRIMARY KEY (id);


--
-- Name: app_config app_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_config
    ADD CONSTRAINT app_config_pkey PRIMARY KEY (key);


--
-- Name: application_stage_feedback application_stage_feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_stage_feedback
    ADD CONSTRAINT application_stage_feedback_pkey PRIMARY KEY (id);


--
-- Name: article_comments article_comments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_comments
    ADD CONSTRAINT article_comments_pkey PRIMARY KEY (id);


--
-- Name: article_likes article_likes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_likes
    ADD CONSTRAINT article_likes_pkey PRIMARY KEY (article_slug, session_id);


--
-- Name: article_topic_candidates article_topic_candidates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_topic_candidates
    ADD CONSTRAINT article_topic_candidates_pkey PRIMARY KEY (id);


--
-- Name: articles articles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT articles_pkey PRIMARY KEY (id);


--
-- Name: articles articles_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT articles_slug_key UNIQUE (slug);


--
-- Name: chat_messages chat_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_pkey PRIMARY KEY (id);


--
-- Name: chat_sessions chat_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_sessions
    ADD CONSTRAINT chat_sessions_pkey PRIMARY KEY (id);


--
-- Name: chunk_enrichment_cache chunk_enrichment_cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chunk_enrichment_cache
    ADD CONSTRAINT chunk_enrichment_cache_pkey PRIMARY KEY (user_id, content_hash);


--
-- Name: coaching_content coaching_content_job_application_id_stage_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coaching_content
    ADD CONSTRAINT coaching_content_job_application_id_stage_type_key UNIQUE (job_application_id, stage_type);


--
-- Name: coaching_content coaching_content_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coaching_content
    ADD CONSTRAINT coaching_content_pkey PRIMARY KEY (id);


--
-- Name: comp_benchmarks comp_benchmarks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comp_benchmarks
    ADD CONSTRAINT comp_benchmarks_pkey PRIMARY KEY (id);


--
-- Name: comp_benchmarks comp_benchmarks_role_family_seniority_region_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comp_benchmarks
    ADD CONSTRAINT comp_benchmarks_role_family_seniority_region_key UNIQUE (role_family, seniority, region);


--
-- Name: company_interview_profiles company_interview_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_interview_profiles
    ADD CONSTRAINT company_interview_profiles_pkey PRIMARY KEY (company_key);


--
-- Name: company_type_framing company_type_framing_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.company_type_framing
    ADD CONSTRAINT company_type_framing_pkey PRIMARY KEY (company_type);


--
-- Name: concept_evidence concept_evidence_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.concept_evidence
    ADD CONSTRAINT concept_evidence_pkey PRIMARY KEY (id);


--
-- Name: concept_evidence concept_evidence_user_id_repo_full_name_skill_id_detector_f_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.concept_evidence
    ADD CONSTRAINT concept_evidence_user_id_repo_full_name_skill_id_detector_f_key UNIQUE (user_id, repo_full_name, skill_id, detector, file_path);


--
-- Name: devops_topic_mappings devops_topic_mappings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devops_topic_mappings
    ADD CONSTRAINT devops_topic_mappings_pkey PRIMARY KEY (canonical_topic_name);


--
-- Name: document_embeddings document_embeddings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_embeddings
    ADD CONSTRAINT document_embeddings_pkey PRIMARY KEY (id);


--
-- Name: dsa_evidence dsa_evidence_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dsa_evidence
    ADD CONSTRAINT dsa_evidence_pkey PRIMARY KEY (id);


--
-- Name: dsa_scanned_commits dsa_scanned_commits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dsa_scanned_commits
    ADD CONSTRAINT dsa_scanned_commits_pkey PRIMARY KEY (user_id, repo_full_name, commit_sha);


--
-- Name: dsa_topics dsa_topics_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dsa_topics
    ADD CONSTRAINT dsa_topics_pkey PRIMARY KEY (canonical_name);


--
-- Name: evidence_provenance evidence_provenance_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.evidence_provenance
    ADD CONSTRAINT evidence_provenance_pkey PRIMARY KEY (id);


--
-- Name: experience_embeddings experience_embeddings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_embeddings
    ADD CONSTRAINT experience_embeddings_pkey PRIMARY KEY (id);


--
-- Name: ingestion_audit_log ingestion_audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ingestion_audit_log
    ADD CONSTRAINT ingestion_audit_log_pkey PRIMARY KEY (id);


--
-- Name: interview_stages interview_stages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interview_stages
    ADD CONSTRAINT interview_stages_pkey PRIMARY KEY (id);


--
-- Name: job_applications job_applications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_applications
    ADD CONSTRAINT job_applications_pkey PRIMARY KEY (id);


--
-- Name: leadership_principles leadership_principles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.leadership_principles
    ADD CONSTRAINT leadership_principles_pkey PRIMARY KEY (principle_id);


--
-- Name: oauth_connections oauth_connections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oauth_connections
    ADD CONSTRAINT oauth_connections_pkey PRIMARY KEY (id);


--
-- Name: oauth_connections oauth_connections_user_id_provider_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oauth_connections
    ADD CONSTRAINT oauth_connections_user_id_provider_key UNIQUE (user_id, provider);


--
-- Name: ontology_import_runs ontology_import_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_import_runs
    ADD CONSTRAINT ontology_import_runs_pkey PRIMARY KEY (id);


--
-- Name: ontology_import_sources ontology_import_sources_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_import_sources
    ADD CONSTRAINT ontology_import_sources_pkey PRIMARY KEY (technology_id, source);


--
-- Name: ontology_resolution_gap ontology_resolution_gap_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_resolution_gap
    ADD CONSTRAINT ontology_resolution_gap_pkey PRIMARY KEY (id);


--
-- Name: ontology_review_queue ontology_review_queue_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_review_queue
    ADD CONSTRAINT ontology_review_queue_pkey PRIMARY KEY (id);


--
-- Name: ontology_review_queue ontology_review_queue_raw_name_ecosystem_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_review_queue
    ADD CONSTRAINT ontology_review_queue_raw_name_ecosystem_key UNIQUE (raw_name, ecosystem);


--
-- Name: ontology_skipped_imports ontology_skipped_imports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_skipped_imports
    ADD CONSTRAINT ontology_skipped_imports_pkey PRIMARY KEY (id);


--
-- Name: ontology_skipped_imports ontology_skipped_imports_raw_name_ecosystem_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_skipped_imports
    ADD CONSTRAINT ontology_skipped_imports_raw_name_ecosystem_key UNIQUE (raw_name, ecosystem);


--
-- Name: ontology_version ontology_version_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_version
    ADD CONSTRAINT ontology_version_pkey PRIMARY KEY (singleton);


--
-- Name: pending_subscriptions pending_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pending_subscriptions
    ADD CONSTRAINT pending_subscriptions_pkey PRIMARY KEY (email);


--
-- Name: pending_subscriptions pending_subscriptions_stripe_customer_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pending_subscriptions
    ADD CONSTRAINT pending_subscriptions_stripe_customer_id_key UNIQUE (stripe_customer_id);


--
-- Name: pipeline_runs pipeline_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pipeline_runs
    ADD CONSTRAINT pipeline_runs_pkey PRIMARY KEY (id);


--
-- Name: plan_events plan_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plan_events
    ADD CONSTRAINT plan_events_pkey PRIMARY KEY (id);


--
-- Name: prep_scaffolds prep_scaffolds_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prep_scaffolds
    ADD CONSTRAINT prep_scaffolds_pkey PRIMARY KEY (id);


--
-- Name: project_archetypes project_archetypes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_archetypes
    ADD CONSTRAINT project_archetypes_pkey PRIMARY KEY (id);


--
-- Name: project_architecture project_architecture_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_architecture
    ADD CONSTRAINT project_architecture_pkey PRIMARY KEY (id);


--
-- Name: project_architecture project_architecture_project_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_architecture
    ADD CONSTRAINT project_architecture_project_id_key UNIQUE (project_id);


--
-- Name: project_challenges project_challenges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_challenges
    ADD CONSTRAINT project_challenges_pkey PRIMARY KEY (id);


--
-- Name: project_components project_components_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_components
    ADD CONSTRAINT project_components_pkey PRIMARY KEY (id);


--
-- Name: project_decisions project_decisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_decisions
    ADD CONSTRAINT project_decisions_pkey PRIMARY KEY (id);


--
-- Name: project_depth_markers project_depth_markers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_depth_markers
    ADD CONSTRAINT project_depth_markers_pkey PRIMARY KEY (id);


--
-- Name: project_depth_markers project_depth_markers_project_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_depth_markers
    ADD CONSTRAINT project_depth_markers_project_id_key UNIQUE (project_id);


--
-- Name: project_highlights project_highlights_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_highlights
    ADD CONSTRAINT project_highlights_pkey PRIMARY KEY (id);


--
-- Name: project_repositories project_repositories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_repositories
    ADD CONSTRAINT project_repositories_pkey PRIMARY KEY (id);


--
-- Name: project_repositories project_repositories_project_component_id_repository_id_sub_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_repositories
    ADD CONSTRAINT project_repositories_project_component_id_repository_id_sub_key UNIQUE (project_component_id, repository_id, subpath);


--
-- Name: project_resume_bullets project_resume_bullets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_resume_bullets
    ADD CONSTRAINT project_resume_bullets_pkey PRIMARY KEY (id);


--
-- Name: project_resume_bullets project_resume_bullets_project_id_angle_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_resume_bullets
    ADD CONSTRAINT project_resume_bullets_project_id_angle_key UNIQUE (project_id, angle);


--
-- Name: project_stack_items project_stack_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_stack_items
    ADD CONSTRAINT project_stack_items_pkey PRIMARY KEY (id);


--
-- Name: project_stage_overlays project_stage_overlays_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_stage_overlays
    ADD CONSTRAINT project_stage_overlays_pkey PRIMARY KEY (archetype_id, stage);


--
-- Name: project_system_tours project_system_tours_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_system_tours
    ADD CONSTRAINT project_system_tours_pkey PRIMARY KEY (project_id);


--
-- Name: project_tags project_tags_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_tags
    ADD CONSTRAINT project_tags_pkey PRIMARY KEY (project_id, tag);


--
-- Name: projects projects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_pkey PRIMARY KEY (id);


--
-- Name: projects projects_user_id_slug_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_user_id_slug_key UNIQUE (user_id, slug);


--
-- Name: prompt_feedback prompt_feedback_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_feedback
    ADD CONSTRAINT prompt_feedback_pkey PRIMARY KEY (id);


--
-- Name: prompt_invocations prompt_invocations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_invocations
    ADD CONSTRAINT prompt_invocations_pkey PRIMARY KEY (id);


--
-- Name: rag_eval_results rag_eval_results_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_eval_results
    ADD CONSTRAINT rag_eval_results_pkey PRIMARY KEY (id);


--
-- Name: rag_eval_runs rag_eval_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_eval_runs
    ADD CONSTRAINT rag_eval_runs_pkey PRIMARY KEY (id);


--
-- Name: repo_commit_files repo_commit_files_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_files
    ADD CONSTRAINT repo_commit_files_pkey PRIMARY KEY (id);


--
-- Name: repo_commit_files repo_commit_files_repository_id_commit_sha_file_path_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_files
    ADD CONSTRAINT repo_commit_files_repository_id_commit_sha_file_path_key UNIQUE (repository_id, commit_sha, file_path);


--
-- Name: repo_commit_perf repo_commit_perf_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_perf
    ADD CONSTRAINT repo_commit_perf_pkey PRIMARY KEY (id);


--
-- Name: repo_commit_perf repo_commit_perf_repository_id_commit_sha_metric_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_perf
    ADD CONSTRAINT repo_commit_perf_repository_id_commit_sha_metric_name_key UNIQUE (repository_id, commit_sha, metric_name);


--
-- Name: repo_commits repo_commits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commits
    ADD CONSTRAINT repo_commits_pkey PRIMARY KEY (id);


--
-- Name: repo_commits repo_commits_repository_id_sha_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commits
    ADD CONSTRAINT repo_commits_repository_id_sha_key UNIQUE (repository_id, sha);


--
-- Name: repo_contributors repo_contributors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_contributors
    ADD CONSTRAINT repo_contributors_pkey PRIMARY KEY (id);


--
-- Name: repo_contributors repo_contributors_repository_id_login_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_contributors
    ADD CONSTRAINT repo_contributors_repository_id_login_key UNIQUE (repository_id, login);


--
-- Name: repo_evidence_quality repo_evidence_quality_pipeline_run_id_repo_full_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_evidence_quality
    ADD CONSTRAINT repo_evidence_quality_pipeline_run_id_repo_full_name_key UNIQUE (pipeline_run_id, repo_full_name);


--
-- Name: repo_evidence_quality repo_evidence_quality_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_evidence_quality
    ADD CONSTRAINT repo_evidence_quality_pkey PRIMARY KEY (id);


--
-- Name: repo_facts repo_facts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_facts
    ADD CONSTRAINT repo_facts_pkey PRIMARY KEY (user_id, repo_full_name);


--
-- Name: repo_file_state repo_file_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_file_state
    ADD CONSTRAINT repo_file_state_pkey PRIMARY KEY (user_id, repo_full_name, file_path);


--
-- Name: repo_profile repo_profile_pipeline_run_id_repo_full_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_profile
    ADD CONSTRAINT repo_profile_pipeline_run_id_repo_full_name_key UNIQUE (pipeline_run_id, repo_full_name);


--
-- Name: repo_profile repo_profile_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_profile
    ADD CONSTRAINT repo_profile_pkey PRIMARY KEY (id);


--
-- Name: repo_pull_requests repo_pull_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_pull_requests
    ADD CONSTRAINT repo_pull_requests_pkey PRIMARY KEY (id);


--
-- Name: repo_pull_requests repo_pull_requests_repository_id_number_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_pull_requests
    ADD CONSTRAINT repo_pull_requests_repository_id_number_key UNIQUE (repository_id, number);


--
-- Name: repo_sync_state repo_sync_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_sync_state
    ADD CONSTRAINT repo_sync_state_pkey PRIMARY KEY (user_id, repo_full_name);


--
-- Name: repositories repositories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repositories
    ADD CONSTRAINT repositories_pkey PRIMARY KEY (id);


--
-- Name: repository_profile_embeddings repository_profile_embeddings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profile_embeddings
    ADD CONSTRAINT repository_profile_embeddings_pkey PRIMARY KEY (id);


--
-- Name: repository_profile_embeddings repository_profile_embeddings_profile_id_chunk_type_content_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profile_embeddings
    ADD CONSTRAINT repository_profile_embeddings_profile_id_chunk_type_content_key UNIQUE (profile_id, chunk_type, content_hash);


--
-- Name: repository_profiles repository_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profiles
    ADD CONSTRAINT repository_profiles_pkey PRIMARY KEY (id);


--
-- Name: repository_profiles repository_profiles_user_id_repo_full_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profiles
    ADD CONSTRAINT repository_profiles_user_id_repo_full_name_key UNIQUE (user_id, repo_full_name);


--
-- Name: resume_import_corrections resume_import_corrections_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resume_import_corrections
    ADD CONSTRAINT resume_import_corrections_pkey PRIMARY KEY (id);


--
-- Name: resume_imports resume_imports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resume_imports
    ADD CONSTRAINT resume_imports_pkey PRIMARY KEY (id);


--
-- Name: resumes resumes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resumes
    ADD CONSTRAINT resumes_pkey PRIMARY KEY (id);


--
-- Name: retrieval_probe_history retrieval_probe_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.retrieval_probe_history
    ADD CONSTRAINT retrieval_probe_history_pkey PRIMARY KEY (id);


--
-- Name: role_aliases role_aliases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_aliases
    ADD CONSTRAINT role_aliases_pkey PRIMARY KEY (alias);


--
-- Name: role_learning_candidates role_learning_candidates_family_key_candidate_type_value_co_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_learning_candidates
    ADD CONSTRAINT role_learning_candidates_family_key_candidate_type_value_co_key UNIQUE (family_key, candidate_type, value, contributing_user_id);


--
-- Name: role_learning_candidates role_learning_candidates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_learning_candidates
    ADD CONSTRAINT role_learning_candidates_pkey PRIMARY KEY (id);


--
-- Name: role_ontology role_ontology_family_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_ontology
    ADD CONSTRAINT role_ontology_family_key_key UNIQUE (family_key);


--
-- Name: role_ontology role_ontology_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_ontology
    ADD CONSTRAINT role_ontology_pkey PRIMARY KEY (id);


--
-- Name: semantic_cache semantic_cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.semantic_cache
    ADD CONSTRAINT semantic_cache_pkey PRIMARY KEY (id);


--
-- Name: skill_aliases skill_aliases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skill_aliases
    ADD CONSTRAINT skill_aliases_pkey PRIMARY KEY (alias);


--
-- Name: skill_ontology skill_ontology_canonical_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skill_ontology
    ADD CONSTRAINT skill_ontology_canonical_name_key UNIQUE (canonical_name);


--
-- Name: skill_ontology skill_ontology_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skill_ontology
    ADD CONSTRAINT skill_ontology_pkey PRIMARY KEY (id);


--
-- Name: stage_expectations stage_expectations_company_type_role_family_stage_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stage_expectations
    ADD CONSTRAINT stage_expectations_company_type_role_family_stage_key UNIQUE (company_type, role_family, stage);


--
-- Name: stage_expectations stage_expectations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.stage_expectations
    ADD CONSTRAINT stage_expectations_pkey PRIMARY KEY (id);


--
-- Name: story_candidates story_candidates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.story_candidates
    ADD CONSTRAINT story_candidates_pkey PRIMARY KEY (user_id, repo_full_name, story_type, anchor_key);


--
-- Name: system_design_concerns system_design_concerns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.system_design_concerns
    ADD CONSTRAINT system_design_concerns_pkey PRIMARY KEY (concern_id);


--
-- Name: tavily_cache tavily_cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tavily_cache
    ADD CONSTRAINT tavily_cache_pkey PRIMARY KEY (query_hash);


--
-- Name: tech_skill_map tech_skill_map_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tech_skill_map
    ADD CONSTRAINT tech_skill_map_pkey PRIMARY KEY (tech_canonical, skill_canonical);


--
-- Name: technology_aliases technology_aliases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_aliases
    ADD CONSTRAINT technology_aliases_pkey PRIMARY KEY (alias);


--
-- Name: technology_candidates technology_candidates_normalized_name_ecosystem_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_candidates
    ADD CONSTRAINT technology_candidates_normalized_name_ecosystem_key UNIQUE (normalized_name, ecosystem);


--
-- Name: technology_candidates technology_candidates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_candidates
    ADD CONSTRAINT technology_candidates_pkey PRIMARY KEY (id);


--
-- Name: technology_evidence technology_evidence_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_evidence
    ADD CONSTRAINT technology_evidence_pkey PRIMARY KEY (id);


--
-- Name: technology_ontology technology_ontology_canonical_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_ontology
    ADD CONSTRAINT technology_ontology_canonical_name_key UNIQUE (canonical_name);


--
-- Name: technology_ontology technology_ontology_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_ontology
    ADD CONSTRAINT technology_ontology_pkey PRIMARY KEY (id);


--
-- Name: technology_parity_runs technology_parity_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_parity_runs
    ADD CONSTRAINT technology_parity_runs_pkey PRIMARY KEY (id);


--
-- Name: technology_relationships technology_relationships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_relationships
    ADD CONSTRAINT technology_relationships_pkey PRIMARY KEY (from_id, to_id, kind);


--
-- Name: tier_config tier_config_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tier_config
    ADD CONSTRAINT tier_config_pkey PRIMARY KEY (id);


--
-- Name: trial_nudges trial_nudges_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trial_nudges
    ADD CONSTRAINT trial_nudges_pkey PRIMARY KEY (id);


--
-- Name: trial_nudges trial_nudges_user_id_nudge_day_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trial_nudges
    ADD CONSTRAINT trial_nudges_user_id_nudge_day_key UNIQUE (user_id, nudge_day);


--
-- Name: unified_parity_runs unified_parity_runs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unified_parity_runs
    ADD CONSTRAINT unified_parity_runs_pkey PRIMARY KEY (id);


--
-- Name: usage_quotas usage_quotas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usage_quotas
    ADD CONSTRAINT usage_quotas_pkey PRIMARY KEY (id);


--
-- Name: usage_quotas usage_quotas_user_id_feature_period_month_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usage_quotas
    ADD CONSTRAINT usage_quotas_user_id_feature_period_month_key UNIQUE (user_id, feature, period_month);


--
-- Name: user_career_history user_career_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_career_history
    ADD CONSTRAINT user_career_history_pkey PRIMARY KEY (id);


--
-- Name: user_identities user_identities_cognito_sub_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_identities
    ADD CONSTRAINT user_identities_cognito_sub_key UNIQUE (cognito_sub);


--
-- Name: user_identities user_identities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_identities
    ADD CONSTRAINT user_identities_pkey PRIMARY KEY (id);


--
-- Name: user_identities user_identities_user_id_provider_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_identities
    ADD CONSTRAINT user_identities_user_id_provider_key UNIQUE (user_id, provider);


--
-- Name: user_profile_rollup user_profile_rollup_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profile_rollup
    ADD CONSTRAINT user_profile_rollup_pkey PRIMARY KEY (user_id);


--
-- Name: user_token_budgets user_token_budgets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_token_budgets
    ADD CONSTRAINT user_token_budgets_pkey PRIMARY KEY (user_id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_stripe_customer_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_stripe_customer_id_key UNIQUE (stripe_customer_id);


--
-- Name: users users_stripe_subscription_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_stripe_subscription_id_key UNIQUE (stripe_subscription_id);


--
-- Name: webhook_events_seen webhook_events_seen_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.webhook_events_seen
    ADD CONSTRAINT webhook_events_seen_pkey PRIMARY KEY (event_id);


--
-- Name: asf_app_stage_uniq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX asf_app_stage_uniq ON public.application_stage_feedback USING btree (job_application_id, stage_type);


--
-- Name: asf_user_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX asf_user_idx ON public.application_stage_feedback USING btree (user_id);


--
-- Name: idx_ai_evidence_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ai_evidence_user_ghid ON public.ai_evidence USING btree (user_id, github_repo_id);


--
-- Name: idx_ai_evidence_user_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ai_evidence_user_repo ON public.ai_evidence USING btree (user_id, repo_full_name);


--
-- Name: idx_ai_scanned_commits_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ai_scanned_commits_user_ghid ON public.ai_scanned_commits USING btree (user_id, github_repo_id);


--
-- Name: idx_article_comments_ip_recent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_article_comments_ip_recent ON public.article_comments USING btree (ip_address, created_at DESC);


--
-- Name: idx_article_comments_moderation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_article_comments_moderation ON public.article_comments USING btree (status, created_at DESC);


--
-- Name: idx_article_comments_slug_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_article_comments_slug_status ON public.article_comments USING btree (article_slug, status, created_at);


--
-- Name: idx_article_likes_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_article_likes_slug ON public.article_likes USING btree (article_slug);


--
-- Name: idx_article_topic_candidates_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_article_topic_candidates_repo ON public.article_topic_candidates USING btree (user_id, github_repo_id, status);


--
-- Name: idx_articles_author_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_articles_author_id ON public.articles USING btree (author_id);


--
-- Name: idx_articles_destinations; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_articles_destinations ON public.articles USING gin (destinations);


--
-- Name: idx_articles_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_articles_slug ON public.articles USING btree (slug);


--
-- Name: idx_articles_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_articles_status ON public.articles USING btree (status, published_at DESC);


--
-- Name: idx_articles_tags; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_articles_tags ON public.articles USING gin (tags);


--
-- Name: idx_articles_tsv; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_articles_tsv ON public.articles USING gin (content_tsv);


--
-- Name: idx_career_history_import; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_career_history_import ON public.user_career_history USING btree (import_id) WHERE (import_id IS NOT NULL);


--
-- Name: idx_career_history_pending_enrichment; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_career_history_pending_enrichment ON public.user_career_history USING btree (user_id, created_at) WHERE ((enrichment_status = 'pending'::text) AND (entry_type = 'experience'::text));


--
-- Name: idx_career_history_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_career_history_user ON public.user_career_history USING btree (user_id, entry_type, display_order);


--
-- Name: idx_chat_messages_session; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_session ON public.chat_messages USING btree (session_id, created_at);


--
-- Name: idx_chat_messages_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_messages_user ON public.chat_messages USING btree (user_id);


--
-- Name: idx_chat_sessions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_sessions_user ON public.chat_sessions USING btree (user_id);


--
-- Name: idx_chat_sessions_user_updated; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_sessions_user_updated ON public.chat_sessions USING btree (user_id, updated_at DESC);


--
-- Name: idx_coaching_content_job_app; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_coaching_content_job_app ON public.coaching_content USING btree (job_application_id);


--
-- Name: idx_concept_evidence_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_concept_evidence_repo ON public.concept_evidence USING btree (user_id, repo_full_name);


--
-- Name: idx_corrections_entry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_corrections_entry ON public.resume_import_corrections USING btree (career_entry_id);


--
-- Name: idx_corrections_entry_field; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_corrections_entry_field ON public.resume_import_corrections USING btree (entry_type, field_path);


--
-- Name: idx_corrections_user_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_corrections_user_created ON public.resume_import_corrections USING btree (user_id, created_at DESC);


--
-- Name: idx_document_embeddings_metadata_gin; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_document_embeddings_metadata_gin ON public.document_embeddings USING gin (metadata jsonb_path_ops);


--
-- Name: idx_document_embeddings_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_document_embeddings_user_ghid ON public.document_embeddings USING btree (user_id, github_repo_id);


--
-- Name: idx_dsa_evidence_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dsa_evidence_user_ghid ON public.dsa_evidence USING btree (user_id, github_repo_id);


--
-- Name: idx_dsa_evidence_user_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dsa_evidence_user_repo ON public.dsa_evidence USING btree (user_id, repo_full_name);


--
-- Name: idx_dsa_scanned_commits_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_dsa_scanned_commits_user_ghid ON public.dsa_scanned_commits USING btree (user_id, github_repo_id);


--
-- Name: idx_embeddings_content_tsv; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_embeddings_content_tsv ON public.document_embeddings USING gin (content_tsv);


--
-- Name: idx_embeddings_hnsw; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_embeddings_hnsw ON public.document_embeddings USING hnsw (embedding public.vector_cosine_ops) WITH (m='16', ef_construction='64');


--
-- Name: idx_embeddings_metadata; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_embeddings_metadata ON public.document_embeddings USING gin (metadata jsonb_path_ops);


--
-- Name: idx_embeddings_natural_key; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_embeddings_natural_key ON public.document_embeddings USING btree (user_id, repo_full_name, file_path, chunk_index);


--
-- Name: idx_embeddings_skills; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_embeddings_skills ON public.document_embeddings USING gin (skills);


--
-- Name: idx_embeddings_technologies; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_embeddings_technologies ON public.document_embeddings USING gin (technologies);


--
-- Name: idx_evidence_provenance_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evidence_provenance_repo ON public.evidence_provenance USING btree (repo_full_name);


--
-- Name: idx_evidence_provenance_run; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evidence_provenance_run ON public.evidence_provenance USING btree (pipeline_run_id);


--
-- Name: idx_evidence_provenance_usage; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evidence_provenance_usage ON public.evidence_provenance USING btree (usage_status);


--
-- Name: idx_evidence_provenance_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evidence_provenance_user_ghid ON public.evidence_provenance USING btree (user_id, github_repo_id);


--
-- Name: idx_evidence_provenance_user_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_evidence_provenance_user_time ON public.evidence_provenance USING btree (user_id, created_at DESC);


--
-- Name: idx_experience_embeddings_career_entry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_experience_embeddings_career_entry ON public.experience_embeddings USING btree (career_entry_id);


--
-- Name: idx_experience_embeddings_hnsw; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_experience_embeddings_hnsw ON public.experience_embeddings USING hnsw (embedding public.vector_cosine_ops) WITH (m='16', ef_construction='64');


--
-- Name: idx_experience_embeddings_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_experience_embeddings_user ON public.experience_embeddings USING btree (user_id);


--
-- Name: idx_ingestion_audit_log_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ingestion_audit_log_user_ghid ON public.ingestion_audit_log USING btree (user_id, github_repo_id);


--
-- Name: idx_job_apps_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_apps_user ON public.job_applications USING btree (user_id, kanban_status);


--
-- Name: idx_job_apps_user_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_job_apps_user_created ON public.job_applications USING btree (user_id, created_at DESC);


--
-- Name: idx_ontology_gap_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ontology_gap_created ON public.ontology_resolution_gap USING btree (created_at);


--
-- Name: idx_ontology_gap_kind_phrase; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ontology_gap_kind_phrase ON public.ontology_resolution_gap USING btree (kind, raw_phrase);


--
-- Name: idx_ontology_import_runs_source; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ontology_import_runs_source ON public.ontology_import_runs USING btree (source, started_at DESC);


--
-- Name: idx_ontology_import_sources_misses; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ontology_import_sources_misses ON public.ontology_import_sources USING btree (consecutive_misses) WHERE (consecutive_misses > 0);


--
-- Name: idx_ontology_import_sources_source_seen; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ontology_import_sources_source_seen ON public.ontology_import_sources USING btree (source, last_seen_at);


--
-- Name: idx_ontology_review_queue_open; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ontology_review_queue_open ON public.ontology_review_queue USING btree (resolved_at) WHERE (resolved_at IS NULL);


--
-- Name: idx_pipeline_runs; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pipeline_runs ON public.pipeline_runs USING btree (user_id, pipeline_type, status);


--
-- Name: idx_pipeline_runs_reference; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pipeline_runs_reference ON public.pipeline_runs USING btree (reference_id, pipeline_type, status, created_at DESC);


--
-- Name: idx_plan_events_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_plan_events_user_id ON public.plan_events USING btree (user_id, created_at DESC);


--
-- Name: idx_project_architecture_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_architecture_user_id ON public.project_architecture USING btree (user_id);


--
-- Name: idx_project_challenges_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_challenges_project_id ON public.project_challenges USING btree (project_id, order_index);


--
-- Name: idx_project_challenges_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_challenges_user_id ON public.project_challenges USING btree (user_id);


--
-- Name: idx_project_components_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_components_project_id ON public.project_components USING btree (project_id, order_index);


--
-- Name: idx_project_components_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_components_user_id ON public.project_components USING btree (user_id);


--
-- Name: idx_project_decisions_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_decisions_project_id ON public.project_decisions USING btree (project_id, order_index);


--
-- Name: idx_project_decisions_unconfirmed; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_decisions_unconfirmed ON public.project_decisions USING btree (user_id, project_id) WHERE (is_user_confirmed = false);


--
-- Name: idx_project_decisions_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_decisions_user_id ON public.project_decisions USING btree (user_id);


--
-- Name: idx_project_depth_markers_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_depth_markers_user_id ON public.project_depth_markers USING btree (user_id);


--
-- Name: idx_project_highlights_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_highlights_project_id ON public.project_highlights USING btree (project_id, order_index);


--
-- Name: idx_project_highlights_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_highlights_user_id ON public.project_highlights USING btree (user_id);


--
-- Name: idx_project_repositories_component; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_repositories_component ON public.project_repositories USING btree (project_component_id);


--
-- Name: idx_project_repositories_repository; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_repositories_repository ON public.project_repositories USING btree (repository_id);


--
-- Name: idx_project_repositories_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_repositories_user_id ON public.project_repositories USING btree (user_id);


--
-- Name: idx_project_resume_bullets_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_resume_bullets_user_id ON public.project_resume_bullets USING btree (user_id);


--
-- Name: idx_project_stack_items_category; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_stack_items_category ON public.project_stack_items USING btree (project_id, category);


--
-- Name: idx_project_stack_items_project_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_stack_items_project_id ON public.project_stack_items USING btree (project_id, order_index);


--
-- Name: idx_project_stack_items_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_stack_items_user_id ON public.project_stack_items USING btree (user_id);


--
-- Name: idx_project_system_tours_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_system_tours_user_id ON public.project_system_tours USING btree (user_id);


--
-- Name: idx_project_tags_tag; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_project_tags_tag ON public.project_tags USING btree (user_id, tag);


--
-- Name: idx_projects_case_study_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_case_study_status ON public.projects USING btree (case_study_status) WHERE ((case_study_status IS NOT NULL) AND (case_study_status <> 'complete'::text));


--
-- Name: idx_projects_proposal_run; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_proposal_run ON public.projects USING btree (proposal_pipeline_run_id) WHERE ((is_ai_suggested = true) AND (is_user_confirmed = false));


--
-- Name: idx_projects_public_slug; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_public_slug ON public.projects USING btree (slug) WHERE (visibility = 'public'::text);


--
-- Name: idx_projects_summary_embedding_hnsw; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_summary_embedding_hnsw ON public.projects USING hnsw (summary_embedding public.vector_cosine_ops) WITH (m='16', ef_construction='64');


--
-- Name: idx_projects_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_user_id ON public.projects USING btree (user_id);


--
-- Name: idx_projects_user_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_user_status ON public.projects USING btree (user_id, status);


--
-- Name: idx_projects_user_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projects_user_type ON public.projects USING btree (user_id, type);


--
-- Name: idx_prompt_feedback_invocation; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_feedback_invocation ON public.prompt_feedback USING btree (invocation_id);


--
-- Name: idx_prompt_feedback_unreviewed; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_feedback_unreviewed ON public.prompt_feedback USING btree (created_at DESC) WHERE ((admin_reviewed = false) AND (rating = '-1'::integer));


--
-- Name: idx_prompt_feedback_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_feedback_user ON public.prompt_feedback USING btree (user_id, created_at DESC);


--
-- Name: idx_prompt_invocations_application; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_application ON public.prompt_invocations USING btree (application_id, invoked_at) INCLUDE (total_cost_cents) WHERE (application_id IS NOT NULL);


--
-- Name: idx_prompt_invocations_cache_miss; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_cache_miss ON public.prompt_invocations USING btree (pipeline, agent, invoked_at DESC) WHERE (cache_hit = false);


--
-- Name: idx_prompt_invocations_import_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_import_id ON public.prompt_invocations USING btree (import_id) WHERE (import_id IS NOT NULL);


--
-- Name: idx_prompt_invocations_pipeline_agent; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_pipeline_agent ON public.prompt_invocations USING btree (pipeline, agent, invoked_at DESC);


--
-- Name: idx_prompt_invocations_project; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_project ON public.prompt_invocations USING btree (project_id, invoked_at) INCLUDE (total_cost_cents) WHERE (project_id IS NOT NULL);


--
-- Name: idx_prompt_invocations_prompt_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_prompt_id ON public.prompt_invocations USING btree (prompt_id, invoked_at DESC) WHERE (prompt_id IS NOT NULL);


--
-- Name: idx_prompt_invocations_repo_name; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_repo_name ON public.prompt_invocations USING btree (repo_name) WHERE (repo_name IS NOT NULL);


--
-- Name: idx_prompt_invocations_sync_kind; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_sync_kind ON public.prompt_invocations USING btree (repo_name, sync_kind, invoked_at) WHERE (sync_kind IS NOT NULL);


--
-- Name: idx_prompt_invocations_trace_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_trace_id ON public.prompt_invocations USING btree (trace_id, invoked_at DESC) INCLUDE (pipeline, agent, model_id, project_id, total_cost_cents, latency_ms) WHERE (trace_id IS NOT NULL);


--
-- Name: idx_prompt_invocations_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_user ON public.prompt_invocations USING btree (user_id, invoked_at DESC) WHERE (user_id IS NOT NULL);


--
-- Name: idx_prompt_invocations_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_user_ghid ON public.prompt_invocations USING btree (user_id, github_repo_id);


--
-- Name: idx_prompt_invocations_user_month; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_prompt_invocations_user_month ON public.prompt_invocations USING btree (user_id, invoked_at) INCLUDE (total_cost_cents);


--
-- Name: idx_rag_eval_results_run; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rag_eval_results_run ON public.rag_eval_results USING btree (run_id);


--
-- Name: idx_rag_eval_runs_run_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rag_eval_runs_run_at ON public.rag_eval_runs USING btree (run_at DESC);


--
-- Name: idx_rag_eval_runs_tool; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rag_eval_runs_tool ON public.rag_eval_runs USING btree (tool, run_at DESC);


--
-- Name: idx_repo_commit_files_path; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_commit_files_path ON public.repo_commit_files USING btree (user_id, repo_full_name, file_path);


--
-- Name: idx_repo_commit_files_sha; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_commit_files_sha ON public.repo_commit_files USING btree (repository_id, commit_sha);


--
-- Name: idx_repo_commit_perf_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_commit_perf_lookup ON public.repo_commit_perf USING btree (user_id, repo_full_name, commit_sha);


--
-- Name: idx_repo_commits_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_commits_lookup ON public.repo_commits USING btree (user_id, repo_full_name, authored_at DESC);


--
-- Name: idx_repo_commits_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_commits_user_ghid ON public.repo_commits USING btree (user_id, github_repo_id);


--
-- Name: idx_repo_contributors_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_contributors_lookup ON public.repo_contributors USING btree (user_id, repo_full_name, contributions DESC);


--
-- Name: idx_repo_evidence_quality_repo_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_evidence_quality_repo_time ON public.repo_evidence_quality USING btree (repo_full_name, created_at DESC);


--
-- Name: idx_repo_evidence_quality_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_evidence_quality_user_ghid ON public.repo_evidence_quality USING btree (user_id, github_repo_id);


--
-- Name: idx_repo_evidence_quality_user_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_evidence_quality_user_time ON public.repo_evidence_quality USING btree (user_id, created_at DESC);


--
-- Name: idx_repo_facts_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_facts_role ON public.repo_facts USING btree (user_id, role);


--
-- Name: idx_repo_file_state_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_file_state_repo ON public.repo_file_state USING btree (user_id, repo_full_name);


--
-- Name: idx_repo_file_state_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_file_state_user_ghid ON public.repo_file_state USING btree (user_id, github_repo_id);


--
-- Name: idx_repo_profile_repo_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profile_repo_time ON public.repo_profile USING btree (repo_full_name, created_at DESC);


--
-- Name: idx_repo_profile_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profile_type ON public.repo_profile USING btree (repo_type);


--
-- Name: idx_repo_profile_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profile_user_ghid ON public.repo_profile USING btree (user_id, github_repo_id);


--
-- Name: idx_repo_profiles_classification; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profiles_classification ON public.repository_profiles USING btree (user_id, classification);


--
-- Name: idx_repo_profiles_featured; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profiles_featured ON public.repository_profiles USING btree (user_id, feature_rank) WHERE (is_featured = true);


--
-- Name: idx_repo_profiles_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profiles_status ON public.repository_profiles USING btree (extraction_status);


--
-- Name: idx_repo_profiles_tech_stack; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profiles_tech_stack ON public.repository_profiles USING gin (((extracted -> 'tech_stack'::text)));


--
-- Name: idx_repo_profiles_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_profiles_user_id ON public.repository_profiles USING btree (user_id);


--
-- Name: idx_repo_pull_requests_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_pull_requests_user_ghid ON public.repo_pull_requests USING btree (user_id, github_repo_id);


--
-- Name: idx_repo_pulls_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_pulls_lookup ON public.repo_pull_requests USING btree (user_id, repo_full_name, merged_at DESC NULLS LAST);


--
-- Name: idx_repo_sync_state_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repo_sync_state_user_ghid ON public.repo_sync_state USING btree (user_id, github_repo_id);


--
-- Name: idx_repository_profiles_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_repository_profiles_user_ghid ON public.repository_profiles USING btree (user_id, github_repo_id);


--
-- Name: idx_resume_imports_status_active; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_resume_imports_status_active ON public.resume_imports USING btree (status) WHERE (status = ANY (ARRAY['queued'::text, 'parsing'::text, 'extracting_career'::text, 'confirmed'::text, 'enriching'::text]));


--
-- Name: idx_resume_imports_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_resume_imports_user ON public.resume_imports USING btree (user_id, created_at DESC);


--
-- Name: idx_resumes_one_active_per_user; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_resumes_one_active_per_user ON public.resumes USING btree (user_id) WHERE (is_active = true);


--
-- Name: idx_resumes_user_job_app; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_resumes_user_job_app ON public.resumes USING btree (user_id, job_application_id) WHERE (job_application_id IS NOT NULL);


--
-- Name: idx_retrieval_probe_hist_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_retrieval_probe_hist_user_ghid ON public.retrieval_probe_history USING btree (user_id, github_repo_id);


--
-- Name: idx_retrieval_probe_history_repo_time; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_retrieval_probe_history_repo_time ON public.retrieval_probe_history USING btree (user_id, repo_full_name, probed_at DESC);


--
-- Name: idx_role_learning_lookup; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_role_learning_lookup ON public.role_learning_candidates USING btree (family_key, candidate_type, value);


--
-- Name: idx_rpe_chunk_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rpe_chunk_type ON public.repository_profile_embeddings USING btree (chunk_type);


--
-- Name: idx_rpe_hnsw; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rpe_hnsw ON public.repository_profile_embeddings USING hnsw (embedding public.vector_cosine_ops) WITH (m='16', ef_construction='64');


--
-- Name: idx_rpe_profile_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rpe_profile_id ON public.repository_profile_embeddings USING btree (profile_id);


--
-- Name: idx_rpe_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rpe_user_id ON public.repository_profile_embeddings USING btree (user_id);


--
-- Name: idx_semantic_cache_hnsw; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_semantic_cache_hnsw ON public.semantic_cache USING hnsw (query_embedding public.vector_cosine_ops) WITH (m='16', ef_construction='64');


--
-- Name: idx_semantic_cache_scope_tag; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_semantic_cache_scope_tag ON public.semantic_cache USING btree (scope, kb_tag, created_at);


--
-- Name: idx_skill_ontology_embedding; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_skill_ontology_embedding ON public.skill_ontology USING hnsw (embedding public.vector_cosine_ops) WITH (m='16', ef_construction='64');


--
-- Name: idx_story_candidates_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_story_candidates_user_ghid ON public.story_candidates USING btree (user_id, github_repo_id);


--
-- Name: idx_story_candidates_user_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_story_candidates_user_repo ON public.story_candidates USING btree (user_id, repo_full_name);


--
-- Name: idx_sync_state_triggered; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sync_state_triggered ON public.repo_sync_state USING btree (user_id, repo_full_name, last_sync_triggered_at DESC) WHERE (last_sync_triggered_at IS NOT NULL);


--
-- Name: idx_tavily_cache_fetched_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tavily_cache_fetched_at ON public.tavily_cache USING btree (fetched_at);


--
-- Name: idx_tech_skill_map_tech; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tech_skill_map_tech ON public.tech_skill_map USING btree (tech_canonical);


--
-- Name: idx_technology_aliases_prose_safe; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_technology_aliases_prose_safe ON public.technology_aliases USING btree (alias) WHERE (prose_safe = true);


--
-- Name: idx_technology_aliases_tech; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_technology_aliases_tech ON public.technology_aliases USING btree (technology_id);


--
-- Name: idx_technology_candidates_unresolved; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_technology_candidates_unresolved ON public.technology_candidates USING btree (resolution) WHERE (resolved_at IS NULL);


--
-- Name: idx_technology_evidence_repo_commit; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_technology_evidence_repo_commit ON public.technology_evidence USING btree (user_id, repo_full_name, commit_sha);


--
-- Name: idx_technology_evidence_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_technology_evidence_user_ghid ON public.technology_evidence USING btree (user_id, github_repo_id);


--
-- Name: idx_technology_parity_runs_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_technology_parity_runs_repo ON public.technology_parity_runs USING btree (user_id, repo_full_name, ran_at DESC);


--
-- Name: idx_technology_parity_runs_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_technology_parity_runs_user_ghid ON public.technology_parity_runs USING btree (user_id, github_repo_id);


--
-- Name: idx_trial_nudges_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_trial_nudges_user_id ON public.trial_nudges USING btree (user_id);


--
-- Name: idx_unified_parity_runs_repo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_unified_parity_runs_repo ON public.unified_parity_runs USING btree (user_id, repo_full_name, ran_at DESC);


--
-- Name: idx_usage_quotas_user_feature; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_usage_quotas_user_feature ON public.usage_quotas USING btree (user_id, feature, period_month DESC);


--
-- Name: idx_user_identities_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_identities_user_id ON public.user_identities USING btree (user_id);


--
-- Name: idx_users_current_period_end; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_current_period_end ON public.users USING btree (current_period_end) WHERE (current_period_end IS NOT NULL);


--
-- Name: idx_users_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_deleted_at ON public.users USING btree (deleted_at) WHERE (deleted_at IS NOT NULL);


--
-- Name: idx_users_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_role ON public.users USING btree (role) WHERE (role <> 'user'::text);


--
-- Name: idx_users_stripe_customer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_stripe_customer ON public.users USING btree (stripe_customer_id) WHERE (stripe_customer_id IS NOT NULL);


--
-- Name: idx_users_stripe_subscription; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_stripe_subscription ON public.users USING btree (stripe_subscription_id) WHERE (stripe_subscription_id IS NOT NULL);


--
-- Name: idx_users_trial_ends_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_trial_ends_at ON public.users USING btree (trial_ends_at) WHERE ((trial_ends_at IS NOT NULL) AND (plan = 'free'::text));


--
-- Name: interview_stages_app_stage_uniq; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX interview_stages_app_stage_uniq ON public.interview_stages USING btree (job_application_id, stage_type);


--
-- Name: ix_technology_evidence_purl; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_technology_evidence_purl ON public.technology_evidence USING btree (user_id, repo_full_name, purl);


--
-- Name: uniq_project_challenges_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_project_challenges_hash ON public.project_challenges USING btree (project_id, content_hash) WHERE (content_hash IS NOT NULL);


--
-- Name: uniq_project_decisions_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_project_decisions_hash ON public.project_decisions USING btree (project_id, content_hash) WHERE (content_hash IS NOT NULL);


--
-- Name: uniq_project_highlights_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_project_highlights_hash ON public.project_highlights USING btree (project_id, content_hash) WHERE (content_hash IS NOT NULL);


--
-- Name: uniq_project_stack_items_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uniq_project_stack_items_hash ON public.project_stack_items USING btree (project_id, content_hash) WHERE (content_hash IS NOT NULL);


--
-- Name: uq_ai_evidence; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_ai_evidence ON public.ai_evidence USING btree (user_id, repo_full_name, commit_sha, ai_topic, file_path, line_start);


--
-- Name: uq_dsa_evidence; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_dsa_evidence ON public.dsa_evidence USING btree (user_id, repo_full_name, commit_sha, dsa_topic, file_path, line_start);


--
-- Name: uq_repositories_user_ghid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_repositories_user_ghid ON public.repositories USING btree (user_id, github_repo_id);


--
-- Name: uq_technology_evidence; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uq_technology_evidence ON public.technology_evidence USING btree (user_id, repo_full_name, COALESCE((technology_id)::text, raw_name), file_path, COALESCE(line_start, '-1'::integer));


--
-- Name: ux_users_single_portfolio_owner; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ux_users_single_portfolio_owner ON public.users USING btree (is_portfolio_owner) WHERE is_portfolio_owner;


--
-- Name: technology_aliases bump_version_on_aliases; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER bump_version_on_aliases AFTER INSERT OR DELETE OR UPDATE ON public.technology_aliases FOR EACH STATEMENT EXECUTE FUNCTION public.bump_ontology_version();


--
-- Name: technology_ontology bump_version_on_ontology; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER bump_version_on_ontology AFTER INSERT OR DELETE OR UPDATE ON public.technology_ontology FOR EACH STATEMENT EXECUTE FUNCTION public.bump_ontology_version();


--
-- Name: chat_sessions set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.chat_sessions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: project_decisions set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.project_decisions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: projects set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.projects FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: repository_profiles set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.repository_profiles FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: technology_ontology set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER set_updated_at BEFORE UPDATE ON public.technology_ontology FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: ai_evidence ai_evidence_ai_topic_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_evidence
    ADD CONSTRAINT ai_evidence_ai_topic_fkey FOREIGN KEY (ai_topic) REFERENCES public.ai_topics(canonical_name);


--
-- Name: ai_evidence ai_evidence_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_evidence
    ADD CONSTRAINT ai_evidence_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: ai_scanned_commits ai_scanned_commits_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_scanned_commits
    ADD CONSTRAINT ai_scanned_commits_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: api_keys api_keys_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.api_keys
    ADD CONSTRAINT api_keys_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: application_stage_feedback application_stage_feedback_job_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_stage_feedback
    ADD CONSTRAINT application_stage_feedback_job_application_id_fkey FOREIGN KEY (job_application_id) REFERENCES public.job_applications(id) ON DELETE CASCADE;


--
-- Name: application_stage_feedback application_stage_feedback_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.application_stage_feedback
    ADD CONSTRAINT application_stage_feedback_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: article_topic_candidates article_topic_candidates_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.article_topic_candidates
    ADD CONSTRAINT article_topic_candidates_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: articles articles_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.articles
    ADD CONSTRAINT articles_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(id);


--
-- Name: chat_messages chat_messages_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.chat_sessions(id) ON DELETE CASCADE;


--
-- Name: chat_messages chat_messages_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_messages
    ADD CONSTRAINT chat_messages_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: chat_sessions chat_sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chat_sessions
    ADD CONSTRAINT chat_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: chunk_enrichment_cache chunk_enrichment_cache_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.chunk_enrichment_cache
    ADD CONSTRAINT chunk_enrichment_cache_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: coaching_content coaching_content_job_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coaching_content
    ADD CONSTRAINT coaching_content_job_application_id_fkey FOREIGN KEY (job_application_id) REFERENCES public.job_applications(id) ON DELETE CASCADE;


--
-- Name: concept_evidence concept_evidence_skill_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.concept_evidence
    ADD CONSTRAINT concept_evidence_skill_id_fkey FOREIGN KEY (skill_id) REFERENCES public.skill_ontology(id) ON DELETE CASCADE;


--
-- Name: dsa_evidence dsa_evidence_dsa_topic_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dsa_evidence
    ADD CONSTRAINT dsa_evidence_dsa_topic_fkey FOREIGN KEY (dsa_topic) REFERENCES public.dsa_topics(canonical_name);


--
-- Name: dsa_evidence dsa_evidence_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dsa_evidence
    ADD CONSTRAINT dsa_evidence_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: dsa_scanned_commits dsa_scanned_commits_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dsa_scanned_commits
    ADD CONSTRAINT dsa_scanned_commits_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: experience_embeddings experience_embeddings_career_entry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_embeddings
    ADD CONSTRAINT experience_embeddings_career_entry_id_fkey FOREIGN KEY (career_entry_id) REFERENCES public.user_career_history(id) ON DELETE CASCADE;


--
-- Name: experience_embeddings experience_embeddings_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.experience_embeddings
    ADD CONSTRAINT experience_embeddings_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: document_embeddings fk_embeddings_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.document_embeddings
    ADD CONSTRAINT fk_embeddings_user FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repo_sync_state fk_sync_state_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_sync_state
    ADD CONSTRAINT fk_sync_state_user FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: ingestion_audit_log ingestion_audit_log_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ingestion_audit_log
    ADD CONSTRAINT ingestion_audit_log_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: interview_stages interview_stages_job_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.interview_stages
    ADD CONSTRAINT interview_stages_job_application_id_fkey FOREIGN KEY (job_application_id) REFERENCES public.job_applications(id) ON DELETE CASCADE;


--
-- Name: job_applications job_applications_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.job_applications
    ADD CONSTRAINT job_applications_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: oauth_connections oauth_connections_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.oauth_connections
    ADD CONSTRAINT oauth_connections_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: ontology_import_sources ontology_import_sources_technology_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_import_sources
    ADD CONSTRAINT ontology_import_sources_technology_id_fkey FOREIGN KEY (technology_id) REFERENCES public.technology_ontology(id) ON DELETE CASCADE;


--
-- Name: ontology_review_queue ontology_review_queue_suggested_canonical_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ontology_review_queue
    ADD CONSTRAINT ontology_review_queue_suggested_canonical_fkey FOREIGN KEY (suggested_canonical) REFERENCES public.technology_ontology(id);


--
-- Name: pipeline_runs pipeline_runs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pipeline_runs
    ADD CONSTRAINT pipeline_runs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: plan_events plan_events_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.plan_events
    ADD CONSTRAINT plan_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_architecture project_architecture_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_architecture
    ADD CONSTRAINT project_architecture_pipeline_run_id_fkey FOREIGN KEY (pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: project_architecture project_architecture_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_architecture
    ADD CONSTRAINT project_architecture_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_architecture project_architecture_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_architecture
    ADD CONSTRAINT project_architecture_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_challenges project_challenges_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_challenges
    ADD CONSTRAINT project_challenges_pipeline_run_id_fkey FOREIGN KEY (pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: project_challenges project_challenges_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_challenges
    ADD CONSTRAINT project_challenges_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_challenges project_challenges_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_challenges
    ADD CONSTRAINT project_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_components project_components_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_components
    ADD CONSTRAINT project_components_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_components project_components_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_components
    ADD CONSTRAINT project_components_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_decisions project_decisions_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_decisions
    ADD CONSTRAINT project_decisions_pipeline_run_id_fkey FOREIGN KEY (pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: project_decisions project_decisions_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_decisions
    ADD CONSTRAINT project_decisions_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_decisions project_decisions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_decisions
    ADD CONSTRAINT project_decisions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_depth_markers project_depth_markers_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_depth_markers
    ADD CONSTRAINT project_depth_markers_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_depth_markers project_depth_markers_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_depth_markers
    ADD CONSTRAINT project_depth_markers_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_highlights project_highlights_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_highlights
    ADD CONSTRAINT project_highlights_pipeline_run_id_fkey FOREIGN KEY (pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: project_highlights project_highlights_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_highlights
    ADD CONSTRAINT project_highlights_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_highlights project_highlights_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_highlights
    ADD CONSTRAINT project_highlights_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_repositories project_repositories_project_component_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_repositories
    ADD CONSTRAINT project_repositories_project_component_id_fkey FOREIGN KEY (project_component_id) REFERENCES public.project_components(id) ON DELETE CASCADE;


--
-- Name: project_repositories project_repositories_repository_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_repositories
    ADD CONSTRAINT project_repositories_repository_id_fkey FOREIGN KEY (repository_id) REFERENCES public.repositories(id) ON DELETE CASCADE;


--
-- Name: project_repositories project_repositories_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_repositories
    ADD CONSTRAINT project_repositories_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_resume_bullets project_resume_bullets_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_resume_bullets
    ADD CONSTRAINT project_resume_bullets_pipeline_run_id_fkey FOREIGN KEY (pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: project_resume_bullets project_resume_bullets_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_resume_bullets
    ADD CONSTRAINT project_resume_bullets_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_resume_bullets project_resume_bullets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_resume_bullets
    ADD CONSTRAINT project_resume_bullets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_stack_items project_stack_items_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_stack_items
    ADD CONSTRAINT project_stack_items_pipeline_run_id_fkey FOREIGN KEY (pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: project_stack_items project_stack_items_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_stack_items
    ADD CONSTRAINT project_stack_items_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_stack_items project_stack_items_used_in_component_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_stack_items
    ADD CONSTRAINT project_stack_items_used_in_component_id_fkey FOREIGN KEY (used_in_component_id) REFERENCES public.project_components(id) ON DELETE SET NULL;


--
-- Name: project_stack_items project_stack_items_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_stack_items
    ADD CONSTRAINT project_stack_items_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_stage_overlays project_stage_overlays_archetype_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_stage_overlays
    ADD CONSTRAINT project_stage_overlays_archetype_id_fkey FOREIGN KEY (archetype_id) REFERENCES public.project_archetypes(id) ON DELETE CASCADE;


--
-- Name: project_system_tours project_system_tours_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_system_tours
    ADD CONSTRAINT project_system_tours_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_system_tours project_system_tours_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_system_tours
    ADD CONSTRAINT project_system_tours_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: project_tags project_tags_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_tags
    ADD CONSTRAINT project_tags_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE CASCADE;


--
-- Name: project_tags project_tags_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.project_tags
    ADD CONSTRAINT project_tags_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: projects projects_case_study_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_case_study_pipeline_run_id_fkey FOREIGN KEY (case_study_pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: projects projects_proposal_pipeline_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_proposal_pipeline_run_id_fkey FOREIGN KEY (proposal_pipeline_run_id) REFERENCES public.pipeline_runs(id) ON DELETE SET NULL;


--
-- Name: projects projects_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projects
    ADD CONSTRAINT projects_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: prompt_feedback prompt_feedback_invocation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_feedback
    ADD CONSTRAINT prompt_feedback_invocation_id_fkey FOREIGN KEY (invocation_id) REFERENCES public.prompt_invocations(id) ON DELETE CASCADE;


--
-- Name: prompt_feedback prompt_feedback_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_feedback
    ADD CONSTRAINT prompt_feedback_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: prompt_invocations prompt_invocations_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_invocations
    ADD CONSTRAINT prompt_invocations_application_id_fkey FOREIGN KEY (application_id) REFERENCES public.job_applications(id) ON DELETE SET NULL;


--
-- Name: prompt_invocations prompt_invocations_import_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_invocations
    ADD CONSTRAINT prompt_invocations_import_id_fkey FOREIGN KEY (import_id) REFERENCES public.resume_imports(id) ON DELETE SET NULL;


--
-- Name: prompt_invocations prompt_invocations_parent_invocation_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_invocations
    ADD CONSTRAINT prompt_invocations_parent_invocation_id_fkey FOREIGN KEY (parent_invocation_id) REFERENCES public.prompt_invocations(id) ON DELETE SET NULL;


--
-- Name: prompt_invocations prompt_invocations_project_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_invocations
    ADD CONSTRAINT prompt_invocations_project_id_fkey FOREIGN KEY (project_id) REFERENCES public.projects(id) ON DELETE SET NULL;


--
-- Name: prompt_invocations prompt_invocations_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.prompt_invocations
    ADD CONSTRAINT prompt_invocations_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: rag_eval_results rag_eval_results_run_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rag_eval_results
    ADD CONSTRAINT rag_eval_results_run_id_fkey FOREIGN KEY (run_id) REFERENCES public.rag_eval_runs(id) ON DELETE CASCADE;


--
-- Name: repo_commit_files repo_commit_files_repository_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_files
    ADD CONSTRAINT repo_commit_files_repository_id_fkey FOREIGN KEY (repository_id) REFERENCES public.repositories(id) ON DELETE CASCADE;


--
-- Name: repo_commit_files repo_commit_files_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_files
    ADD CONSTRAINT repo_commit_files_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repo_commit_perf repo_commit_perf_repository_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_perf
    ADD CONSTRAINT repo_commit_perf_repository_id_fkey FOREIGN KEY (repository_id) REFERENCES public.repositories(id) ON DELETE CASCADE;


--
-- Name: repo_commit_perf repo_commit_perf_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commit_perf
    ADD CONSTRAINT repo_commit_perf_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repo_commits repo_commits_repository_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commits
    ADD CONSTRAINT repo_commits_repository_id_fkey FOREIGN KEY (repository_id) REFERENCES public.repositories(id) ON DELETE CASCADE;


--
-- Name: repo_commits repo_commits_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_commits
    ADD CONSTRAINT repo_commits_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repo_contributors repo_contributors_repository_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_contributors
    ADD CONSTRAINT repo_contributors_repository_id_fkey FOREIGN KEY (repository_id) REFERENCES public.repositories(id) ON DELETE CASCADE;


--
-- Name: repo_contributors repo_contributors_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_contributors
    ADD CONSTRAINT repo_contributors_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repo_file_state repo_file_state_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_file_state
    ADD CONSTRAINT repo_file_state_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repo_pull_requests repo_pull_requests_repository_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_pull_requests
    ADD CONSTRAINT repo_pull_requests_repository_id_fkey FOREIGN KEY (repository_id) REFERENCES public.repositories(id) ON DELETE CASCADE;


--
-- Name: repo_pull_requests repo_pull_requests_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repo_pull_requests
    ADD CONSTRAINT repo_pull_requests_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repositories repositories_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repositories
    ADD CONSTRAINT repositories_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repository_profile_embeddings repository_profile_embeddings_profile_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profile_embeddings
    ADD CONSTRAINT repository_profile_embeddings_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES public.repository_profiles(id) ON DELETE CASCADE;


--
-- Name: repository_profile_embeddings repository_profile_embeddings_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profile_embeddings
    ADD CONSTRAINT repository_profile_embeddings_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: repository_profiles repository_profiles_repository_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profiles
    ADD CONSTRAINT repository_profiles_repository_id_fkey FOREIGN KEY (repository_id) REFERENCES public.repositories(id) ON DELETE CASCADE;


--
-- Name: repository_profiles repository_profiles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.repository_profiles
    ADD CONSTRAINT repository_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: resume_import_corrections resume_import_corrections_career_entry_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resume_import_corrections
    ADD CONSTRAINT resume_import_corrections_career_entry_id_fkey FOREIGN KEY (career_entry_id) REFERENCES public.user_career_history(id) ON DELETE CASCADE;


--
-- Name: resume_import_corrections resume_import_corrections_import_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resume_import_corrections
    ADD CONSTRAINT resume_import_corrections_import_id_fkey FOREIGN KEY (import_id) REFERENCES public.resume_imports(id) ON DELETE CASCADE;


--
-- Name: resume_import_corrections resume_import_corrections_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resume_import_corrections
    ADD CONSTRAINT resume_import_corrections_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: resume_imports resume_imports_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resume_imports
    ADD CONSTRAINT resume_imports_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: resumes resumes_job_application_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resumes
    ADD CONSTRAINT resumes_job_application_id_fkey FOREIGN KEY (job_application_id) REFERENCES public.job_applications(id) ON DELETE SET NULL;


--
-- Name: resumes resumes_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.resumes
    ADD CONSTRAINT resumes_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: retrieval_probe_history retrieval_probe_history_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.retrieval_probe_history
    ADD CONSTRAINT retrieval_probe_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: role_aliases role_aliases_family_key_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_aliases
    ADD CONSTRAINT role_aliases_family_key_fkey FOREIGN KEY (family_key) REFERENCES public.role_ontology(family_key) ON DELETE CASCADE;


--
-- Name: skill_aliases skill_aliases_skill_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.skill_aliases
    ADD CONSTRAINT skill_aliases_skill_id_fkey FOREIGN KEY (skill_id) REFERENCES public.skill_ontology(id) ON DELETE CASCADE;


--
-- Name: story_candidates story_candidates_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.story_candidates
    ADD CONSTRAINT story_candidates_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: tech_skill_map tech_skill_map_skill_canonical_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tech_skill_map
    ADD CONSTRAINT tech_skill_map_skill_canonical_fkey FOREIGN KEY (skill_canonical) REFERENCES public.skill_ontology(canonical_name) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: technology_aliases technology_aliases_technology_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_aliases
    ADD CONSTRAINT technology_aliases_technology_id_fkey FOREIGN KEY (technology_id) REFERENCES public.technology_ontology(id) ON DELETE CASCADE;


--
-- Name: technology_candidates technology_candidates_suggested_canonical_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_candidates
    ADD CONSTRAINT technology_candidates_suggested_canonical_fkey FOREIGN KEY (suggested_canonical) REFERENCES public.technology_ontology(id);


--
-- Name: technology_evidence technology_evidence_technology_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_evidence
    ADD CONSTRAINT technology_evidence_technology_id_fkey FOREIGN KEY (technology_id) REFERENCES public.technology_ontology(id);


--
-- Name: technology_evidence technology_evidence_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_evidence
    ADD CONSTRAINT technology_evidence_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: technology_parity_runs technology_parity_runs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_parity_runs
    ADD CONSTRAINT technology_parity_runs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: technology_relationships technology_relationships_from_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_relationships
    ADD CONSTRAINT technology_relationships_from_id_fkey FOREIGN KEY (from_id) REFERENCES public.technology_ontology(id) ON DELETE CASCADE;


--
-- Name: technology_relationships technology_relationships_to_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.technology_relationships
    ADD CONSTRAINT technology_relationships_to_id_fkey FOREIGN KEY (to_id) REFERENCES public.technology_ontology(id) ON DELETE CASCADE;


--
-- Name: tier_config tier_config_updated_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tier_config
    ADD CONSTRAINT tier_config_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES public.users(id);


--
-- Name: trial_nudges trial_nudges_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trial_nudges
    ADD CONSTRAINT trial_nudges_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: usage_quotas usage_quotas_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usage_quotas
    ADD CONSTRAINT usage_quotas_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_career_history user_career_history_import_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_career_history
    ADD CONSTRAINT user_career_history_import_id_fkey FOREIGN KEY (import_id) REFERENCES public.resume_imports(id) ON DELETE SET NULL;


--
-- Name: user_career_history user_career_history_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_career_history
    ADD CONSTRAINT user_career_history_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_identities user_identities_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_identities
    ADD CONSTRAINT user_identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_profile_rollup user_profile_rollup_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_profile_rollup
    ADD CONSTRAINT user_profile_rollup_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_token_budgets user_token_budgets_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_token_budgets
    ADD CONSTRAINT user_token_budgets_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: ai_evidence; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ai_evidence ENABLE ROW LEVEL SECURITY;

--
-- Name: ai_evidence ai_evidence_user_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ai_evidence_user_isolation ON public.ai_evidence USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: ai_scanned_commits; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ai_scanned_commits ENABLE ROW LEVEL SECURITY;

--
-- Name: ai_scanned_commits ai_scanned_commits_user_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ai_scanned_commits_user_isolation ON public.ai_scanned_commits USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: api_keys; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.api_keys ENABLE ROW LEVEL SECURITY;

--
-- Name: api_keys api_keys_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY api_keys_isolation ON public.api_keys USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: application_stage_feedback; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.application_stage_feedback ENABLE ROW LEVEL SECURITY;

--
-- Name: articles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.articles ENABLE ROW LEVEL SECURITY;

--
-- Name: articles articles_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY articles_isolation ON public.articles USING ((author_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((author_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: application_stage_feedback asf_owner; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY asf_owner ON public.application_stage_feedback USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: chat_messages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;

--
-- Name: chat_sessions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.chat_sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: chunk_enrichment_cache; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.chunk_enrichment_cache ENABLE ROW LEVEL SECURITY;

--
-- Name: coaching_content; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.coaching_content ENABLE ROW LEVEL SECURITY;

--
-- Name: coaching_content coaching_content_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY coaching_content_isolation ON public.coaching_content USING ((job_application_id IN ( SELECT job_applications.id
   FROM public.job_applications
  WHERE (job_applications.user_id = (current_setting('app.current_user_id'::text, true))::uuid)))) WITH CHECK ((job_application_id IN ( SELECT job_applications.id
   FROM public.job_applications
  WHERE (job_applications.user_id = (current_setting('app.current_user_id'::text, true))::uuid))));


--
-- Name: concept_evidence; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.concept_evidence ENABLE ROW LEVEL SECURITY;

--
-- Name: document_embeddings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.document_embeddings ENABLE ROW LEVEL SECURITY;

--
-- Name: document_embeddings document_embeddings_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY document_embeddings_isolation ON public.document_embeddings USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: dsa_evidence; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.dsa_evidence ENABLE ROW LEVEL SECURITY;

--
-- Name: dsa_evidence dsa_evidence_user_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY dsa_evidence_user_isolation ON public.dsa_evidence USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: dsa_scanned_commits; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.dsa_scanned_commits ENABLE ROW LEVEL SECURITY;

--
-- Name: dsa_scanned_commits dsa_scanned_commits_user_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY dsa_scanned_commits_user_isolation ON public.dsa_scanned_commits USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: evidence_provenance; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.evidence_provenance ENABLE ROW LEVEL SECURITY;

--
-- Name: evidence_provenance evidence_provenance_user_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY evidence_provenance_user_isolation ON public.evidence_provenance USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: experience_embeddings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.experience_embeddings ENABLE ROW LEVEL SECURITY;

--
-- Name: experience_embeddings experience_embeddings_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY experience_embeddings_isolation ON public.experience_embeddings USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: ingestion_audit_log; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.ingestion_audit_log ENABLE ROW LEVEL SECURITY;

--
-- Name: ingestion_audit_log ingestion_audit_log_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY ingestion_audit_log_isolation ON public.ingestion_audit_log USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: interview_stages; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.interview_stages ENABLE ROW LEVEL SECURITY;

--
-- Name: interview_stages interview_stages_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY interview_stages_isolation ON public.interview_stages USING ((job_application_id IN ( SELECT job_applications.id
   FROM public.job_applications
  WHERE (job_applications.user_id = (current_setting('app.current_user_id'::text, true))::uuid)))) WITH CHECK ((job_application_id IN ( SELECT job_applications.id
   FROM public.job_applications
  WHERE (job_applications.user_id = (current_setting('app.current_user_id'::text, true))::uuid))));


--
-- Name: job_applications; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.job_applications ENABLE ROW LEVEL SECURITY;

--
-- Name: job_applications job_applications_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY job_applications_isolation ON public.job_applications USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: oauth_connections; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.oauth_connections ENABLE ROW LEVEL SECURITY;

--
-- Name: oauth_connections oauth_connections_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY oauth_connections_isolation ON public.oauth_connections USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: pipeline_runs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.pipeline_runs ENABLE ROW LEVEL SECURITY;

--
-- Name: pipeline_runs pipeline_runs_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY pipeline_runs_isolation ON public.pipeline_runs USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: plan_events; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.plan_events ENABLE ROW LEVEL SECURITY;

--
-- Name: plan_events plan_events_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY plan_events_isolation ON public.plan_events USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_architecture; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_architecture ENABLE ROW LEVEL SECURITY;

--
-- Name: project_challenges; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_challenges ENABLE ROW LEVEL SECURITY;

--
-- Name: project_components; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_components ENABLE ROW LEVEL SECURITY;

--
-- Name: project_decisions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_decisions ENABLE ROW LEVEL SECURITY;

--
-- Name: project_depth_markers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_depth_markers ENABLE ROW LEVEL SECURITY;

--
-- Name: project_highlights; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_highlights ENABLE ROW LEVEL SECURITY;

--
-- Name: project_repositories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_repositories ENABLE ROW LEVEL SECURITY;

--
-- Name: project_resume_bullets; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_resume_bullets ENABLE ROW LEVEL SECURITY;

--
-- Name: project_stack_items; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_stack_items ENABLE ROW LEVEL SECURITY;

--
-- Name: project_system_tours; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_system_tours ENABLE ROW LEVEL SECURITY;

--
-- Name: project_tags; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.project_tags ENABLE ROW LEVEL SECURITY;

--
-- Name: projects; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.projects ENABLE ROW LEVEL SECURITY;

--
-- Name: prompt_invocations; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.prompt_invocations ENABLE ROW LEVEL SECURITY;

--
-- Name: prompt_invocations prompt_invocations_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY prompt_invocations_isolation ON public.prompt_invocations USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_commit_files; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_commit_files ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_commit_perf; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_commit_perf ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_commits; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_commits ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_contributors; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_contributors ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_evidence_quality; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_evidence_quality ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_evidence_quality repo_evidence_quality_user_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY repo_evidence_quality_user_isolation ON public.repo_evidence_quality USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_facts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_facts ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_file_state; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_file_state ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_profile; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_profile ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_profile repo_profile_user_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY repo_profile_user_isolation ON public.repo_profile USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_pull_requests; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_pull_requests ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_sync_state; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repo_sync_state ENABLE ROW LEVEL SECURITY;

--
-- Name: repo_sync_state repo_sync_state_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY repo_sync_state_isolation ON public.repo_sync_state USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repositories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repositories ENABLE ROW LEVEL SECURITY;

--
-- Name: repositories repositories_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY repositories_isolation ON public.repositories USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repository_profile_embeddings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repository_profile_embeddings ENABLE ROW LEVEL SECURITY;

--
-- Name: repository_profiles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.repository_profiles ENABLE ROW LEVEL SECURITY;

--
-- Name: resume_import_corrections; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.resume_import_corrections ENABLE ROW LEVEL SECURITY;

--
-- Name: resume_import_corrections resume_import_corrections_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY resume_import_corrections_isolation ON public.resume_import_corrections USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: resume_imports; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.resume_imports ENABLE ROW LEVEL SECURITY;

--
-- Name: resume_imports resume_imports_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY resume_imports_isolation ON public.resume_imports USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: resumes; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.resumes ENABLE ROW LEVEL SECURITY;

--
-- Name: resumes resumes_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY resumes_isolation ON public.resumes USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: chat_messages rls_chat_messages; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_chat_messages ON public.chat_messages USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: chat_sessions rls_chat_sessions; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_chat_sessions ON public.chat_sessions USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: chunk_enrichment_cache rls_chunk_enrichment_cache; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_chunk_enrichment_cache ON public.chunk_enrichment_cache USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: concept_evidence rls_concept_evidence; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_concept_evidence ON public.concept_evidence USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_architecture rls_project_architecture; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_architecture ON public.project_architecture USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_challenges rls_project_challenges; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_challenges ON public.project_challenges USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_components rls_project_components; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_components ON public.project_components USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_decisions rls_project_decisions; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_decisions ON public.project_decisions USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_depth_markers rls_project_depth_markers; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_depth_markers ON public.project_depth_markers USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_highlights rls_project_highlights; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_highlights ON public.project_highlights USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_repositories rls_project_repositories; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_repositories ON public.project_repositories USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_resume_bullets rls_project_resume_bullets; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_resume_bullets ON public.project_resume_bullets USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_stack_items rls_project_stack_items; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_stack_items ON public.project_stack_items USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_system_tours rls_project_system_tours; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_system_tours ON public.project_system_tours USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: project_tags rls_project_tags; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_project_tags ON public.project_tags USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: projects rls_projects; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_projects ON public.projects USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_commit_files rls_repo_commit_files; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repo_commit_files ON public.repo_commit_files USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_commit_perf rls_repo_commit_perf; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repo_commit_perf ON public.repo_commit_perf USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_commits rls_repo_commits; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repo_commits ON public.repo_commits USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_contributors rls_repo_contributors; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repo_contributors ON public.repo_contributors USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_facts rls_repo_facts; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repo_facts ON public.repo_facts USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_file_state rls_repo_file_state; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repo_file_state ON public.repo_file_state USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repo_pull_requests rls_repo_pull_requests; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repo_pull_requests ON public.repo_pull_requests USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repository_profile_embeddings rls_repository_profile_embeddings; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repository_profile_embeddings ON public.repository_profile_embeddings USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: repository_profiles rls_repository_profiles; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_repository_profiles ON public.repository_profiles USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: story_candidates rls_story_candidates; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_story_candidates ON public.story_candidates USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: technology_evidence rls_technology_evidence; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_technology_evidence ON public.technology_evidence USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: technology_parity_runs rls_technology_parity_runs; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_technology_parity_runs ON public.technology_parity_runs USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: unified_parity_runs rls_unified_parity_runs; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_unified_parity_runs ON public.unified_parity_runs USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: user_profile_rollup rls_user_profile_rollup; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY rls_user_profile_rollup ON public.user_profile_rollup USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: story_candidates; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.story_candidates ENABLE ROW LEVEL SECURITY;

--
-- Name: technology_evidence; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.technology_evidence ENABLE ROW LEVEL SECURITY;

--
-- Name: technology_parity_runs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.technology_parity_runs ENABLE ROW LEVEL SECURITY;

--
-- Name: trial_nudges; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.trial_nudges ENABLE ROW LEVEL SECURITY;

--
-- Name: trial_nudges trial_nudges_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY trial_nudges_isolation ON public.trial_nudges USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: unified_parity_runs; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.unified_parity_runs ENABLE ROW LEVEL SECURITY;

--
-- Name: usage_quotas; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.usage_quotas ENABLE ROW LEVEL SECURITY;

--
-- Name: usage_quotas usage_quotas_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY usage_quotas_isolation ON public.usage_quotas USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: user_career_history; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_career_history ENABLE ROW LEVEL SECURITY;

--
-- Name: user_career_history user_career_history_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_career_history_isolation ON public.user_career_history USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: user_identities; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_identities ENABLE ROW LEVEL SECURITY;

--
-- Name: user_identities user_identities_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY user_identities_isolation ON public.user_identities USING ((user_id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((user_id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: user_profile_rollup; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_profile_rollup ENABLE ROW LEVEL SECURITY;

--
-- Name: users; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

--
-- Name: users users_isolation; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY users_isolation ON public.users USING ((id = (current_setting('app.current_user_id'::text, true))::uuid)) WITH CHECK ((id = (current_setting('app.current_user_id'::text, true))::uuid));


--
-- Name: FUNCTION portfolio_owner_id(); Type: ACL; Schema: public; Owner: -
--

GRANT ALL ON FUNCTION public.portfolio_owner_id() TO tucaken_app;


--
-- Name: TABLE ai_evidence; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ai_evidence TO tucaken_app;


--
-- Name: TABLE ai_scanned_commits; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ai_scanned_commits TO tucaken_app;


--
-- Name: TABLE ai_topics; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ai_topics TO tucaken_app;


--
-- Name: TABLE api_keys; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.api_keys TO tucaken_app;


--
-- Name: TABLE app_config; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.app_config TO tucaken_app;


--
-- Name: TABLE application_stage_feedback; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.application_stage_feedback TO tucaken_app;


--
-- Name: TABLE article_comments; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.article_comments TO tucaken_app;


--
-- Name: TABLE article_likes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.article_likes TO tucaken_app;


--
-- Name: TABLE article_topic_candidates; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.article_topic_candidates TO tucaken_app;


--
-- Name: TABLE articles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.articles TO tucaken_app;


--
-- Name: TABLE chat_messages; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.chat_messages TO tucaken_app;


--
-- Name: TABLE chat_sessions; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.chat_sessions TO tucaken_app;


--
-- Name: TABLE chunk_enrichment_cache; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.chunk_enrichment_cache TO tucaken_app;


--
-- Name: TABLE coaching_content; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.coaching_content TO tucaken_app;


--
-- Name: TABLE comp_benchmarks; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.comp_benchmarks TO tucaken_app;


--
-- Name: TABLE company_interview_profiles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.company_interview_profiles TO tucaken_app;


--
-- Name: TABLE company_type_framing; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.company_type_framing TO tucaken_app;


--
-- Name: TABLE concept_evidence; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.concept_evidence TO tucaken_app;


--
-- Name: TABLE devops_topic_mappings; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.devops_topic_mappings TO tucaken_app;


--
-- Name: TABLE document_embeddings; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.document_embeddings TO tucaken_app;


--
-- Name: TABLE dsa_evidence; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.dsa_evidence TO tucaken_app;


--
-- Name: TABLE dsa_scanned_commits; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.dsa_scanned_commits TO tucaken_app;


--
-- Name: TABLE dsa_topics; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.dsa_topics TO tucaken_app;


--
-- Name: TABLE evidence_provenance; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.evidence_provenance TO tucaken_app;


--
-- Name: TABLE experience_embeddings; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.experience_embeddings TO tucaken_app;


--
-- Name: TABLE ingestion_audit_log; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ingestion_audit_log TO tucaken_app;


--
-- Name: TABLE interview_stages; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.interview_stages TO tucaken_app;


--
-- Name: TABLE job_applications; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.job_applications TO tucaken_app;


--
-- Name: TABLE leadership_principles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.leadership_principles TO tucaken_app;


--
-- Name: TABLE oauth_connections; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.oauth_connections TO tucaken_app;


--
-- Name: TABLE ontology_resolution_gap; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ontology_resolution_gap TO tucaken_app;


--
-- Name: TABLE ontology_gap_candidates; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ontology_gap_candidates TO tucaken_app;


--
-- Name: TABLE ontology_import_runs; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ontology_import_runs TO tucaken_app;


--
-- Name: TABLE ontology_import_sources; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ontology_import_sources TO tucaken_app;


--
-- Name: TABLE ontology_review_queue; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ontology_review_queue TO tucaken_app;


--
-- Name: TABLE ontology_skipped_imports; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ontology_skipped_imports TO tucaken_app;


--
-- Name: TABLE ontology_version; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.ontology_version TO tucaken_app;


--
-- Name: TABLE pending_subscriptions; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.pending_subscriptions TO tucaken_app;


--
-- Name: TABLE pipeline_runs; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.pipeline_runs TO tucaken_app;


--
-- Name: TABLE plan_events; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.plan_events TO tucaken_app;


--
-- Name: TABLE prep_scaffolds; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.prep_scaffolds TO tucaken_app;


--
-- Name: TABLE project_archetypes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_archetypes TO tucaken_app;


--
-- Name: TABLE project_architecture; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_architecture TO tucaken_app;


--
-- Name: TABLE project_challenges; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_challenges TO tucaken_app;


--
-- Name: TABLE project_components; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_components TO tucaken_app;


--
-- Name: TABLE project_decisions; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_decisions TO tucaken_app;


--
-- Name: TABLE project_depth_markers; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_depth_markers TO tucaken_app;


--
-- Name: TABLE project_highlights; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_highlights TO tucaken_app;


--
-- Name: TABLE project_repositories; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_repositories TO tucaken_app;


--
-- Name: TABLE project_resume_bullets; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_resume_bullets TO tucaken_app;


--
-- Name: TABLE project_stack_items; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_stack_items TO tucaken_app;


--
-- Name: TABLE project_stage_overlays; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_stage_overlays TO tucaken_app;


--
-- Name: TABLE project_system_tours; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_system_tours TO tucaken_app;


--
-- Name: TABLE project_tags; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.project_tags TO tucaken_app;


--
-- Name: TABLE projects; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.projects TO tucaken_app;


--
-- Name: TABLE prompt_feedback; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.prompt_feedback TO tucaken_app;


--
-- Name: TABLE prompt_invocations; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.prompt_invocations TO tucaken_app;


--
-- Name: TABLE rag_eval_results; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.rag_eval_results TO tucaken_app;


--
-- Name: TABLE rag_eval_runs; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.rag_eval_runs TO tucaken_app;


--
-- Name: TABLE repo_commit_files; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_commit_files TO tucaken_app;


--
-- Name: TABLE repo_commit_perf; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_commit_perf TO tucaken_app;


--
-- Name: TABLE repo_commits; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_commits TO tucaken_app;


--
-- Name: TABLE repo_contributors; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_contributors TO tucaken_app;


--
-- Name: TABLE repo_evidence_quality; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_evidence_quality TO tucaken_app;


--
-- Name: TABLE repo_facts; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_facts TO tucaken_app;


--
-- Name: TABLE repo_file_state; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_file_state TO tucaken_app;


--
-- Name: TABLE repo_profile; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_profile TO tucaken_app;


--
-- Name: TABLE repo_pull_requests; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_pull_requests TO tucaken_app;


--
-- Name: TABLE repo_sync_state; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repo_sync_state TO tucaken_app;


--
-- Name: TABLE repositories; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repositories TO tucaken_app;


--
-- Name: TABLE repository_profile_embeddings; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repository_profile_embeddings TO tucaken_app;


--
-- Name: TABLE repository_profiles; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.repository_profiles TO tucaken_app;


--
-- Name: TABLE resume_import_corrections; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.resume_import_corrections TO tucaken_app;


--
-- Name: TABLE resume_imports; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.resume_imports TO tucaken_app;


--
-- Name: TABLE resumes; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.resumes TO tucaken_app;


--
-- Name: TABLE retrieval_probe_history; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.retrieval_probe_history TO tucaken_app;


--
-- Name: TABLE role_aliases; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.role_aliases TO tucaken_app;


--
-- Name: TABLE role_learning_candidates; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.role_learning_candidates TO tucaken_app;


--
-- Name: TABLE role_ontology; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.role_ontology TO tucaken_app;


--
-- Name: TABLE semantic_cache; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.semantic_cache TO tucaken_app;


--
-- Name: SEQUENCE semantic_cache_id_seq; Type: ACL; Schema: public; Owner: -
--

GRANT USAGE ON SEQUENCE public.semantic_cache_id_seq TO tucaken_app;


--
-- Name: TABLE skill_aliases; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.skill_aliases TO tucaken_app;


--
-- Name: TABLE skill_ontology; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.skill_ontology TO tucaken_app;


--
-- Name: TABLE stage_expectations; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.stage_expectations TO tucaken_app;


--
-- Name: TABLE story_candidates; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.story_candidates TO tucaken_app;


--
-- Name: TABLE system_design_concerns; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.system_design_concerns TO tucaken_app;


--
-- Name: TABLE tavily_cache; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.tavily_cache TO tucaken_app;


--
-- Name: TABLE tech_skill_map; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.tech_skill_map TO tucaken_app;


--
-- Name: TABLE technology_aliases; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.technology_aliases TO tucaken_app;


--
-- Name: TABLE technology_candidates; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.technology_candidates TO tucaken_app;


--
-- Name: TABLE technology_evidence; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.technology_evidence TO tucaken_app;


--
-- Name: TABLE technology_ontology; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.technology_ontology TO tucaken_app;


--
-- Name: TABLE technology_parity_runs; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.technology_parity_runs TO tucaken_app;


--
-- Name: TABLE technology_relationships; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.technology_relationships TO tucaken_app;


--
-- Name: TABLE tier_config; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.tier_config TO tucaken_app;


--
-- Name: TABLE trial_nudges; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.trial_nudges TO tucaken_app;


--
-- Name: TABLE unified_parity_runs; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.unified_parity_runs TO tucaken_app;


--
-- Name: TABLE usage_quotas; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.usage_quotas TO tucaken_app;


--
-- Name: TABLE user_career_history; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.user_career_history TO tucaken_app;


--
-- Name: TABLE user_identities; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.user_identities TO tucaken_app;


--
-- Name: TABLE user_profile_rollup; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.user_profile_rollup TO tucaken_app;


--
-- Name: TABLE user_token_budgets; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.user_token_budgets TO tucaken_app;


--
-- Name: TABLE users; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE ON TABLE public.users TO tucaken_app;


--
-- Name: COLUMN users.full_name; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(full_name) ON TABLE public.users TO tucaken_app;


--
-- Name: COLUMN users.avatar_url; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(avatar_url) ON TABLE public.users TO tucaken_app;


--
-- Name: COLUMN users.updated_at; Type: ACL; Schema: public; Owner: -
--

GRANT UPDATE(updated_at) ON TABLE public.users TO tucaken_app;


--
-- Name: TABLE webhook_events_seen; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT,INSERT,DELETE,UPDATE ON TABLE public.webhook_events_seen TO tucaken_app;


--
-- Name: DEFAULT PRIVILEGES FOR SEQUENCES; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT USAGE ON SEQUENCES TO tucaken_app;


--
-- Name: DEFAULT PRIVILEGES FOR TABLES; Type: DEFAULT ACL; Schema: public; Owner: -
--

ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT,INSERT,DELETE,UPDATE ON TABLES TO tucaken_app;


--
-- PostgreSQL database dump complete
--

-- pg_dump set search_path and other session settings above; the runner
-- applies every migration on one connection, so restore the defaults.
RESET ALL;
