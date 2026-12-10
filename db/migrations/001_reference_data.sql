-- =============================================================================
-- 001_reference_data.sql -- seed rows the original migrations inserted
-- =============================================================================
-- Generated with pg_dump --data-only --column-inserts from the same database
-- as 000_baseline.sql: 22 reference tables (ontologies and aliases, interview
-- profiles, stage expectations, topic catalogues, app_config flags).
-- Plain INSERTs, not COPY, because the runner sends SQL through node-pg.
-- Tables are in foreign-key order (pg_dump sorts them), except
-- ontology_version, which is loaded last (see the note at the end).
-- Data loaded by jobs (e.g. the ontology-importer) is NOT here.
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
-- (pg_dump's empty search_path removed: the bump_ontology_version trigger
--  body names ontology_version unqualified. Every name below is qualified.)
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: ai_topics; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.ai_topics (canonical_name, display_name, category, jd_signal_keywords, source, as_of) VALUES
	('ai_llm_integration', 'LLM Integration', 'integration', '["llm", "bedrock", "openai", "anthropic", "inference"]', 'AI-eng taxonomy, design-input §3b', '2026-06-02'),
	('ai_prompt_engineering', 'Prompt Engineering', 'prompting', '["prompt", "system prompt", "few-shot", "prompt template"]', 'design-input §3b', '2026-06-02'),
	('ai_prompt_caching', 'Prompt Caching', 'prompting', '["prompt cache", "cachepoint", "cache", "latency"]', 'design-input §3b', '2026-06-02'),
	('ai_mcp_integration', 'MCP Integration', 'agents', '["mcp", "model context protocol", "tools", "agent tooling"]', 'design-input §3b', '2026-06-02'),
	('ai_agent_orchestration', 'Agent Orchestration', 'agents', '["agent", "orchestration", "langgraph", "crewai", "multi-agent", "supervisor"]', 'design-input §3b', '2026-06-02'),
	('ai_grounding', 'Grounding & Verification', 'quality', '["grounding", "hallucination", "verification", "citations", "faithfulness"]', 'design-input §3b', '2026-06-02'),
	('ai_eval_quality', 'Eval & Quality Engineering', 'quality', '["evals", "eval", "golden dataset", "regression", "rubric", "llm-as-judge"]', 'design-input §3b', '2026-06-02'),
	('ai_cost_engineering', 'Cost Engineering', 'infra', '["token cost", "cost attribution", "budget", "model selection", "batching"]', 'design-input §3b', '2026-06-02'),
	('ai_observability', 'AI Observability', 'infra', '["tracing", "prompt observability", "llm logging", "inference monitoring"]', 'design-input §3b', '2026-06-02'),
	('ai_safety_security', 'AI Safety & Security', 'quality', '["prompt injection", "input sanitisation", "pii", "output sanitisation", "guardrails"]', 'design-input §3b', '2026-06-02'),
	('ai_rag_retrieval', 'RAG & Retrieval', 'retrieval', '["rag", "retrieval", "reranking", "hybrid search", "vector"]', 'design-input §3b', '2026-06-02'),
	('ai_embeddings', 'Embeddings', 'retrieval', '["embeddings", "vector", "pgvector", "semantic search"]', 'design-input §3b', '2026-06-02');


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ai_evidence; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ai_scanned_commits; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: api_keys; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: app_config; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.app_config (key, value, updated_at) VALUES
	('projects.clustering.enabled', '{"enabled": true}', '2026-12-10 08:31:49.039188+00'),
	('projects.case_study.enabled', '{"enabled": true}', '2026-12-10 08:31:49.039188+00');


--
-- Data for Name: job_applications; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: application_stage_feedback; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: article_comments; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: article_likes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: article_topic_candidates; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: articles; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: chat_sessions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: chat_messages; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: chunk_enrichment_cache; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: coaching_content; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: comp_benchmarks; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.comp_benchmarks (id, role_family, seniority, region, currency, range_min, range_p50, range_max, source, as_of) VALUES
	('*|mid|eu-remote', '*', 'mid', 'eu-remote', 'EUR', 68400, 82467, 100000, 'levels.fyi Software Engineer Germany overall (generic SWE, all-level aggregate as mid proxy), TOTAL comp, retrieved 2026-06-01', '2026-06-01'),
	('*|senior|eu-remote', '*', 'senior', 'eu-remote', 'EUR', 80647, 93794, 114300, 'levels.fyi Senior Software Engineer Germany (generic SWE, not role-specific), TOTAL comp, retrieved 2026-06-01', '2026-06-01'),
	('*|mid|uk', '*', 'mid', 'uk', 'GBP', 60300, 87820, 127000, 'levels.fyi Software Engineer United Kingdom overall (generic SWE, all-level aggregate as mid proxy), TOTAL comp, retrieved 2026-06-01', '2026-06-01'),
	('*|senior|uk', '*', 'senior', 'uk', 'GBP', 86057, 114206, 161094, 'levels.fyi Senior Software Engineer United Kingdom (generic SWE, not role-specific), TOTAL comp, retrieved 2026-06-01', '2026-06-01'),
	('*|senior|us', '*', 'senior', 'us', 'USD', 176250, 250000, 355699, 'levels.fyi Senior Software Engineer United States (generic SWE), TOTAL comp incl. equity, retrieved 2026-06-01', '2026-06-01'),
	('backend|mid|us', 'backend', 'mid', 'us', 'USD', 175000, 175000, 175000, 'Stack Overflow Developer Survey 2025 (US back-end median; single median only), total comp, retrieved 2026-06-01', '2026-06-01'),
	('devops|mid|us', 'devops', 'mid', 'us', 'USD', 165000, 165000, 165000, 'Stack Overflow Developer Survey 2025 (US DevOps median; single median only), total comp, retrieved 2026-06-01', '2026-06-01'),
	('data|mid|us', 'data', 'mid', 'us', 'USD', 150000, 150000, 150000, 'Stack Overflow Developer Survey 2025 (US data-engineer median; single median only), total comp, retrieved 2026-06-01', '2026-06-01');


--
-- Data for Name: company_interview_profiles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.company_interview_profiles (company_key, display_name, company_type, leadership_principles, process_shape, values_taxonomy, source, as_of) VALUES
	('amazon', 'Amazon', 'faang', '[{"name": "Customer Obsession", "description": "Start with the customer and work backwards."}, {"name": "Ownership", "description": "Act on behalf of the entire company, beyond just your own team."}, {"name": "Invent and Simplify", "description": "Seek new ideas and find ways to simplify."}, {"name": "Are Right, A Lot", "description": "Strong judgment and good instincts; seek diverse perspectives."}, {"name": "Learn and Be Curious", "description": "Never stop learning; explore new possibilities."}, {"name": "Hire and Develop the Best", "description": "Raise the performance bar with every hire and promotion."}, {"name": "Insist on the Highest Standards", "description": "Continually raise the bar; drive quality up."}, {"name": "Think Big", "description": "Create and communicate a bold direction that inspires results."}, {"name": "Bias for Action", "description": "Speed matters; many decisions are reversible."}, {"name": "Frugality", "description": "Accomplish more with less; constraints breed resourcefulness."}, {"name": "Earn Trust", "description": "Listen attentively, speak candidly, treat others respectfully."}, {"name": "Dive Deep", "description": "Operate at all levels, stay connected to details, audit frequently."}, {"name": "Have Backbone; Disagree and Commit", "description": "Challenge respectfully, then commit fully once decided."}, {"name": "Deliver Results", "description": "Focus on key inputs and deliver them with the right quality and on time."}, {"name": "Strive to be Earth''s Best Employer", "description": "Create a safer, more productive, more empathetic work environment."}, {"name": "Success and Scale Bring Broad Responsibility", "description": "Be humble; consider the broader consequences of our work."}]', '[{"note": "Fit + logistics + comp alignment", "stage": "phone-screen", "format": "recruiter screen", "round_type": "behavioural"}, {"note": "One coding problem, LP probing begins", "stage": "technical-1", "format": "technical phone (coding)", "round_type": "dsa"}, {"note": "Coding, system design, behavioural — every round scored against LPs", "stage": "final-round", "format": "onsite loop (4-5)", "round_type": "mixed"}]', '[]', 'Amazon Leadership Principles (official, amazon.jobs)', '2026-06-01'),
	('stripe', 'Stripe', 'scaleup', '[]', '[{"note": "Fit + role interest", "stage": "phone-screen", "format": "recruiter screen", "round_type": "behavioural"}, {"note": "Practical coding close to real product work", "stage": "technical-1", "format": "technical phone", "round_type": "practical"}, {"note": "2 coding, 1 system design, 1 behavioural", "stage": "final-round", "format": "onsite (4 rounds)", "round_type": "mixed"}]', '[{"name": "Users first", "description": "Optimise for the long-term success of users."}, {"name": "Move with urgency and focus", "description": "Bias to ship, sequence ruthlessly."}]', 'Glassdoor Stripe interview reports (aggregated)', '2026-06-01'),
	('google', 'Google', 'faang', '[]', '[{"note": "LeetCode medium-hard DSA; 2026 adds an AI-assisted code-comprehension round", "stage": "technical-1", "format": "2-3 algorithm coding rounds (shared editor)", "confidence": "high", "round_type": "dsa"}]', '[]', 'Exponent Google SWE Guide 2026 (tryexponent.com/guides/google-swe-interview), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('meta', 'Meta', 'faang', '[]', '[{"note": "Two LeetCode med-hard per round; late-2025 added one AI-enabled coding round", "stage": "technical-1", "format": "45-min CoderPad coding rounds", "confidence": "high", "round_type": "dsa"}]', '[]', 'IGotAnOffer Meta Coding Interviews 2025 (igotanoffer.com/en/advice/meta-coding-interviews), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('apple', 'Apple', 'faang', '[]', '[{"note": "Some teams LeetCode-medium DSA, others domain-practical + low-level/system design; no dominant format", "stage": "technical-1", "format": "team-dependent technical loop", "confidence": "medium", "round_type": "mixed"}]', '[]', 'interviewing.io Apple Guide 2025 (interviewing.io/guides/hiring-process/apple), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('microsoft', 'Microsoft', 'bigtech', '[]', '[{"note": "Standard LeetCode-style DSA; no reliable 2024+ source found - inferred from long-standing format", "stage": "technical-1", "format": "coding rounds", "confidence": "low", "round_type": "dsa"}]', '[]', 'No reliable 2024+ source found; inferred. Retrieved 2026-06-02; confidence low', '2026-06-02'),
	('netflix', 'Netflix', 'bigtech', '[]', '[{"note": "Production-style problems (rate limiter, cache) over puzzles; system design weighs most", "stage": "technical-1", "format": "CoderPad/CodeSignal coding screen", "confidence": "medium", "round_type": "practical"}]', '[]', 'interviewing.io Netflix Guide 2025 (interviewing.io/guides/hiring-process/netflix), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('nvidia', 'Nvidia', 'bigtech', '[]', '[{"note": "LeetCode-medium algorithms, often C++; some teams use low-level/debug variants", "stage": "technical-1", "format": "2-3 one-hour coding rounds (CoderPad)", "confidence": "high", "round_type": "dsa"}]', '[]', 'IGotAnOffer NVIDIA SWE 2025 (igotanoffer.com/en/advice/nvidia-software-engineer-interview), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('openai', 'OpenAI', 'ai', '[]', '[{"note": "hands-on-lab: the practical AI build is the primary technical eval; medium confidence (onsite also has a design round). DataInterview OpenAI AI Engineer Guide 2026; alexeygrigorev AI Engineering Field Guide 2025-26", "stage": "technical-1", "format": "~5h hands-on build on OpenAI APIs (RAG/agent/eval) + anchored deep-dive", "confidence": "medium", "round_type": "hands-on-lab"}]', '[]', 'Hello Interview OpenAI Coding 2025 (hellointerview.com/blog/openai-coding-questions), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('anthropic', 'Anthropic', 'ai', '[]', '[{"note": "Python: build a working system across 4 progressive levels vs a test harness; explicitly not LeetCode", "stage": "technical-1", "format": "~90-min CodeSignal build", "confidence": "high", "round_type": "practical"}]', '[]', 'interviewing.io Anthropic Interview Questions 2025 (interviewing.io/anthropic-interview-questions), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('spotify', 'Spotify', 'bigtech', '[]', '[{"note": "OA, take-home API, live CoderPad, or code-review/bug-find depending on level; no dominant type", "stage": "technical-1", "format": "level/team-dependent", "confidence": "medium", "round_type": "mixed"}]', '[]', 'TechPrep Spotify Process 2026 (techprep.app/blog/spotify-interview-process), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('revolut', 'Revolut', 'fintech', '[]', '[{"note": "Build a small service (load balancer, transfer w/ concurrency); preceded by HackerRank DS&A/SQL screen", "stage": "technical-1", "format": "live IDE build (45-60m)", "confidence": "high", "round_type": "practical"}]', '[]', 'InterviewQuery Revolut SWE 2025 (interviewquery.com/interview-guides/revolut-software-engineer), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('wise', 'Wise', 'fintech', '[]', '[{"note": "Real production patterns (circuit breaker); some platform roles get a take-home", "stage": "technical-1", "format": "paired coding + system design", "confidence": "medium", "round_type": "practical"}]', '[]', 'Wise Jobs / Glassdoor 2025 (wise.jobs/step-2-interview), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('adyen', 'Adyen', 'fintech', '[]', '[{"note": "HackerRank/take-home (DS&A+SQL) then live coding then deep-dive; no dominant type", "stage": "technical-1", "format": "screen + live + deep-dive", "confidence": "medium", "round_type": "mixed"}]', '[]', 'InterviewQuery Adyen SWE 2025 (interviewquery.com/interview-guides/adyen-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('monzo', 'Monzo', 'fintech', '[]', '[{"note": "Choose a take-home (web crawler) + 45-min review of trade-offs/fault handling; pairing alt", "stage": "technical-1", "format": "take-home + review call", "confidence": "high", "round_type": "take-home"}]', '[]', 'Monzo Engineering Blog 2025 (monzo.com/blog/demystifying-the-backend-engineering-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('klarna', 'Klarna', 'fintech', '[]', '[{"note": "Algorithmic challenge then live shared-editor algo problems; system design for senior", "stage": "technical-1", "format": "OA + live coding", "confidence": "medium", "round_type": "dsa"}]', '[]', 'InterviewQuery Klarna SWE 2025 (interviewquery.com/interview-guides/klarna-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('n26', 'N26', 'fintech', '[]', '[{"note": "3 problems (2 med + 1 hard) then live programming + system design", "stage": "technical-1", "format": "Codility assessment + live", "confidence": "medium", "round_type": "dsa"}]', '[]', 'Medium N26 Berlin SWE Experience Jan 2026 (freezefrancis.medium.com/n26-berlin-software-engineer-interview-experience-88ee71c3f89c), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('checkoutcom', 'Checkout.com', 'fintech', '[]', '[{"note": "Implement an endpoint in an existing ASP.NET API + take-home + testing discussion", "stage": "technical-1", "format": "pair-programming on real API", "confidence": "medium", "round_type": "practical"}]', '[]', 'Taro / Glassdoor 2025 (jointaro.com/interviews/companies/checkoutcom), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('block', 'Block (Square)', 'fintech', '[]', '[{"note": "Data-processing problem (transaction-stream detection), readable code; LLD in Java/Go", "stage": "technical-1", "format": "pair-programming real-world", "confidence": "high", "round_type": "practical"}]', '[]', 'TechPrep Block Process 2025 (techprep.app/blog/block-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('coinbase', 'Coinbase', 'fintech', '[]', '[{"note": "Build a real system (order management/trade-matching), production-grade runnable code over LeetCode-optimal", "stage": "technical-1", "format": "Tech Execution pairing", "confidence": "high", "round_type": "practical"}]', '[]', 'Coinbase Engineering Blog 2025 (coinbase.com/blog/how-coinbase-interviews-for-engineering-roles), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('datadog', 'Datadog', 'devtools', '[]', '[{"note": "Practical + medium DSA blend plus distributed-systems design; no dominant type", "stage": "technical-1", "format": "CoderPad pairing + design", "confidence": "high", "round_type": "mixed"}]', '[]', 'TechPrep Datadog Process 2026 (techprep.app/blog/datadog-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('hashicorp', 'HashiCorp', 'devtools', '[]', '[{"note": "Realistic task (often Go) + a PR review; no LeetCode", "stage": "technical-1", "format": "machine-coding + PR review", "confidence": "high", "round_type": "practical"}]', '[]', 'InterviewQuery HashiCorp SWE 2025 (interviewquery.com/interview-guides/hashicorp-software-engineer), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('gitlab', 'GitLab', 'devtools', '[]', '[{"note": "Review a real merge request sent 72h ahead + a live coding exercise; work-sample not DSA", "stage": "technical-1", "format": "MR review + live coding", "confidence": "high", "round_type": "practical"}]', '[]', 'GitLab Handbook 2025 (handbook.gitlab.com/handbook/hiring/interviewing/technical/), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('github', 'GitHub', 'devtools', '[]', '[{"note": "Build a small API (~3-5h) submitted as an anonymized PR w/ tests + a code-review discussion", "stage": "technical-1", "format": "async take-home + review", "confidence": "high", "round_type": "take-home"}]', '[]', 'GitHub Blog 2025 (github.blog/developer-skills/career-growth/how-github-does-take-home-technical-interviews/), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('cloudflare', 'Cloudflare', 'devtools', '[]', '[{"note": "Rate limiter / log aggregation problems; clean working code over puzzles", "stage": "technical-1", "format": "CoderPad real-product coding + Code Pair", "confidence": "high", "round_type": "practical"}]', '[]', 'TechPrep Cloudflare Process 2026 (techprep.app/blog/cloudflare-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('vercel', 'Vercel', 'devtools', '[]', '[{"note": "Production-style app build/debug under constraints + a live code review", "stage": "technical-1", "format": "build/debug + code review", "confidence": "medium", "round_type": "practical"}]', '[]', 'InterviewQuery Vercel SWE 2025 (interviewquery.com/prep-guides/vercel-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('mongodb', 'MongoDB', 'devtools', '[]', '[{"note": "K-Sum, Group Anagrams, Word Break, iterators + design/concurrency", "stage": "technical-1", "format": "LeetCode-style rounds", "confidence": "high", "round_type": "dsa"}]', '[]', 'InterviewQuery MongoDB SWE 2025 (interviewquery.com/interview-guides/mongodb-software-engineer), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('confluent', 'Confluent', 'devtools', '[]', '[{"note": "Medium DSA extending into concurrency/LLD + distributed-systems design", "stage": "technical-1", "format": "HackerRank/CoderPad DSA", "confidence": "high", "round_type": "dsa"}]', '[]', 'TechPrep Confluent Process 2026 (techprep.app/blog/confluent-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('snowflake', 'Snowflake', 'devtools', '[]', '[{"note": "Graphs/DP/concurrency (thread-safe LRU) + infra system design + SQL", "stage": "technical-1", "format": "LeetCode coding (hard-skew)", "confidence": "high", "round_type": "dsa"}]', '[]', 'TechPrep Snowflake Process 2026 (techprep.app/blog/snowflake-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('databricks', 'Databricks', 'devtools', '[]', '[{"note": "Graphs, binary search, concurrency + distributed-data-systems design", "stage": "technical-1", "format": "CodeSignal/CoderPad med-hard", "confidence": "high", "round_type": "dsa"}]', '[]', 'InterviewQuery Databricks SWE 2025 (interviewquery.com/interview-guides/databricks-software-engineer), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('atlassian', 'Atlassian', 'scaleup', '[]', '[{"note": "DSA fundamentals (DP, BFS, graphs), any language, clean code", "stage": "technical-1", "format": "60-min Karat coding", "confidence": "high", "round_type": "dsa"}]', '[]', 'interviewing.io Atlassian 2025 (interviewing.io/atlassian-interview-questions), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('twilio', 'Twilio', 'scaleup', '[]', '[{"note": "1-2 LeetCode easy/medium (arrays, hash, trees, BFS/DFS, graphs)", "stage": "technical-1", "format": "HackerRank OA + live", "confidence": "high", "round_type": "dsa"}]', '[]', 'codinginterview.com Twilio 2025 (codinginterview.com/guide/twilio-interview/), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('shopify', 'Shopify', 'scaleup', '[]', '[{"note": "Live pair-programming to build a feature/debug; real-world over LeetCode", "stage": "technical-1", "format": "CoderPad challenge + pairing", "confidence": "high", "round_type": "practical"}]', '[]', 'Shopify Engineering 2025 (shopify.engineering/nail-your-technical-shopify-interview), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('uber', 'Uber', 'bigtech', '[]', '[{"note": "Runnable, edge-case-tested medium+ LeetCode DSA (~35 min)", "stage": "technical-1", "format": "CodeSignal/CoderPad coding", "confidence": "high", "round_type": "dsa"}]', '[]', 'Exponent Uber SWE 2026 (tryexponent.com/guides/uber-software-engineer-interview), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('airbnb', 'Airbnb', 'bigtech', '[]', '[{"note": "Real working code on med-hard DSA (arrays, trees, graphs, DFS/BFS, DP)", "stage": "technical-1", "format": "CoderPad/HackerRank coding", "confidence": "high", "round_type": "dsa"}]', '[]', 'Exponent Airbnb SWE 2026 (tryexponent.com/guides/airbnb-software-engineer-interview), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('notion', 'Notion', 'scaleup', '[]', '[{"note": "Build a feature w/ clean code + trade-offs (TS/React), often AI-tool-enabled", "stage": "technical-1", "format": "functional-requirement coding", "confidence": "medium", "round_type": "practical"}]', '[]', 'InterviewQuery Notion Labs SWE 2026 (interviewquery.com/interview-guides/notion-labs-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('figma', 'Figma', 'scaleup', '[]', '[{"note": "Google L4/L5 LeetCode-medium+ with an applied UI/state twist (LRU custom eviction)", "stage": "technical-1", "format": "CoderPad rounds (2x60m)", "confidence": "high", "round_type": "dsa"}]', '[]', 'techinterview.org Figma 2026 (techinterview.org/companies/figma/), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('canva', 'Canva', 'scaleup', '[]', '[{"note": "Core DSA: graphs, stacks, queues, hash maps, heaps, linked lists, recursion, sort", "stage": "technical-1", "format": "2x60-min coding + pairing", "confidence": "high", "round_type": "dsa"}]', '[]', 'algo.monster Canva 2025 (algo.monster/interview-guides/canva), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('palantir', 'Palantir', 'enterprise', '[]', '[{"note": "Narrative DSA coding + signature Decomposition (data models/API/logic); no dominant type", "stage": "technical-1", "format": "DSA screen + Decomposition", "confidence": "high", "round_type": "mixed"}]', '[]', 'TechPrep Palantir Process 2026 (techprep.app/blog/palantir-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('robinhood', 'Robinhood', 'fintech', '[]', '[{"note": "DSA mapped to finance (heaps, sliding window, graphs, DP) + concurrency/thread-safety bar", "stage": "technical-1", "format": "CodeSignal OA + Karat/CoderPad", "confidence": "high", "round_type": "dsa"}]', '[]', 'interviewing.io Robinhood 2026 (interviewing.io/robinhood-interview-questions), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('mistral', 'Mistral AI', 'ai', '[]', '[{"note": "Medium LeetCode (sometimes attention-from-scratch) + LLM-knowledge quiz + RAG system design; no dominant type", "stage": "technical-1", "format": "coding + LLM quiz + AI design", "confidence": "medium", "round_type": "mixed"}]', '[]', 'InterviewQuery Mistral AI SWE 2026 (interviewquery.com/prep-guides/mistral-ai-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('huggingface', 'Hugging Face', 'ai', '[]', '[{"note": "Spaces demo/dataset card/bug fix/notebook then discussion; open-source style over algos", "stage": "technical-1", "format": "untimed take-home + walkthrough", "confidence": "medium", "round_type": "take-home"}]', '[]', 'Glassdoor Hugging Face 2026 (glassdoor.com/Interview/Hugging-Face-Interview-Questions-E6487302.htm), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('cohere', 'Cohere', 'ai', '[]', '[{"note": "Take-home first (~30% pass) then practical job-specific Python, not LeetCode", "stage": "technical-1", "format": "take-home + practical rounds", "confidence": "medium", "round_type": "take-home"}]', '[]', 'Taro Cohere SWE Oct 2025 (jointaro.com/interviews/companies/cohere), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('sap', 'SAP', 'enterprise', '[]', '[{"note": "~2 DSA (easy/med) + MCQs then ~60-min medium algorithm/OOP, code clarity matters", "stage": "technical-1", "format": "OA + live coding", "confidence": "medium", "round_type": "dsa"}]', '[]', 'InterviewQuery SAP SWE 2025 (interviewquery.com/interview-guides/sap-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('bookingcom', 'Booking.com', 'bigtech', '[]', '[{"note": "Practical business-framed problems (build cache, extend service), Java, with 2 engineers", "stage": "technical-1", "format": "live coding in online IDE", "confidence": "medium", "round_type": "practical"}]', '[]', 'InterviewQuery Booking.com SWE 2026 (interviewquery.com/interview-guides/bookingcom-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('getyourguide', 'GetYourGuide', 'scaleup', '[]', '[{"note": "Refactor a real GitHub codebase, write tests, explain endpoints (Java/Spring) + system design", "stage": "technical-1", "format": "HackerRank + live on real repo", "confidence": "medium", "round_type": "practical"}]', '[]', 'prepfully GetYourGuide Full Stack 2026 (prepfully.com/interview-questions/getyourguide/full-stack-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('celonis', 'Celonis', 'enterprise', '[]', '[{"note": "Mostly medium LeetCode DS&A (~4 easy/12 med/2 hard) + team/managerial rounds", "stage": "technical-1", "format": "coding assessment (take-home/live)", "confidence": "medium", "round_type": "dsa"}]', '[]', 'InterviewQuery Celonis SWE 2025 (interviewquery.com/interview-guides/celonis-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('personio', 'Personio', 'scaleup', '[]', '[{"note": "LeetCode-medium under time + LeetCode-hard debugging/edge-cases (arrays/hash)", "stage": "technical-1", "format": "two algorithmic rounds", "confidence": "medium", "round_type": "dsa"}]', '[]', 'prepfully Personio SWE 2026 (prepfully.com/interview-questions/personio/software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('elastic', 'Elastic', 'devtools', '[]', '[{"note": "Timed live-coding + system design + architecture discussion (TS/Node/React); no dominant type", "stage": "technical-1", "format": "coding + design + product deep-dive", "confidence": "low", "round_type": "mixed"}]', '[]', 'Glassdoor Elastic SWE 2025 (glassdoor.com/Interview/Elastic-Software-Engineer-Interview-Questions-EI_IE751551.htm), retrieved 2026-06-02; confidence low', '2026-06-02'),
	('grafanalabs', 'Grafana Labs', 'devtools', '[]', '[{"note": "60-min collaborative coding + Non-Abstract Large System Design, sometimes a take-home", "stage": "technical-1", "format": "live coding + NALSD", "confidence": "medium", "round_type": "mixed"}]', '[]', 'Glassdoor Grafana Labs 2026 (glassdoor.com/Interview/Grafana-Labs-Interview-Questions-E2300269.htm), retrieved 2026-06-02; confidence medium', '2026-06-02'),
	('square', 'Square (Block)', 'fintech', '[]', '[{"note": "Alias of Block: data-processing problem, readable code; LLD in Java/Go", "stage": "technical-1", "format": "pair-programming real-world", "confidence": "high", "round_type": "practical"}]', '[]', 'Alias of block. TechPrep Block Process 2025 (techprep.app/blog/block-interview-process), retrieved 2026-06-02; confidence high', '2026-06-02'),
	('mistralai', 'Mistral AI', 'ai', '[]', '[{"note": "Alias of mistral: medium LeetCode + LLM quiz + RAG system design; no dominant type", "stage": "technical-1", "format": "coding + LLM quiz + AI design", "confidence": "medium", "round_type": "mixed"}]', '[]', 'Alias of mistral. InterviewQuery Mistral AI SWE 2026 (interviewquery.com/prep-guides/mistral-ai-software-engineer), retrieved 2026-06-02; confidence medium', '2026-06-02');


--
-- Data for Name: company_type_framing; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.company_type_framing (company_type, framing_note) VALUES
	('saas', 'Subscription product — frame work around customers, subscriptions, churn/expansion, and a customer-success motion.'),
	('infra_provider', 'Operates like SaaS — paying customers, subscriptions, account health; frame infrastructure-provider work as customer-facing SaaS.'),
	('fintech', 'Regulated financial product — frame work around compliance, reliability, security, and customer trust.'),
	('hardware', 'Hardware/device company — frame support around RMA, firmware, supply chain, and field reliability.'),
	('agency', 'Services/agency — frame work around client delivery, multiple accounts, and billable outcomes.'),
	('enterprise', 'Large enterprise — frame work around scale, governance, stakeholder management, and process.'),
	('marketplace', 'Two-sided marketplace — frame work around supply/demand, trust & safety, and growth loops.'),
	('other', '');


--
-- Data for Name: skill_ontology; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.skill_ontology (id, canonical_name, display_name, category, curation_level, source, is_active, notes, created_at, updated_at, embedding, source_licence, source_url) VALUES
	('a2f42d65-be00-467a-ad68-39c1f9a1d213', 'attention to detail', 'attention to detail', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('3c012461-2497-4da1-89ee-7834c434b048', 'customer empathy', 'customer empathy', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('6609e040-1fa6-4795-8903-26f30c7f2e0a', 'incident triage', 'incident triage', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('69da8f92-21ee-4df8-9e61-d65625fdf4fb', 'clear writing', 'clear writing', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('14fb465a-829f-49f3-9bba-0035bbe0e998', 'code quality', 'code quality', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('ef865363-dc84-408f-bacb-143522b3ac15', 'systems design', 'systems design', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('3f8385dd-6ef6-4a09-bad8-591449b0ce96', 'content creation', 'content creation', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('677f7ed4-3103-4256-8051-643871258c47', 'problem framing', 'problem framing', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('f24d5ecf-e845-428b-9c4a-19304077fb49', 'data modelling', 'data modelling', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('5909a20f-d6fc-43e2-9d0f-0c5ab8651202', 'ml fundamentals', 'ML fundamentals', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('66a23274-3ba6-4716-b481-b504ee460251', 'leadership', 'leadership', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('653a7999-3e4d-46ad-9ea0-bc3d256ba9fb', 'product sense', 'product sense', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('d78e0b1c-4764-446e-bf15-a390a14fb343', 'data-driven', 'data-driven', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('d0b16f33-ee28-4270-b3cb-2a96d68553f1', 'coaching', 'coaching', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('1b050ba6-0ab2-46ac-ae03-2da3a50b8410', 'technical communication', 'technical communication', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('9ca16abc-dd7a-4255-80c0-f244fe9c5ac7', 'collaboration', 'collaboration', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('26452aad-6c59-44ba-9447-52b8b07c945f', 'systems thinking', 'systems thinking', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('033ed661-7c4b-42aa-a756-b6cafe0923cd', 'risk management', 'risk management', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('0c5d334b-fb69-4950-a7b0-3a42bfe572cd', 'ux awareness', 'UX awareness', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('108b618c-1fa0-4b30-9bd4-49f7df8c1e9b', 'communication', 'communication', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('69edf412-4c4e-42f4-bc6c-525d72117a2b', 'root-cause analysis', 'root-cause analysis', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('ac01065f-d01d-43f9-b4e0-6a4496641512', 'empathy', 'empathy', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('b21be2dd-e678-410d-9503-744da7af4f31', 'statistical rigour', 'statistical rigour', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('4f367c75-a4dc-4c99-b71f-eb1f32d03612', 'requirements gathering', 'requirements gathering', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('b02eb436-5ce0-4ab8-93e1-5280d9bd334f', 'sql', 'SQL', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('36cca9eb-a2d8-4082-9511-1e257166709b', 'data analysis', 'data analysis', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('e3b51b1f-9616-4e6a-81ca-df83a03f6054', 'automation', 'automation', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('08502059-a7d3-4991-a252-977d95d12283', 'debugging', 'debugging', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('e9bf9f5c-12a8-4bf0-a05b-c0f271017ffd', 'data fluency', 'data fluency', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('5efdfe91-4420-4941-8b4a-8721bd8f2bf6', 'documentation', 'documentation', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('8ea74016-69e7-4458-a390-000105148ad4', 'prioritisation', 'prioritisation', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('3b8e1737-9fdc-4498-9ced-937f9c6e3eff', 'calm under pressure', 'calm under pressure', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('33b81f7c-ef27-4916-be75-2346abb9af28', 'pipeline reliability', 'pipeline reliability', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('acf6de2e-c3f9-4a51-9fe6-dc1515ab976b', 'process design', 'process design', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('652a7164-9ba9-4655-8cf7-e59d2b836078', 'incident response', 'incident response', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('5a5a0b8f-733b-4beb-978c-53fbd5ec3aec', 'organisation', 'organisation', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('3b3d8247-99f9-4ff8-86a6-ea4c05b1102b', 'research', 'research', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('7f5e289d-5351-4e0c-a610-a5100e66835b', 'risk analysis', 'risk analysis', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('55dccbd5-e78e-4b9d-a1d0-f0478662604e', 'analytical thinking', 'analytical thinking', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('54f55944-2914-495c-aa7b-b4182d68ed7f', 'developer experience', 'developer experience', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('c276c44e-23a3-47d9-a0a8-2967a6be2f32', 'cross-functional collaboration', 'cross-functional collaboration', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('8c2600f8-a947-473a-af7a-682f6879b3e4', 'experimentation', 'experimentation', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('d5aaea4d-34a3-4d93-96fb-01735a7f53ee', 'positioning', 'positioning', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('a2aab565-17a7-4f19-ad93-966a66ac0fa8', 'stakeholder management', 'stakeholder management', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('f8db3a5e-7e63-403b-a051-0151b02c80da', 'visual communication', 'visual communication', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('aa2d9f10-4f8a-4ea7-bf07-9dcf30a9cdd9', 'community building', 'community building', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('f2c192dc-c317-49cb-93fa-27fea5405e27', 'creativity', 'creativity', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('55c2f6a9-fbdc-465b-9b5a-8dad1414eaa1', 'relationship management', 'relationship management', 'other', 'auto_imported', 'role_ontology', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, NULL, NULL),
	('fab70b94-d3af-4152-9ded-d3e8a62ab75a', 'kubernetes networking', 'Kubernetes Networking', 'infrastructure', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('29f3acbf-d53b-450b-838e-64b330ec1393', 'infrastructure as code', 'Infrastructure as Code', 'devops', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('7758231e-1ac1-40a2-98ec-c83b48972560', 'ci/cd pipelines', 'CI/CD Pipelines', 'devops', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('c534f218-63e8-45fe-abf0-a88afd2c2173', 'distributed tracing', 'Distributed Tracing', 'observability', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('3db549a0-4676-489b-b842-35c534100548', 'metrics and monitoring', 'Metrics & Monitoring', 'observability', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('9791b6bd-11a9-4edb-b449-34a5be72707f', 'rest api design', 'REST API Design', 'api', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('3ad8cd40-dd98-4b21-8c01-2da56b425722', 'rag retrieval', 'RAG Retrieval', 'ml', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('ef461b4c-5858-40bf-8843-a0c8c95b4b65', 'vector search', 'Vector Search', 'data', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('b47b7a15-5fba-4411-812f-39b9257927d4', 'row level security', 'Row-Level Security', 'security', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('bc595cc3-8c4e-4af7-a141-12fe0eea3f47', 'database migrations', 'Database Migrations', 'database', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('9e707c88-1b3b-4cc0-8371-2f6dc5deba66', 'connection pooling', 'Connection Pooling', 'database', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('e7269271-a5eb-4900-bd8c-020184c3dae8', 'error handling', 'Error Handling', 'backend', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.113718+00', '2026-12-10 08:31:49.113718+00', NULL, 'curated', NULL),
	('f982dc7c-7f06-487c-ba3d-08868d207f4c', 'container orchestration', 'Container Orchestration', 'infrastructure', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('3a6a8fb6-31ea-4625-9a60-3edfe8e137b1', 'gitops', 'GitOps', 'devops', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('2e0626cb-340c-4708-8423-b933c95cf6ca', 'observability', 'Observability', 'observability', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('68f51766-c21b-4b08-8d1e-0b0b82c22f4d', 'cost optimisation', 'Cost Optimisation', 'cloud', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('2349cbc0-fba0-4719-9283-89b6edeec9c2', 'prompt engineering', 'Prompt Engineering', 'ml', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('45ef3d34-1ce6-42a9-8be5-00fc390bf68f', 'embeddings retrieval', 'Embeddings Retrieval', 'ml', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('e0041566-e2e2-4675-9458-eba58354068e', 'structured output', 'Structured Output', 'ml', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('dbce2ef9-ebe9-40f9-9a0f-959527efbd8d', 'access control', 'Access Control', 'security', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('8e648fd5-5218-4f73-b0e2-23d303f2c446', 'secrets management', 'Secrets Management', 'security', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('2d604da4-e008-48fd-ba0a-74fa345cfcea', 'event driven architecture', 'Event-Driven Architecture', 'architecture', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('e8863c0a-21f4-4443-a25b-88c2e2e8880e', 'caching strategy', 'Caching Strategy', 'backend', 'curated', 'seed', true, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.116013+00', NULL, 'curated', NULL),
	('8a773178-7233-4056-9d8e-5d27b5a96e0a', 'cross-functional partnership', 'cross-functional partnership', 'other', 'auto_imported', 'role_ontology', false, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.118793+00', NULL, NULL, NULL),
	('9937be42-d526-422e-85b4-de5fcc8e9bcc', 'cross-functional leadership', 'cross-functional leadership', 'other', 'auto_imported', 'role_ontology', false, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.118793+00', NULL, NULL, NULL),
	('0be9c4bd-b1a7-47c8-8a77-1711929bbbf3', 'data-driven decisions', 'data-driven decisions', 'other', 'auto_imported', 'role_ontology', false, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.118793+00', NULL, NULL, NULL),
	('72c3a547-a668-4c8c-9d77-582e0b1802bf', 'user empathy', 'user empathy', 'other', 'auto_imported', 'role_ontology', false, NULL, '2026-12-10 08:31:49.116013+00', '2026-12-10 08:31:49.118793+00', NULL, NULL, NULL),
	('be69a61d-bc84-4f97-b07b-c9602ce353b7', 'large language models', 'Large Language Models', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('234d746e-ecbc-4d78-9cc4-ee89c34ea9a0', 'ai agents', 'AI Agents', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('248331dc-eadc-450a-a3b9-7cee6904c695', 'agentic workflows', 'Agentic Workflows', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('a88aefca-ad57-4c09-8ece-fefe779d7d20', 'langchain', 'LangChain', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('32d1157e-e266-40d3-a2cd-b85125ea2a1e', 'llamaindex', 'LlamaIndex', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('4df7c7f8-7bb0-4b3d-910e-c4b2e1b3fa73', 'langgraph', 'LangGraph', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('32114ab0-51a4-4c81-ac6e-93efcb395577', 'fine-tuning', 'Fine-Tuning', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('60e903fe-2cf8-4d13-9c0b-907b6b1c696a', 'instruction tuning', 'Instruction Tuning', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('e8e0bc37-f2c6-4957-a0bc-2ff3b40b8291', 'rlhf', 'RLHF', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('784432b8-aa6f-4a1b-bd38-32ffe3fef053', 'supervised fine-tuning', 'Supervised Fine-Tuning', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('b3498c7f-5309-4d63-bba5-cd6f2c948a50', 'model deployment', 'Model Deployment', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('d8ca101e-e568-413e-946c-d7298dcfbb2b', 'model monitoring', 'Model Monitoring', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('8def0d42-f320-4de1-aecb-fa645918e25f', 'mlops', 'MLOps', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('b972cb54-aa72-4e50-8861-bfa8152e8ae1', 'reranking', 'Reranking', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('de49f6e4-a20f-4564-bde0-e452768ba37e', 'semantic search', 'Semantic Search', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('dafc547e-4be4-4d05-961f-71f5cc42e565', 'llm evaluation', 'LLM Evaluation', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('080548ac-5d68-4aa5-8364-960d714a7363', 'llama', 'Llama', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('37827c67-182b-4319-bae2-f1fa9e5e2f4f', 'mistral', 'Mistral', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('b76cbb8f-7040-4e71-9ab4-2d03123c7166', 'hugging face', 'Hugging Face', 'ml', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('6f1c2c42-f00f-404b-b90f-a7dffa812a13', 'faiss', 'FAISS', 'database', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('55756e34-dd02-45f7-867d-aa23cc23227a', 'weaviate', 'Weaviate', 'database', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('de3d42b7-f5e6-4d25-b556-fdac713c659b', 'pinecone', 'Pinecone', 'database', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('0c9d99fc-007f-4078-9161-69633cec92a8', 'milvus', 'Milvus', 'database', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('c47360ed-90bf-4fb3-a9ae-2557c225b457', 'qdrant', 'Qdrant', 'database', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('baf17408-2ca2-4b72-a730-6e7aca0484b2', 'data warehousing', 'Data Warehousing', 'data', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('b97a829b-c201-4dd3-ae3f-fdd78e1184b6', 'etl pipelines', 'ETL Pipelines', 'data', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('031e975f-e8a9-486a-91d3-c89f10587d80', 'elt pipelines', 'ELT Pipelines', 'data', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('8ab2944d-5e51-453d-8d52-8935d1ed2e55', 'data pipelines', 'Data Pipelines', 'data', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('acad786e-e200-4192-a9c5-5bd132997ba4', 'data governance', 'Data Governance', 'data', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('1cc5ac73-05ad-40a7-8398-ec764de7b65a', 'airflow', 'Apache Airflow', 'data', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('eb1a9116-044f-421c-920b-23d88e47daca', 'jenkins', 'Jenkins', 'devops', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('65cb7dda-9129-4925-bd55-9fd757d08208', 'spinnaker', 'Spinnaker', 'devops', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('e9da7c02-9265-4e08-8f68-39723c324b59', 'continuous testing', 'Continuous Testing', 'devops', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('085d904c-1807-4977-b575-583a400109ab', 'automated deployment', 'Automated Deployment', 'devops', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('ae5ab8c6-73a3-4dbb-a0ce-12f93c18539d', 'powershell', 'PowerShell', 'language', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('ece474f0-6ea4-46e8-9f06-4d25b8f3ed18', 'mlflow', 'MLflow', 'devops', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('85ad05ee-812c-4706-8454-941652240ec7', 'kubeflow', 'Kubeflow', 'devops', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('d2fc73d8-7c48-4537-8243-8ead607a3a59', 'site reliability engineering', 'Site Reliability Engineering', 'infrastructure', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('90a8c103-dd00-496e-af69-f010ea95448a', 'platform engineering', 'Platform Engineering', 'infrastructure', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('0b37133c-e194-496e-bf2b-33b2026b1ae1', 'devsecops', 'DevSecOps', 'security', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('f2d6c698-8840-4860-9ba2-429ad8aecc53', 'microsoft azure', 'Microsoft Azure', 'cloud', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('fabbc626-2474-4da7-b011-1646a6830e72', 'google cloud platform', 'Google Cloud Platform', 'cloud', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('65c86946-15aa-47a6-bc8e-c29a317c8b04', 'aws sagemaker', 'AWS SageMaker', 'cloud', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('df771ed1-4c1d-49e0-adcf-689a7df73e5e', 'vertex ai', 'Vertex AI', 'cloud', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('8ffad921-ca5b-4fa5-8fd2-b8d8201fdbcf', 'azure machine learning', 'Azure Machine Learning', 'cloud', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('12793c60-b51d-4c3f-b6e4-f1c63230afbb', 'elk stack', 'ELK Stack', 'observability', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('c7360956-66a8-4e77-8da5-49104a181e2d', 'jaeger', 'Jaeger', 'observability', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('6a1807eb-e9c8-4d6b-8dfa-a08555229d84', 'cloud security', 'Cloud Security', 'security', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('d32914b5-b2a1-4f72-8e91-d94c7cedc3c3', 'zero trust architecture', 'Zero Trust Architecture', 'security', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('21906260-cf36-437f-8fb5-df252034f5ac', 'penetration testing', 'Penetration Testing', 'security', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('233a0272-cbe3-447b-9144-c79e15b4bde0', 'soc 2 compliance', 'SOC 2 Compliance', 'security', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('6996c2ca-77b9-45cf-bd16-0b38dd66075c', 'identity providers', 'Identity Providers', 'security', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('864d3888-a95e-4974-aeed-addd6df1744f', 'ruby', 'Ruby', 'language', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('b64cfd17-5c05-4b77-be48-8b5edebd22c1', 'async programming', 'Async Programming', 'backend', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('d9440d53-f0c6-4585-a8e5-35a0c979e092', 'technical troubleshooting', 'Technical Troubleshooting', 'other', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('e94e6e5e-61fd-4cf9-9042-d4f7ddaeb6f4', 'customer communication', 'Customer Communication', 'other', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('d1f1d9ad-c3e9-4f34-b54a-b65b54065dc4', 'linux administration', 'Linux Administration', 'infrastructure', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('4135bbb2-1323-4e66-b603-1111c9cd8057', 'networking', 'Networking', 'infrastructure', 'auto_imported', 'jd_market_2026', true, NULL, '2026-12-10 08:31:49.12124+00', '2026-12-10 08:31:49.12124+00', NULL, 'curated', 'internal:jd-demand-2026'),
	('e8be1ef4-42b4-4592-b253-191af033211f', 'process automation', 'Process Automation', 'devops', 'curated', 'p2-concepts', true, NULL, '2026-12-10 08:31:49.152034+00', '2026-12-10 08:31:49.152034+00', NULL, NULL, NULL),
	('82c5ca52-a213-4c82-996d-f4060214d0d4', 'distributed systems', 'Distributed Systems', 'architecture', 'curated', 'p2-concepts', true, NULL, '2026-12-10 08:31:49.152034+00', '2026-12-10 08:31:49.152034+00', NULL, NULL, NULL);


--
-- Data for Name: concept_evidence; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: devops_topic_mappings; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.devops_topic_mappings (canonical_topic_name, display_name, topic_group, mapped_ontology_categories, mapped_canonicals, jd_signal_keywords, source, as_of) VALUES
	('devops_iac', 'Infrastructure as Code', 'iac', '["iac"]', '[]', '["terraform", "cloudformation", "cdk", "pulumi", "infrastructure as code"]', 'technology_ontology.category=iac (034:28-34)', '2026-06-02'),
	('devops_containers', 'Containerization', 'containers', '["container_runtime"]', '[]', '["docker", "container", "oci image"]', 'technology_ontology.category=container_runtime', '2026-06-02'),
	('devops_orchestration', 'Container Orchestration (Kubernetes)', 'orchestration', '["orchestration"]', '[]', '["kubernetes", "k8s", "eks", "orchestration", "autoscaling"]', 'technology_ontology.category=orchestration', '2026-06-02'),
	('devops_cicd', 'CI/CD & GitOps', 'cicd', '["ci_cd"]', '[]', '["ci/cd", "github actions", "gitops", "argocd", "pipeline", "deployment"]', 'technology_ontology.category=ci_cd', '2026-06-02'),
	('devops_observability', 'Observability & Monitoring', 'observability', '["observability"]', '[]', '["observability", "prometheus", "grafana", "monitoring", "tracing", "alerting", "slo"]', 'technology_ontology.category=observability', '2026-06-02'),
	('devops_cloud_compute', 'Cloud Compute', 'cloud', '["cloud_compute"]', '[]', '["ec2", "ecs", "eks", "compute", "fargate"]', 'technology_ontology.category=cloud_compute', '2026-06-02'),
	('devops_cloud_storage', 'Cloud Storage', 'cloud', '["cloud_storage"]', '[]', '["s3", "ebs", "backup", "object storage"]', 'technology_ontology.category=cloud_storage', '2026-06-02'),
	('devops_cloud_database', 'Cloud Databases', 'cloud', '["cloud_database"]', '[]', '["rds", "aurora", "dynamodb", "managed database"]', 'technology_ontology.category=cloud_database', '2026-06-02'),
	('devops_cloud_serverless', 'Serverless', 'cloud', '["cloud_serverless"]', '[]', '["lambda", "step functions", "serverless", "event-driven"]', 'technology_ontology.category=cloud_serverless', '2026-06-02'),
	('devops_networking', 'Cloud Networking', 'networking', '["cloud_networking"]', '[]', '["vpc", "load balancer", "route53", "cloudfront", "ingress", "service mesh", "dns"]', 'technology_ontology.category=cloud_networking', '2026-06-02'),
	('devops_security_iam', 'Security & IAM', 'security', '["cloud_security"]', '[]', '["iam", "least privilege", "secrets", "kms", "encryption", "waf", "cloudtrail", "audit"]', 'technology_ontology.category=cloud_security', '2026-06-02'),
	('devops_messaging', 'Messaging & Eventing', 'messaging', '["message_broker"]', '[]', '["sqs", "sns", "eventbridge", "kafka", "queue", "pub/sub", "event-driven"]', 'technology_ontology.category=message_broker', '2026-06-02');


--
-- Data for Name: document_embeddings; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: dsa_topics; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.dsa_topics (canonical_name, display_name, category, jd_signal_keywords, prerequisites, practice_pointer, source, as_of) VALUES
	('dsa_arrays_strings', 'Arrays & Strings', 'arrays_strings', '["parsing", "string processing", "array", "buffer"]', '[]', 'leetcode.com/tag/array', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_hashing', 'Hash Maps / Sets', 'hashing', '["lookup", "dedup", "cache", "index", "frequency"]', '[]', 'leetcode.com/tag/hash-table', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_two_pointers', 'Two Pointers', 'arrays_strings', '["sorted", "in-place", "partition"]', '["dsa_arrays_strings"]', 'leetcode.com/tag/two-pointers', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_sliding_window', 'Sliding Window', 'arrays_strings', '["substring", "subarray", "streaming", "window", "rate"]', '["dsa_arrays_strings"]', 'leetcode.com/tag/sliding-window', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_binary_search', 'Binary Search', 'searching', '["sorted", "search", "log n", "threshold"]', '[]', 'leetcode.com/tag/binary-search', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_linked_list', 'Linked Lists', 'linked_list', '["linked list", "pointer", "node"]', '[]', 'leetcode.com/tag/linked-list', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_stack_queue', 'Stacks & Queues', 'stack_queue', '["stack", "queue", "LIFO", "FIFO", "parsing", "expression"]', '[]', 'leetcode.com/tag/stack', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_trees', 'Trees & BST', 'trees', '["tree", "hierarchy", "BST", "traversal", "DOM", "filesystem"]', '["dsa_recursion"]', 'leetcode.com/tag/tree', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_tries', 'Tries', 'trees', '["prefix", "autocomplete", "dictionary", "search suggestion"]', '["dsa_trees"]', 'leetcode.com/tag/trie', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_heaps', 'Heaps / Priority Queues', 'heaps', '["top k", "priority", "scheduling", "ranking", "median", "streaming"]', '[]', 'leetcode.com/tag/heap-priority-queue', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_graph_traversal', 'Graph Traversal (BFS/DFS)', 'graphs', '["graph", "dependency", "shortest path", "network", "relationship", "traversal"]', '["dsa_recursion", "dsa_stack_queue"]', 'leetcode.com/tag/graph', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_union_find', 'Union-Find', 'graphs', '["connected components", "grouping", "disjoint", "merge accounts"]', '["dsa_graph_traversal"]', 'leetcode.com/tag/union-find', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_topological_sort', 'Topological Sort', 'graphs', '["dependency order", "build order", "scheduling", "DAG"]', '["dsa_graph_traversal"]', 'leetcode.com/tag/topological-sort', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_recursion', 'Recursion', 'recursion', '["recursive", "divide and conquer", "tree"]', '[]', 'leetcode.com/tag/recursion', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_backtracking', 'Backtracking', 'recursion', '["combinations", "permutations", "constraint", "search space"]', '["dsa_recursion"]', 'leetcode.com/tag/backtracking', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_dynamic_programming', 'Dynamic Programming', 'dynamic_programming', '["optimi", "maximi", "minimi", "count ways", "subsequence", "DP"]', '["dsa_recursion"]', 'neetcode.io/roadmap', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_greedy', 'Greedy', 'greedy', '["interval", "schedule", "minimum number", "optimi"]', '[]', 'leetcode.com/tag/greedy', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_intervals', 'Intervals', 'arrays_strings', '["interval", "merge", "overlap", "calendar", "range"]', '["dsa_arrays_strings"]', 'leetcode.com/tag/intervals', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_sorting', 'Sorting & Comparators', 'sorting', '["sort", "order", "ranking", "comparator"]', '[]', 'leetcode.com/tag/sorting', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_bit_manipulation', 'Bit Manipulation', 'math', '["bit", "mask", "XOR", "binary", "flags"]', '[]', 'leetcode.com/tag/bit-manipulation', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_matrix', 'Matrix / Grid', 'arrays_strings', '["grid", "matrix", "2d", "image", "board"]', '["dsa_arrays_strings"]', 'leetcode.com/tag/matrix', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_concurrency', 'Concurrency Primitives', 'concurrency', '["concurren", "thread", "lock", "atomic", "race", "parallel"]', '[]', 'leetcode.com/tag/concurrency', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01'),
	('dsa_complexity', 'Complexity Analysis', 'foundations', '["scale", "performance", "latency", "big o", "efficient", "optimi"]', '[]', 'Tech Interview Handbook (complexity)', 'Tech Interview Handbook, retrieved 2026-06-01', '2026-06-01');


--
-- Data for Name: dsa_evidence; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: dsa_scanned_commits; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: evidence_provenance; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: resume_imports; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_career_history; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: experience_embeddings; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ingestion_audit_log; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: interview_stages; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: leadership_principles; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.leadership_principles (principle_id, framework, name, interpretation, signal_keywords, story_shapes, probing_patterns, failure_modes, display_order, source, as_of) VALUES
	('amazon.customer_obsession', 'amazon', 'Customer Obsession', 'Start from the customer and work backwards; obsess over earning and keeping trust rather than over competitors. Evaluated on whether you can name the specific customer, the actual problem in their words, and a decision you made against your own convenience or local metric in their favour.', '["customer", "user feedback", "work backwards", "support ticket", "churn", "nps", "adoption", "customer impact", "usability", "complaint", "retention", "onboarding"]', '["You changed a roadmap or design after watching/listening to real users, against your initial preference", "You absorbed cost or extra work to fix a customer-facing problem others called acceptable"]', '["Who exactly was the customer, and how did you learn what they needed?", "What did you give up (time, elegance, a metric) to serve them?", "How did you know it actually helped them, not just that you shipped it?"]', '["talks about the product but never names a real customer or their words", "conflates internal stakeholders with end customers", "claims customer impact with no before/after signal"]', 1, 'curated-2026', '2026-06-05'),
	('amazon.ownership', 'amazon', 'Ownership', 'Act on behalf of the whole company, not just your task; own outcomes end to end including the parts nobody assigned you. The strongest signal is operating the thing you built — on-call, incidents, postmortems — and fixing root causes instead of handing problems off with "that is not my team".', '["incident", "on-call", "postmortem", "took ownership", "end to end", "operational", "root cause", "runbook", "sev", "follow-through", "beyond my scope", "long term"]', '["You owned a problem outside your formal remit because it would otherwise fall through the cracks", "You ran the operational lifecycle of something you built and drove a permanent fix after an incident"]', '["What was technically not your job here, and why did you take it anyway?", "What did the long-term fix look like versus the quick patch, and which did you do?", "What happened when it broke at 3am — who got paged and what did you change so it would not recur?"]', '["frames ownership as just doing assigned tasks well", "stops at shipping with no operational/maintenance story", "blames another team instead of describing what they drove"]', 2, 'curated-2026', '2026-06-05'),
	('amazon.invent_and_simplify', 'amazon', 'Invent and Simplify', 'Seek new ideas from everywhere and reduce complexity rather than add it; being externally aware so you are not reinventing. Evaluated on a non-obvious solution AND a deliberate simplification — removing a system, collapsing steps, deleting code — not just building something new.', '["simplify", "redesign", "reduce complexity", "novel", "prototype", "automation", "eliminate", "consolidate", "deprecate", "remove", "invented", "streamline"]', '["You replaced a complex/manual process with a simpler design and can quantify what got removed", "You invented a non-obvious approach after rejecting the default solution"]', '["What was the obvious solution, and why did you reject it?", "What did you remove or simplify, and how do you know it was actually simpler for users/operators?", "Where did the idea come from — what outside source informed it?"]', '["adds a new system but never simplifies anything", "calls routine work novel", "complexity reduction asserted with no concrete thing removed"]', 3, 'curated-2026', '2026-06-05'),
	('amazon.are_right_a_lot', 'amazon', 'Are Right A Lot', 'Have strong judgement and good instincts, seek diverse perspectives, and work to disconfirm your own beliefs. The signal is calibrated judgement under uncertainty — a decision made on incomplete data that you can defend — plus evidence you actively looked for ways you were wrong.', '["judgement", "decision", "tradeoff", "data-informed", "hypothesis", "seek perspectives", "disconfirm", "calibration", "intuition", "weighed options", "wrong"]', '["You made a high-stakes call with incomplete information and it held up, and you can explain the reasoning", "You changed your mind after seeking a dissenting view and the outcome was better for it"]', '["What information did you have versus need, and how did you decide anyway?", "Whose perspective did you seek that disagreed with you?", "Looking back, was the decision right because of judgement or luck — how do you know?"]', '["presents only decisions that worked, never the reasoning", "never sought a contrary view", "confuses being confident with being right"]', 4, 'curated-2026', '2026-06-05'),
	('amazon.learn_and_be_curious', 'amazon', 'Learn and Be Curious', 'Never stop learning and seek to improve yourself; explore new possibilities and act on curiosity. Evaluated on self-directed learning that changed how you worked — you picked up an unfamiliar technology or domain because the problem demanded it, not because someone assigned a course.', '["learned", "self-taught", "new technology", "unfamiliar", "explored", "curiosity", "deep dive", "upskilled", "experiment", "read the source", "picked up"]', '["You taught yourself an unfamiliar technology/domain to solve a real problem and shipped with it", "You went deep on how something worked out of curiosity and it later paid off"]', '["What did you not know at the start, and how did you close that gap?", "Why learn it yourself rather than hand it to someone who already knew?", "What did the learning let you do that you could not before?"]', '["lists technologies used with no story of learning anything new", "learning was assigned/passive, not self-directed", "curiosity claimed but no concrete exploration"]', 5, 'curated-2026', '2026-06-05'),
	('amazon.hire_and_develop_the_best', 'amazon', 'Hire and Develop the Best', 'Raise the performance bar with every hire and promotion, and develop others through coaching and feedback. For individual contributors the signal is mentoring, unblocking, or levelling up teammates — and sometimes giving hard feedback — not formal management authority.', '["mentored", "onboarded", "coached", "feedback", "pairing", "raised the bar", "grew the team", "interview", "developed", "unblocked", "taught"]', '["You mentored or coached someone and can point to how they grew because of it", "You gave difficult, direct feedback that improved a teammate or a hiring outcome"]', '["Who did you develop, and what could they do after that they could not before?", "Did you ever give feedback that was hard to deliver — what and how?", "How did you raise the bar rather than just fill a seat?"]', '["claims mentoring but describes only answering occasional questions", "no evidence the other person actually grew", "avoids any mention of hard feedback"]', 6, 'curated-2026', '2026-06-05'),
	('amazon.insist_on_the_highest_standards', 'amazon', 'Insist on the Highest Standards', 'Hold a relentlessly high bar that many think is unreasonably high, and refuse to let defects pass downstream. Evaluated on a concrete instance where you raised quality — tests, review rigour, reliability, a refusal to ship — even when it cost time and was unpopular.', '["quality bar", "code review", "testing", "refused to ship", "standard", "defect", "raised the bar", "rigor", "linting", "coverage", "no broken windows"]', '["You held the line on quality (blocked a release, demanded tests) despite schedule pressure, and it paid off", "You drove a standard — review rigour, test coverage, reliability target — that the team adopted"]', '["What was the standard, and why was it higher than what the team accepted?", "What did insisting on it cost you, and was it worth it?", "How did you make the standard stick beyond the one instance?"]', '["describes generic good practices with no moment of holding the line", "high standards claimed but defects shipped anyway", "standard set for self only, never propagated"]', 7, 'curated-2026', '2026-06-05'),
	('amazon.think_big', 'amazon', 'Think Big', 'Create and communicate a bold direction that inspires results; think differently and look around corners. The signal is a vision beyond the immediate ask — you designed for an order-of-magnitude bigger future or reframed the problem — while still grounding it in something you actually delivered.', '["vision", "long term", "10x", "scalable", "reframed", "strategic", "bold", "platform", "beyond the ask", "future-proof", "bigger picture"]', '["You reframed a narrow task into a bigger opportunity and pursued the larger version", "You designed deliberately for a much larger scale/scope than currently required and it later mattered"]', '["What was the small version of this, and why did you go bigger?", "How did you communicate the vision so others bought in?", "How did you avoid over-building — where was the line between bold and wasteful?"]', '["confuses thinking big with over-engineering", "bold vision with nothing actually built toward it", "just did the task as scoped, no larger framing"]', 8, 'curated-2026', '2026-06-05'),
	('amazon.bias_for_action', 'amazon', 'Bias for Action', 'Speed matters; value calculated risk-taking and decisions/actions that are reversible without extensive study. Evaluated on shipping or unblocking quickly under uncertainty — a two-way-door decision you made fast — while showing you knew which risks were reversible and which were not.', '["shipped fast", "prototype", "unblocked", "reversible", "two-way door", "moved quickly", "calculated risk", "mvp", "iterate", "decided without full data", "momentum"]', '["You moved fast on a reversible decision and unblocked progress instead of waiting for certainty", "You shipped a lean version to learn, then iterated, rather than over-planning"]', '["How did you decide it was safe to move without more data?", "Was this reversible — how did you know, and would you move that fast on a one-way door?", "What did moving fast cost, and how did you contain the downside?"]', '["recklessness framed as speed (acted fast on an irreversible high-stakes call)", "analysis-paralysis dressed up as diligence", "no notion of reversible vs irreversible"]', 9, 'curated-2026', '2026-06-05'),
	('amazon.frugality', 'amazon', 'Frugality', 'Accomplish more with less; constraints breed resourcefulness, self-sufficiency, and invention — no points for headcount, budget, or fixed expense. The engineering signal is delivering with limited resources, cutting cost without cutting outcomes, or choosing a cheaper approach that worked just as well.', '["cost", "budget", "resourceful", "reduced spend", "free tier", "reused", "constraint", "efficient", "cheaper alternative", "did more with less", "optimized cost", "scale to zero"]', '["You delivered a real outcome under tight resource/budget constraints by being resourceful", "You cut infrastructure or operating cost significantly without degrading the result"]', '["What was the constraint, and how did it change your approach?", "What was the cheaper path you took, and what did you give up — if anything?", "How do you know the savings were real and the outcome held?"]', '["equates frugality with cutting corners that hurt the outcome", "claims cost savings with no figure or baseline", "spent freely and calls it efficient"]', 10, 'curated-2026', '2026-06-05'),
	('amazon.earn_trust', 'amazon', 'Earn Trust', 'Listen attentively, speak candidly, treat others respectfully, and be vocally self-critical even when awkward; benchmark yourself against the best. The signal is owning a mistake openly, giving honest status (including bad news), and building credibility through consistent follow-through.', '["admitted", "mistake", "candid", "transparent", "apologized", "self-critical", "credibility", "honest", "trust", "follow-through", "communicated risk", "owned the failure"]', '["You openly owned a mistake, communicated it early, and fixed it — earning rather than losing trust", "You gave hard, candid news (a slip, a risk) to stakeholders instead of hiding it"]', '["What is something you got wrong here, and how did you handle telling people?", "How did you deliver bad news — and what did that do to the relationship?", "How did people come to trust your word over time?"]', '["no mistake ever admitted; everything went well", "candour claimed but only flattering details shared", "hid or delayed bad news"]', 11, 'curated-2026', '2026-06-05'),
	('amazon.dive_deep', 'amazon', 'Dive Deep', 'Operate at all levels, stay connected to the details, audit frequently, and be skeptical when metrics and anecdote diverge; no task is beneath you. The signal is going below the abstraction — reading logs, profiling, tracing, querying raw data — to find a true root cause others missed.', '["root cause", "logs", "profiling", "traced", "debugged", "metrics", "audited", "reproduced", "raw data", "drilled down", "instrumented", "read the source"]', '["You dug below the surface (logs, traces, raw data) to find a non-obvious root cause others stopped short of", "You distrusted a metric/anecdote and verified the real numbers yourself"]', '["How far down did you actually go — what did you read or measure directly?", "Where did the obvious explanation turn out wrong, and how did you find the real cause?", "What detail did everyone else miss, and why?"]', '["stops at the symptom or the first plausible cause", "relies on others summary instead of looking themselves", "claims root cause with no detail of how it was found"]', 12, 'curated-2026', '2026-06-05'),
	('amazon.have_backbone_disagree_and_commit', 'amazon', 'Have Backbone; Disagree and Commit', 'Respectfully challenge decisions you disagree with even when uncomfortable; do not compromise for social cohesion — but once a decision is made, commit fully. The signal is BOTH halves: you pushed back with reasoning, AND you committed wholeheartedly when overruled.', '["disagreed", "pushed back", "challenged", "committed anyway", "escalated", "conviction", "overruled", "backbone", "made the case", "then fully supported", "aligned"]', '["You disagreed with a decision, made your case directly, were overruled, then committed fully and made it succeed", "You challenged a popular direction with evidence despite social pressure"]', '["What did you disagree with, and how directly did you say so — to whom?", "When the decision went against you, what did you actually do next?", "How do you distinguish principled disagreement from just being difficult?"]', '["disagreed but never committed (kept undermining)", "committed but never actually voiced the disagreement", "frames stubbornness as backbone"]', 13, 'curated-2026', '2026-06-05'),
	('amazon.deliver_results', 'amazon', 'Deliver Results', 'Focus on the key inputs and deliver them with the right quality and in a timely fashion; rise to the occasion and never settle despite setbacks. Evaluated on a concrete shipped outcome with a measurable result, AND how you overcame a real obstacle to get there.', '["delivered", "shipped", "launched", "on time", "despite", "overcame", "hit the goal", "measurable", "results", "unblocked the launch", "met the deadline", "outcome"]', '["You delivered a meaningful result despite a serious setback, and can quantify the outcome", "You identified the key inputs and drove them to completion under a real deadline"]', '["What did you actually deliver, and what was the measurable result?", "What setback nearly derailed it, and how did you push through?", "What were the key inputs you focused on versus the noise you ignored?"]', '["describes effort/activity with no delivered outcome", "no measurable result, only that it was done", "setbacks omitted, so resilience cannot be assessed"]', 14, 'curated-2026', '2026-06-05'),
	('amazon.earths_best_employer', 'amazon', 'Strive to be Earth''s Best Employer', 'Work to make the workplace safer, more productive, more diverse, and more just; lead with empathy, have fun, and make it easy for others to have fun too. For engineers the signal is improving the team''s working environment — reducing toil, improving inclusion, mentoring, or psychological safety — not just shipping features.', '["team health", "reduced toil", "inclusive", "psychological safety", "empathy", "developer experience", "mentoring", "work environment", "burnout", "made it easier", "onboarding"]', '["You improved the team''s environment or developer experience (cut toil, improved inclusion/safety) measurably", "You led with empathy through a hard period and the team came out stronger"]', '["What did you change that made the team better off, not just the product?", "How did you know it actually helped people, not just felt good?", "What did you do when someone was struggling or excluded?"]', '["only feature delivery, nothing about people or environment", "empathy asserted with no concrete action", "improvement claimed with no signal it landed"]', 15, 'curated-2026', '2026-06-05'),
	('amazon.success_and_scale_broad_responsibility', 'amazon', 'Success and Scale Bring Broad Responsibility', 'Recognise that decisions have consequences beyond the immediate goal — for society, the planet, security, privacy, and future users — and act with humility and care. The engineering signal is considering second-order effects: security, privacy, abuse, accessibility, cost-to-society, or long-term maintenance burden.', '["security", "privacy", "accessibility", "abuse", "second-order", "unintended consequence", "sustainability", "responsible", "data protection", "long-term impact", "duty of care", "compliance"]', '["You weighed the broader consequences (security, privacy, abuse, accessibility) and changed the design accordingly", "You anticipated an unintended harm at scale and built a safeguard before it bit"]', '["What second-order effects did you consider beyond making it work?", "How could this be misused or harm someone at scale, and what did you do about it?", "What did you choose to do that was harder but more responsible?"]', '["considers only the happy path, no broader consequences", "mentions security/privacy as an afterthought with no action", "treats scale as purely a performance problem"]', 16, 'curated-2026', '2026-06-05'),
	('generic.leadership', 'generic', 'Leadership', 'Influencing outcomes and people without necessarily having authority — setting direction, taking responsibility, and getting others to follow. Evaluated on a moment you stepped up: drove a decision, rallied people, or owned an outcome others would not.', '["led", "drove", "initiative", "took charge", "rallied", "owned the outcome", "set direction", "influenced", "without authority", "stepped up"]', '["You stepped into a leadership vacuum and drove an outcome others would not own", "You influenced a team or decision without formal authority"]', '["What did you lead, and what would have happened if you had not stepped in?", "How did you get people to follow when you had no authority over them?", "What did you own when it went wrong?"]', '["describes being assigned a lead title with no actual leadership act", "took credit for a team effort with no personal leadership signal"]', 1, 'curated-2026', '2026-06-05'),
	('generic.decision_making', 'generic', 'Decision Making', 'Making sound, defensible decisions under uncertainty and trade-offs, and owning the consequences. Evaluated on the reasoning: what options you weighed, what data you had versus needed, and how you decided when the answer was not obvious.', '["decision", "tradeoff", "weighed options", "under uncertainty", "data-informed", "chose", "prioritized", "judgement", "pros and cons", "decided"]', '["You made a hard call between genuine trade-offs and can defend the reasoning", "You decided under real uncertainty and owned how it turned out"]', '["What were the real alternatives, and why did you pick this one?", "What did you not know, and how did you decide anyway?", "Would you make the same call again — why?"]', '["presents only the chosen option with no alternatives considered", "decision was obvious, no real trade-off", "outcome described but not the reasoning"]', 2, 'curated-2026', '2026-06-05'),
	('generic.conflict', 'generic', 'Handling Conflict', 'Navigating disagreement with people or priorities productively — surfacing the issue, hearing the other side, and reaching a workable resolution without damaging the relationship. Evaluated on a real disagreement and how you moved it to resolution.', '["disagreement", "conflict", "resolved", "compromise", "aligned", "pushed back", "heard them out", "tension", "negotiated", "found common ground"]', '["You had a substantive disagreement with a colleague/stakeholder and resolved it constructively", "You mediated or de-escalated a conflict and reached a workable outcome"]', '["What was the disagreement actually about, and what was the other person''s view?", "How did you move from conflict to resolution?", "What did you concede, and what did you hold firm on?"]', '["describes a conflict with no resolution or follow-through", "frames the other party entirely at fault", "avoided the conflict rather than addressing it"]', 3, 'curated-2026', '2026-06-05'),
	('generic.growth', 'generic', 'Growth and Learning', 'Actively developing your own skills and adapting when the situation demands something you did not already know. Evaluated on self-directed learning that changed your work and on how you respond to feedback and failure.', '["learned", "self-taught", "feedback", "grew", "adapted", "unfamiliar", "improved", "upskilled", "mistake", "new skill", "reflected"]', '["You taught yourself something new to meet a real need and applied it", "You took hard feedback or a failure and visibly changed because of it"]', '["What did you have to learn that you did not know, and how?", "What feedback changed how you work?", "What did a failure teach you, concretely?"]', '["lists skills with no story of acquiring them", "claims growth with no behaviour change", "defensive about feedback or failure"]', 4, 'curated-2026', '2026-06-05'),
	('generic.impact', 'generic', 'Impact and Results', 'Delivering outcomes that matter and being able to show the result, not just the effort. Evaluated on a concrete shipped result with a measurable effect and your specific contribution to it.', '["delivered", "shipped", "result", "measurable", "impact", "outcome", "improved", "reduced", "increased", "launched", "drove the result"]', '["You delivered a result with a measurable effect and can isolate your own contribution", "You drove a meaningful outcome through to completion despite obstacles"]', '["What was the measurable result, and what part was specifically yours?", "How do you know the impact was real and not coincidence?", "What obstacle did you overcome to deliver it?"]', '["describes activity/effort with no outcome", "no measurable result, just that work happened", "cannot separate own contribution from the team''s"]', 5, 'curated-2026', '2026-06-05'),
	('generic.integrity', 'generic', 'Integrity and Trust', 'Being honest, owning mistakes, and acting consistently with what you say — including delivering uncomfortable truths. Evaluated on owning a mistake openly and on giving candid information when it would have been easier to stay quiet.', '["honest", "admitted", "mistake", "transparent", "candid", "owned it", "trust", "integrity", "told the truth", "self-critical", "raised the concern"]', '["You owned a mistake openly and dealt with the consequences rather than hiding it", "You gave a hard, honest message when staying quiet would have been easier"]', '["What did you get wrong, and how did you handle telling people?", "When did you say something uncomfortable because it was true?", "How do people know your word is reliable?"]', '["no mistake ever admitted", "candour claimed but only flattering details given", "stayed quiet when honesty was needed"]', 6, 'curated-2026', '2026-06-05');


--
-- Data for Name: oauth_connections; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ontology_import_runs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: technology_ontology; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.technology_ontology (id, canonical_name, display_name, category, curation_level, source, popularity_score, is_active, notes, created_at, updated_at) VALUES
	('2ea92429-8f7e-4676-b7f7-13526e96326e', 'typescript', 'TypeScript', 'language', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('dfef43a0-dc13-4121-8212-c781f43a054f', 'javascript', 'JavaScript', 'language', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('8338ec74-9772-4573-b060-d7093ce2a5a3', 'python', 'Python', 'language', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('e5631ffb-d578-4980-b5e4-9066340f38c5', 'go', 'Go', 'language', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('5cfefaca-7e79-4979-a8ab-bd8bdbca3b92', 'rust', 'Rust', 'language', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('f1452779-1c9c-4017-a4ba-65a48b8aa9c6', 'java', 'Java', 'language', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('1ff8e71d-a2da-4e2c-8834-cec9c01ede86', 'react', 'React', 'framework_web', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('4486cd9b-2db4-4ac4-ae5d-eccb1b47eaa1', 'nextjs', 'Next.js', 'framework_web', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('c5fcc1e1-c7f8-4ada-bff0-d02efc015faf', 'nodejs', 'Node.js', 'runtime', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('8d8de275-232b-44ae-b914-eb66838deb1c', 'postgresql', 'PostgreSQL', 'database_relational', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('d1df79ec-5a3c-4dd3-904b-12ae16889a2d', 'redis', 'Redis', 'database_kv', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('24133319-d51c-4511-bbd4-c0a5fff14a94', 'pgvector', 'pgvector', 'database_vector', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('0312d0a4-366a-4599-9232-607659c48256', 'docker', 'Docker', 'container_runtime', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('6dff889d-0a41-484b-8b01-3fb307892a83', 'kubernetes', 'Kubernetes', 'orchestration', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('5c1cbaad-41b0-415d-ac2f-ead2b35395a2', 'helm', 'Helm', 'iac', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('856ea403-d871-4f44-866c-7d26b9f43ce2', 'terraform', 'Terraform', 'iac', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'aws_cdk', 'AWS CDK', 'iac', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('c226daa8-7036-40d4-9583-e4713186a392', 'aws_lambda', 'AWS Lambda', 'cloud_serverless', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('8666d9cb-6bbc-42dd-90ca-017ea9f6a161', 'aws_s3', 'Amazon S3', 'cloud_storage', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('68550c3e-59fd-4efc-9b37-0a9d9987148f', 'aws_rds', 'Amazon RDS', 'cloud_database', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('4c2ef82e-bc99-42f0-8035-58343a5307ed', 'aws_bedrock', 'Amazon Bedrock', 'ai_platform', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('d36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', 'github_actions', 'GitHub Actions', 'ci_cd', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('7e4fc267-99e3-48d1-838f-6f8938764570', 'jest', 'Jest', 'testing', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'prometheus', 'Prometheus', 'observability', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('b779a20b-ee53-46b1-a262-147f929585c1', 'grafana', 'Grafana', 'observability', 'curated', 'seed', 0, true, NULL, '2026-12-10 08:31:49.021673+00', '2026-12-10 08:31:49.021673+00'),
	('0cbcd6aa-a410-4611-a0f6-6c438f572955', 'bash', 'Bash', 'language', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('363b7f4b-2ae6-4e41-934f-e6a7887a6ef5', 'bun', 'Bun', 'runtime', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('2a5fa37f-f0ce-4f95-8693-ce669bf520c5', 'yarn', 'Yarn', 'package_manager', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('edb8ceea-8b41-4e8c-9510-51bec681dd4c', 'npm', 'npm', 'package_manager', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('200eeba0-a018-4c9e-94ab-773a37175124', 'esbuild', 'esbuild', 'build_tool', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('f855dbd1-e506-4744-896c-1adfa39b7e59', 'vite', 'Vite', 'build_tool', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('19115c4d-afa3-4e1e-9b45-840efbe0290a', 'tailwindcss', 'Tailwind CSS', 'framework_web', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('a12ba4a6-d825-4961-b066-e4ef9a5d93f3', 'framer_motion', 'Framer Motion', 'framework_web', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('8e0b7e05-cbad-40aa-8f97-fd261d15ef65', 'hono', 'Hono', 'framework_web', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('2fae2ca6-3ad9-4c1f-9471-e860d587d93b', 'vitest', 'Vitest', 'testing', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('d3eadbab-146a-4861-8312-9165e7884758', 'dynamodb', 'Amazon DynamoDB', 'database_nosql', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('f5b030f3-c70b-46c5-83e7-19265ff18d27', 'pgbouncer', 'PgBouncer', 'database_relational', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('ba627436-8c09-448a-bdcd-5fb6bcc564de', 'argocd', 'Argo CD', 'orchestration', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('904b9a8f-672b-45e5-b75f-069c91087437', 'argo_rollouts', 'Argo Rollouts', 'orchestration', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('3be7d8a0-da17-4fcc-8309-f5f4371e5583', 'argocd_image_updater', 'Argo CD Image Updater', 'ci_cd', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('01491811-32ac-49b4-995d-45eda776d77a', 'karpenter', 'Karpenter', 'orchestration', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('f81f1478-27b8-43cc-bd17-62e00cff31ee', 'cluster_autoscaler', 'Cluster Autoscaler', 'orchestration', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('8bb1e944-dd6c-41aa-8555-fd9c2e1b76b3', 'calico', 'Calico', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('0a37d163-2892-463b-bbbd-10b9e50caad6', 'cert_manager', 'cert-manager', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('43236e21-7fbe-44ef-8fd1-aef2ce00e977', 'external_secrets', 'External Secrets Operator', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('a206597e-8f3c-44fd-b776-21b0403d0daa', 'traefik', 'Traefik', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('b1b855ac-303e-4b19-8158-e43405003c9b', 'metrics_server', 'Kubernetes Metrics Server', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('a824f840-2286-4935-bfe2-04cbfeb91fc3', 'aws_load_balancer_controller', 'AWS Load Balancer Controller', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('e88a9556-2d75-47a5-a32b-0d1e599e4fc8', 'crossplane', 'Crossplane', 'iac', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('deeb9709-a364-4358-b369-c5893983f032', 'ansible', 'Ansible', 'iac', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('037b94d8-7251-43c9-b7ea-4d3d2c55301e', 'cdk_nag', 'cdk-nag', 'iac', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('b6117e7b-e677-4f7b-94b3-f80bbaa694b8', 'checkov', 'Checkov', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('e6953be1-d805-4246-ab56-e453cb365953', 'headlamp', 'Headlamp', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('1fb98f0e-0224-4544-a008-5894777e5d3f', 'loki', 'Grafana Loki', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('c586a5f6-75dc-416c-b052-2f44e07e1d72', 'alloy', 'Grafana Alloy', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('8d1a3408-94c8-4e3f-86d1-1416c09f92ab', 'pyroscope', 'Grafana Pyroscope', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('6c16b2e8-c89b-4957-aacf-258193349203', 'alertmanager', 'Alertmanager', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('fd2068e3-12eb-4779-b51b-e2bdf023d555', 'opencost', 'OpenCost', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('2bddb010-9611-4452-9b00-e09e3482e615', 'aws_cloudwatch', 'Amazon CloudWatch', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('777f685a-21e0-4f04-b1bf-77eafc95627a', 'aws_ec2', 'Amazon EC2', 'cloud_compute', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('84344664-49ea-4e4f-98a7-cffcd6602b3c', 'aws_eks', 'Amazon EKS', 'cloud_compute', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('28677dd3-5471-43ef-9a34-b198e05618ba', 'aws_ecr', 'Amazon ECR', 'cloud_compute', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('ba8d4087-9e1f-44b2-ba7b-364a06b2b343', 'aws_ecs', 'Amazon ECS', 'cloud_compute', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('a1dd170e-a3f6-4ba4-83b6-1415f7b2b39a', 'aws_ebs', 'Amazon EBS', 'cloud_storage', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('7d802e80-eb84-4d7c-8cca-f1ac4c4fe66f', 'aws_cloudfront', 'Amazon CloudFront', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('7c30a6e9-4b41-4ff4-8214-afe3f75e7955', 'aws_route53', 'Amazon Route 53', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('cd2fffef-64c2-4e6f-8479-103ca85ff39d', 'aws_api_gateway', 'Amazon API Gateway', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('ff1a362f-0371-4c17-81c0-d4ff70fc4728', 'aws_vpc', 'Amazon VPC', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('e0007f04-315b-4738-882c-7b35c09d9640', 'aws_elb', 'AWS Elastic Load Balancing', 'cloud_networking', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('47b27f44-0643-4da3-8f04-1d3db7b634f4', 'aws_waf', 'AWS WAF', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('2e7838ed-8e50-4edb-ad44-5e0014c788e6', 'aws_iam', 'AWS IAM', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('a3d411ea-04b9-4b3a-8ce5-e075d203008a', 'aws_kms', 'AWS KMS', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('79fda348-2fee-4b73-8f67-8011d19a2cc5', 'aws_secrets_manager', 'AWS Secrets Manager', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('abab27bf-6275-4153-abc5-01981e1bfd3c', 'aws_cognito', 'Amazon Cognito', 'auth', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('020923cf-6df8-4f64-8fdc-c33d9fda4401', 'aws_ssm', 'AWS Systems Manager', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('1397680c-c16e-476d-8546-348db6a83bf1', 'aws_sts', 'AWS STS', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('c64ead6e-df11-48a7-9be2-ebc560ef9b04', 'aws_sqs', 'Amazon SQS', 'message_broker', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('34f178a2-a5e9-4b67-9a54-4dc2fd26f828', 'aws_sns', 'Amazon SNS', 'message_broker', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('b03fc72a-edf3-4524-bb4a-99049e8fa654', 'aws_eventbridge', 'Amazon EventBridge', 'message_broker', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('db44b506-a32d-43e6-8218-853a9e12a59d', 'aws_step_functions', 'AWS Step Functions', 'cloud_serverless', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('a7a86994-e509-42c8-82ea-5cb2fd4b61ad', 'aws_firehose', 'Amazon Data Firehose', 'cloud_serverless', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('e523529c-e2b2-45a3-8c46-28d5a041d575', 'aws_textract', 'Amazon Textract', 'ai_platform', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('7fcf786f-82e5-40bf-a0c3-45674459bc47', 'aws_cost_explorer', 'AWS Cost Explorer', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('0f7c7058-b752-4048-a59f-b2139420b71d', 'aws_cloudformation', 'AWS CloudFormation', 'iac', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('ec113232-c466-41c5-ad65-aed497c425fb', 'aws_cloudtrail', 'AWS CloudTrail', 'cloud_security', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('3dc46ecd-d389-46ae-a50c-888eeb726429', 'aws_backup', 'AWS Backup', 'cloud_storage', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('70a00682-2ac7-42f8-89d2-451fe0ae5780', 'aws_sdk', 'AWS SDK', 'build_tool', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'anthropic_claude', 'Anthropic Claude', 'ai_platform', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('4d6f8b97-d3fd-4d97-9f2c-579709343397', 'boto3', 'boto3', 'build_tool', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('7e8a72df-4c3e-4f7a-bffa-6b08358e202e', 'jwt', 'JSON Web Tokens', 'auth', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('c91e8384-1769-4110-94a9-a942a0dfa92d', 'bcrypt', 'bcrypt', 'auth', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('77ab3f2f-92c0-47e4-bba4-3b32b68d506b', 'zod', 'Zod', 'build_tool', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('af11974b-81f4-4bd6-933b-36e4c6c9d45e', 'opentelemetry', 'OpenTelemetry', 'observability', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('5bba8d6b-18cd-4c90-8eb1-8ea5a6a0d209', 'grpc', 'gRPC', 'api_protocol', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('16940660-562d-438c-a68d-a1552f708267', 'graphql', 'GraphQL', 'api_protocol', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('adef431c-c46b-4f7d-92a7-999cef4c7d58', 'rest', 'REST', 'api_protocol', 'curated', 'seed-035', 0, true, NULL, '2026-12-10 08:31:49.028467+00', '2026-12-10 08:31:49.028467+00'),
	('c56aaefa-da64-49b1-a21c-8142af63634b', 'k8s_networkpolicy', 'Kubernetes NetworkPolicy', 'cloud_networking', 'curated', 'seed-060 K8s RBAC/NetworkPolicy, 2026-06-02', 0, true, NULL, '2026-12-10 08:31:49.077126+00', '2026-12-10 08:31:49.077126+00'),
	('2ce5aa03-4268-4b3a-989d-f79b7e4175e2', 'k8s_rbac', 'Kubernetes RBAC', 'cloud_security', 'curated', 'seed-060 K8s RBAC/NetworkPolicy, 2026-06-02', 0, true, NULL, '2026-12-10 08:31:49.077126+00', '2026-12-10 08:31:49.077126+00'),
	('01f9467c-f532-4baf-9514-f961ee204618', 'openai', 'OpenAI', 'ai_platform', 'curated', 'transfer-seed', 0, true, NULL, '2026-12-10 08:31:49.093664+00', '2026-12-10 08:31:49.093664+00'),
	('893ae7fd-82a1-4f14-a88d-c18e9073fa12', 'chatgpt', 'ChatGPT', 'ai_platform', 'curated', 'transfer-seed', 0, true, NULL, '2026-12-10 08:31:49.093664+00', '2026-12-10 08:31:49.093664+00'),
	('ae380160-935e-43ae-8135-c078338a6c6e', 'codex', 'OpenAI Codex', 'ai_platform', 'curated', 'transfer-seed', 0, true, NULL, '2026-12-10 08:31:49.093664+00', '2026-12-10 08:31:49.093664+00'),
	('707a2445-9e0a-4931-9d02-d01608dc5c3a', 'openai_gpt', 'GPT', 'ai_platform', 'curated', 'transfer-seed', 0, true, NULL, '2026-12-10 08:31:49.093664+00', '2026-12-10 08:31:49.093664+00'),
	('0d82cf7b-0c2d-44d3-80f8-4f021e83bde3', 'amazon_titan', 'Amazon Titan', 'ai_platform', 'curated', 'transfer-seed', 0, true, NULL, '2026-12-10 08:31:49.093664+00', '2026-12-10 08:31:49.093664+00'),
	('96c260b2-ecd8-4690-af73-736eddf85a9f', 'claude_code', 'Claude Code', 'ai_platform', 'curated', 'transfer-seed', 0, true, NULL, '2026-12-10 08:31:49.093664+00', '2026-12-10 08:31:49.093664+00'),
	('8663cfc2-ad1e-4140-a54c-64eacab34545', 'aws', 'Amazon Web Services', 'cloud_compute', 'curated', 'transfer-seed', 0, true, NULL, '2026-12-10 08:31:49.093664+00', '2026-12-10 08:31:49.093664+00'),
	('90af3a2d-7623-4832-95df-40491f614f61', 'self_hosted_kubernetes', 'Self-hosted Kubernetes', 'orchestration', 'curated', 'k8s-succession-seed', 0, true, NULL, '2026-12-10 08:31:49.095059+00', '2026-12-10 08:31:49.095059+00'),
	('64f877f9-8219-48b3-ad50-fab61077bd11', 'kubeadm', 'kubeadm', 'orchestration', 'curated', 'k8s-succession-seed', 0, true, NULL, '2026-12-10 08:31:49.095059+00', '2026-12-10 08:31:49.095059+00'),
	('55878d5e-6111-4f1e-b5ee-208c47437596', 'gke', 'Google Kubernetes Engine (GKE)', 'orchestration', 'curated', 'jd_transfer_seed', 80, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('65ad88f5-4828-448a-9592-bb9524425990', 'aks', 'Azure Kubernetes Service (AKS)', 'orchestration', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('a5e84a6d-43eb-4c54-b295-7ad9d7cc49a6', 'vertex_ai', 'Vertex AI', 'ai_platform', 'curated', 'jd_transfer_seed', 80, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('78756163-8e83-497a-be1d-c8a76851eedf', 'gemini', 'Google Gemini', 'ai_platform', 'curated', 'jd_transfer_seed', 80, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('beaee165-bc42-4211-93be-56a0388337de', 'azure_openai', 'Azure OpenAI Service', 'ai_platform', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('dffcefed-feaa-47e5-919e-46bb90ca6864', 'pinecone', 'Pinecone', 'database_vector', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('300e9608-6370-4d02-a794-36a52567073c', 'weaviate', 'Weaviate', 'database_vector', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('6cbbae2f-b83d-427e-9470-ed0b04994044', 'qdrant', 'Qdrant', 'database_vector', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('fddb360e-e805-44d2-98c6-396597fb8d10', 'jenkins', 'Jenkins', 'ci_cd', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('334566d1-50a4-4897-a988-7a7dc6ddc72c', 'gitlab_ci', 'GitLab CI', 'ci_cd', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'circleci', 'CircleCI', 'ci_cd', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', 'pulumi', 'Pulumi', 'iac', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('a338f492-2184-4ee2-8f14-82cec66553ce', 'kafka', 'Apache Kafka', 'message_broker', 'curated', 'jd_transfer_seed', 80, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('323c1d23-42ed-43f2-80e3-c91b5558e03d', 'rabbitmq', 'RabbitMQ', 'message_broker', 'curated', 'jd_transfer_seed', 60, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('68236a3e-52ee-4af4-b174-66d5d5f40044', 'datadog', 'Datadog', 'observability', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('4ba07d60-3b87-4b64-b400-e60740c9eee7', 'new_relic', 'New Relic', 'observability', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('f904ecc3-c0ed-458b-afcd-2651260e163d', 'langgraph', 'LangGraph', 'ai_platform', 'curated', 'jd_transfer_seed', 60, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('1dd14194-74d7-40e3-bca9-128f0dd45f8c', 'crewai', 'CrewAI', 'ai_platform', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('f7ba7e4b-3faf-4fae-b8d8-020ab1ae8b0f', 'llamaindex', 'LlamaIndex', 'ai_platform', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.139873+00', '2026-12-10 08:31:49.139873+00'),
	('4b89f494-4d40-4c88-b7b8-f6f57113c280', 'podman', 'Podman', 'container_runtime', 'curated', 'jd_transfer_seed', 50, true, NULL, '2026-12-10 08:31:49.141838+00', '2026-12-10 08:31:49.141838+00'),
	('b5021bed-bff7-477e-8916-7a93a18043b3', 'docker_swarm', 'Docker Swarm', 'orchestration', 'curated', 'jd_transfer_seed', 40, true, NULL, '2026-12-10 08:31:49.141838+00', '2026-12-10 08:31:49.141838+00'),
	('93e6cc3d-91d7-4de6-b054-a224f7573400', 'docker_compose', 'Docker Compose', 'container_runtime', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.141838+00', '2026-12-10 08:31:49.141838+00'),
	('af1b5a4a-8e9d-4b1a-87c2-b8de8215dc8e', 'php', 'PHP', 'language', 'curated', 'jd_transfer_seed', 70, true, NULL, '2026-12-10 08:31:49.141838+00', '2026-12-10 08:31:49.141838+00'),
	('6c46b0e8-9d89-49ea-9937-901a6bf3fcb5', 'hack', 'Hack', 'language', 'curated', 'jd_transfer_seed', 30, true, NULL, '2026-12-10 08:31:49.141838+00', '2026-12-10 08:31:49.141838+00'),
	('0fd17e75-5d29-4592-b2fd-bd87208322fe', 'azure', 'Microsoft Azure', 'cloud_compute', 'curated', 'transfer_class_seed', 80, true, NULL, '2026-12-10 08:31:49.145167+00', '2026-12-10 08:31:49.145167+00'),
	('d9b9bb3c-8865-4b3c-a5e6-b2458afcf207', 'gcp', 'Google Cloud Platform', 'cloud_compute', 'curated', 'transfer_class_seed', 70, true, NULL, '2026-12-10 08:31:49.145167+00', '2026-12-10 08:31:49.145167+00'),
	('ec16feec-69d8-4331-83cc-668a5da2880d', 'mongodb', 'MongoDB', 'database_nosql', 'curated', 'transfer_class_seed', 80, true, NULL, '2026-12-10 08:31:49.145167+00', '2026-12-10 08:31:49.145167+00'),
	('34046de5-991f-438d-bc73-a6a1d00fce15', 'documentdb', 'Amazon DocumentDB', 'database_nosql', 'curated', 'transfer_class_seed', 40, true, NULL, '2026-12-10 08:31:49.145167+00', '2026-12-10 08:31:49.145167+00'),
	('cd03e172-ceef-4fb5-8afe-bb305fefda00', 'vault', 'HashiCorp Vault', 'cloud_security', 'curated', 'transfer_class_seed', 60, true, NULL, '2026-12-10 08:31:49.145167+00', '2026-12-10 08:31:49.145167+00'),
	('3c2a43de-35f1-418e-b1ed-fb3c07654ac5', 'azure_key_vault', 'Azure Key Vault', 'cloud_security', 'curated', 'transfer_class_seed', 50, true, NULL, '2026-12-10 08:31:49.145167+00', '2026-12-10 08:31:49.145167+00'),
	('c9db78a8-3d89-4e3f-8046-9441edb6eb79', 'bicep', 'Bicep', 'iac', 'curated', 'transfer_class_seed', 40, true, NULL, '2026-12-10 08:31:49.145167+00', '2026-12-10 08:31:49.145167+00');


--
-- Data for Name: ontology_import_sources; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ontology_resolution_gap; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ontology_review_queue; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: ontology_skipped_imports; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: pending_subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: pipeline_runs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: plan_events; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: prep_scaffolds; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.prep_scaffolds (id, kind, title, structure, source, as_of) VALUES
	('star', 'story_scaffold', 'STAR', '{"steps": [{"key": "situation", "label": "Situation", "prompt": "Set the context and constraints."}, {"key": "task", "label": "Task", "prompt": "Your specific responsibility or goal."}, {"key": "action", "label": "Action", "prompt": "What YOU did — concrete, first-person."}, {"key": "result", "label": "Result", "prompt": "Measurable outcome and what you learned."}]}', 'STAR method (widely documented behavioural framework)', '2026-06-01'),
	('car', 'story_scaffold', 'CAR', '{"steps": [{"key": "context", "label": "Context", "prompt": "Situation and challenge together."}, {"key": "action", "label": "Action", "prompt": "What YOU did."}, {"key": "result", "label": "Result", "prompt": "Outcome and impact."}]}', 'CAR method (behavioural framework variant)', '2026-06-01'),
	('sar', 'story_scaffold', 'SAR', '{"steps": [{"key": "situation", "label": "Situation", "prompt": "Context and problem."}, {"key": "action", "label": "Action", "prompt": "What YOU did."}, {"key": "result", "label": "Result", "prompt": "Outcome."}]}', 'SAR method (behavioural framework variant)', '2026-06-01'),
	('gap-adjacent-pivot', 'gap_handling', 'Acknowledge gap, pivot to adjacent strength', '{"trigger": "red_evidence_for_topic", "template": "I have not used {missing} in production, but I have used {adjacent} which solves the same class of problem — {adjacent_evidence}. Here is how I''d ramp on {missing}: {ramp_plan}."}', 'UI spec "Be honest" guidance (gap-handling)', '2026-06-01'),
	('gap-recent-learning', 'gap_handling', 'Frame a gap as recent, deliberate learning', '{"trigger": "amber_evidence_for_topic", "template": "I''ve been deliberately ramping on {topic} recently — {recent_evidence}. I''m not claiming deep production scars yet, but here''s my current working understanding: {grounded_summary}."}', 'UI spec "Be honest" guidance (gap-handling)', '2026-06-01'),
	('gap-dsa-adjacent', 'gap_handling', 'Bridge a DSA gap to a production pattern', '{"trigger": "dsa_topic_no_practice", "template": "I have not drilled {topic} on LeetCode recently, but I have applied the underlying idea in production — {adjacent} in {project}. For an interview I would revisit {topic} on {practice_pointer}; here is how I would reason about it: {approach}."}', 'UI-spec DSA honesty guidance', '2026-06-01'),
	('gap-dsa-practice', 'gap_handling', 'Acknowledge a DSA gap + commit to practice', '{"trigger": "dsa_topic_no_evidence", "template": "That topic ({topic}) is likely on this round and I have not practiced it recently. I would allocate focused prep on {practice_pointer} before the interview rather than wing it."}', 'UI-spec DSA honesty guidance', '2026-06-01'),
	('incident-response', 'story_scaffold', 'Incident response', '{"steps": [{"key": "detection", "label": "Detection", "prompt": "How was the incident noticed (alert, user report, metric)?"}, {"key": "diagnosis", "label": "Diagnosis", "prompt": "How did you form and narrow hypotheses to isolate the cause?"}, {"key": "mitigation", "label": "Mitigation", "prompt": "What did YOU do to stop the bleeding, and why that first?"}, {"key": "root_cause", "label": "Root cause", "prompt": "What was the underlying cause (not just the symptom)?"}, {"key": "prevention", "label": "Prevention", "prompt": "What changed afterwards so it cannot recur?"}]}', 'STAR-style incident/postmortem narrative structure (SRE interview convention)', '2026-06-02'),
	('system-migration', 'story_scaffold', 'System migration', '{"steps": [{"key": "motivation", "label": "Motivation", "prompt": "Why migrate — what constraint or risk forced it?"}, {"key": "approach", "label": "Approach & rollback", "prompt": "Your strategy and the rollback/safety plan."}, {"key": "cutover", "label": "Cutover", "prompt": "How you moved traffic/data with minimal disruption."}, {"key": "validation", "label": "Validation", "prompt": "How you proved correctness/parity after."}, {"key": "outcome", "label": "Outcome", "prompt": "Measurable result and what you would change."}]}', 'STAR-style migration narrative structure', '2026-06-02'),
	('cost-optimization', 'story_scaffold', 'Cost optimization', '{"steps": [{"key": "baseline", "label": "Baseline", "prompt": "What was the cost and how did you measure it?"}, {"key": "hypothesis", "label": "Hypothesis", "prompt": "What did you believe was driving the cost?"}, {"key": "change", "label": "Change", "prompt": "The concrete change YOU made."}, {"key": "measured", "label": "Before/after", "prompt": "The measured before/after impact (numbers)."}, {"key": "tradeoff", "label": "Tradeoff", "prompt": "What you traded off and why it was acceptable."}]}', 'STAR-style cost/FinOps narrative structure', '2026-06-02'),
	('ai-eval-building', 'story_scaffold', 'AI eval-building', '{"steps": [{"key": "problem", "label": "Quality problem", "prompt": "What output-quality problem prompted building evals?"}, {"key": "eval_design", "label": "Eval design", "prompt": "Your golden set / rubric / metric and why."}, {"key": "baseline", "label": "Baseline", "prompt": "What the baseline scored before changes."}, {"key": "iteration", "label": "Iteration", "prompt": "How evals drove your prompt/model/RAG changes."}, {"key": "regression", "label": "Regression guard", "prompt": "How the evals now prevent regressions."}]}', 'STAR-style AI eval/quality narrative structure', '2026-06-02'),
	('reliability-scaling', 'story_scaffold', 'Reliability & scaling', '{"steps": [{"key": "target", "label": "SLO/target", "prompt": "The reliability or scale target you owned."}, {"key": "bottleneck", "label": "Bottleneck", "prompt": "How you found the limiting factor."}, {"key": "change", "label": "Change", "prompt": "The concrete change YOU made."}, {"key": "impact", "label": "Load/impact", "prompt": "The measured impact under real load."}, {"key": "next", "label": "Next step", "prompt": "What you would do next or differently."}]}', 'STAR-style reliability/scaling narrative structure', '2026-06-02');


--
-- Data for Name: project_archetypes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_archetypes (id, name, description, classification_signals, expected_sections, expected_artifacts, pillar_weights) VALUES
	('production_saas', 'Production SaaS Application', 'A deployed software-as-a-service product, typically multi-component, with real users and operational concerns.', '{"negative": ["notebook_heavy", "has_single_script_entry"], "positive": ["has_env_example", "has_compose", "has_monitoring_config", "has_live_url_in_readme", "has_ci"], "required_any": ["has_deployment_workflow", "has_iac", "has_dockerfile", "has_compose"]}', '["hero", "getting_started", "architecture", "deployment", "design_decisions"]', '["readme_demo_link", "production_deployment_evidence", "architecture_diagram"]', '{"readability": 0.2, "authenticity": 0.2, "system_thinking": 0.25, "stage_calibration": 0.1, "production_reality": 0.25}'),
	('open_source_library', 'Open-Source Library', 'A published package consumed by other projects as an API/SDK.', '{"negative": ["has_deployment_workflow", "has_iac"], "positive": ["has_license", "has_changelog", "has_examples_dir", "has_api_docs"], "required_any": ["has_package_publish_config", "has_pyproject_publish"]}', '["hero", "installation", "usage", "api_reference", "contributing", "changelog"]', '["readme_install_block", "license_file", "changelog_file"]', '{"readability": 0.3, "authenticity": 0.2, "system_thinking": 0.2, "stage_calibration": 0.15, "production_reality": 0.15}'),
	('internal_tool', 'Internal Tool or Script', 'Utility, CLI, or script used by the author or a small team. Often un-deployed; depth lives in the operational knowledge around it.', '{"negative": ["has_iac", "has_deployment_workflow", "has_package_publish_config", "has_compose", "has_dockerfile", "has_workspaces_field", "has_notebooks"], "positive": ["has_makefile", "has_env_example"], "required_any": ["has_single_script_entry"]}', '["hero", "usage", "examples"]', '["readme_demo_block"]', '{"readability": 0.25, "authenticity": 0.25, "system_thinking": 0.15, "stage_calibration": 0.25, "production_reality": 0.1}'),
	('ml_research', 'ML / Data Research', 'Notebook-heavy or experiment-driven data science / ML codebase. Depth lives in methodology, datasets, and reproducibility.', '{"negative": ["has_iac"], "positive": ["has_data_dir", "has_experiments_dir", "has_models_dir"], "required_any": ["has_notebooks", "has_requirements_with_ml_deps"]}', '["hero", "data", "methodology", "results", "reproducibility"]', '["readme_results_block", "notebook_index"]', '{"readability": 0.25, "authenticity": 0.25, "system_thinking": 0.2, "stage_calibration": 0.15, "production_reality": 0.15}'),
	('devops_infra', 'DevOps / Infrastructure Repository', 'Repository whose primary artifact is infrastructure-as-code, Kubernetes manifests, or CI/CD configuration.', '{"negative": [], "positive": ["has_helm_chart", "has_argocd_apps", "has_monitoring_config"], "required_any": ["has_iac", "has_k8s_manifests"]}', '["hero", "architecture", "deployment", "operational_practices", "runbook"]', '["architecture_diagram", "runbook", "rfc_documents"]', '{"readability": 0.2, "authenticity": 0.15, "system_thinking": 0.3, "stage_calibration": 0.1, "production_reality": 0.25}'),
	('monorepo', 'Monorepo', 'Multi-package workspace (yarn / pnpm / nx / turborepo / bazel), regardless of whether components are deployed.', '{"negative": ["has_single_script_entry"], "positive": ["has_multi_package_src", "has_iac"], "required_any": ["has_workspaces_field", "has_nx_json", "has_turbo_json", "has_pnpm_workspace"]}', '["hero", "architecture", "packages_overview", "contributing"]', '["architecture_diagram", "package_map"]', '{"readability": 0.25, "authenticity": 0.15, "system_thinking": 0.3, "stage_calibration": 0.1, "production_reality": 0.2}'),
	('cli_tool', 'Published CLI Tool', 'Command-line tool with a published binary or npm/pip entry point.', '{"negative": ["has_iac"], "positive": ["has_package_publish_config", "has_man_page"], "required_any": ["has_bin_field", "has_console_scripts"]}', '["hero", "installation", "usage", "commands_reference"]', '["readme_install_block", "asciinema_or_screencast"]', '{"readability": 0.3, "authenticity": 0.2, "system_thinking": 0.2, "stage_calibration": 0.15, "production_reality": 0.15}'),
	('mobile_app', 'Mobile App', 'iOS / Android / React Native / Flutter mobile application.', '{"negative": [], "positive": ["has_screenshots_dir", "has_app_store_link"], "required_any": ["has_ios_dir", "has_android_dir", "has_root_android_app", "has_root_ios_app", "has_xamarin_mobile", "has_react_native", "has_flutter_pubspec", "has_expo_config"]}', '["hero", "screenshots", "architecture", "build_and_run"]', '["readme_screenshot", "store_link"]', '{"readability": 0.3, "authenticity": 0.2, "system_thinking": 0.2, "stage_calibration": 0.1, "production_reality": 0.2}'),
	('static_site', 'Static Site / Docs / Blog', 'Static site, documentation site, marketing page, or blog generator.', '{"negative": ["has_iac"], "positive": ["has_content_dir", "has_deployment_workflow"], "required_any": ["has_static_site_config", "has_docs_site_config"]}', '["hero", "getting_started", "structure"]', '["readme_demo_link"]', '{"readability": 0.35, "authenticity": 0.2, "system_thinking": 0.15, "stage_calibration": 0.1, "production_reality": 0.2}');


--
-- Data for Name: projects; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_architecture; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_challenges; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_components; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_decisions; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_depth_markers; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_highlights; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repositories; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_repositories; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_resume_bullets; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_stack_items; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_stage_overlays; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.project_stage_overlays (archetype_id, stage, priority_sections, priority_artifacts, deemphasized_sections, required_pillars, stage_suggestions) VALUES
	('production_saas', 'junior', '["hero", "getting_started", "architecture", "deployment", "ai_usage", "learning_journey"]', '["readme_demo_link", "production_deployment_evidence"]', '["design_decisions"]', '["authenticity", "production_reality"]', '[{"id": "ai_transparency_section", "title": "Add an AI Usage section to your README", "effort": 0.2, "impact": 0.8, "pillar": "authenticity", "trigger": "ai_fingerprints_detected_or_recent", "description": "In 2026, transparent AI usage is more credible than denied AI usage. Document which parts used AI, what you overrode, what you verified."}, {"id": "deployment_proof", "title": "Make your deployment proof visible in the README", "effort": 0.15, "impact": 0.9, "pillar": "production_reality", "trigger": "has_deployment_evidence_not_in_readme", "description": "Live URL + uptime + ''how it''s deployed'' beats three tutorial-shaped projects on a junior resume."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('production_saas', 'mid', '["hero", "architecture", "deployment", "design_decisions", "testing"]', '["architecture_diagram", "adrs"]', '[]', '["system_thinking", "production_reality"]', '[{"id": "architecture_diagram_missing", "title": "Add a system architecture diagram", "effort": 0.3, "impact": 0.85, "pillar": "system_thinking", "trigger": "no_architecture_diagram", "description": "Mid-level engineers are evaluated on systems thinking. A diagram converts invisible work into a 5-second visual signal."}, {"id": "adr_starter", "title": "Document 2-3 architectural decisions as ADRs", "effort": 0.4, "impact": 0.75, "pillar": "system_thinking", "trigger": "significant_architectural_choices_detected_and_no_adrs", "description": "Detected significant technology choices. Document why you chose them over alternatives."}]'),
	('production_saas', 'senior', '["architecture", "design_decisions", "deployment", "operational_practices", "postmortems_or_incidents"]', '["adrs", "runbook", "rfc_documents"]', '[]', '["system_thinking", "production_reality"]', '[{"id": "adr_backfill", "title": "Document your architectural decisions retroactively", "effort": 0.5, "impact": 0.95, "pillar": "system_thinking", "trigger": "significant_architectural_choices_detected_and_no_adrs", "description": "Code shows X, Y, Z choices. Senior interviews probe the reasoning behind these. Make it visible now."}, {"id": "postmortem_invitation", "title": "Surface a debugging or incident story", "effort": 0.4, "impact": 0.85, "pillar": "production_reality", "trigger": "has_bug_fix_or_revert_commits", "description": "Senior engineers are evaluated on failure handling. A postmortem or lessons-learned section signals operational maturity."}]'),
	('production_saas', 'staff', '["architecture", "design_decisions", "cross_system_reasoning", "operational_practices"]', '["rfc_documents", "adrs", "runbook"]', '[]', '["system_thinking"]', '[{"id": "cross_system_rfc", "title": "Add an RFC linking this repo to broader system context", "effort": 0.6, "impact": 0.9, "pillar": "system_thinking", "trigger": "any", "description": "Staff+ evaluation hinges on multi-system reasoning and organizational impact. Show how this component fits a larger picture."}]'),
	('open_source_library', 'junior', '["hero", "installation", "usage", "learning_journey", "ai_usage"]', '["readme_install_block", "license_file"]', '[]', '["readability", "authenticity"]', '[{"id": "ai_transparency_section", "title": "Add an AI Usage section to your README", "effort": 0.2, "impact": 0.8, "pillar": "authenticity", "trigger": "ai_fingerprints_detected_or_recent", "description": "For junior-targeting library work, transparent AI use beats invisible AI use. Document what you used AI for, what you overrode."}, {"id": "add_usage_example", "title": "Add a minimal Usage example above the fold", "effort": 0.2, "impact": 0.85, "pillar": "readability", "trigger": "no_usage_block", "description": "Library adoption decisions are made in 30 seconds. The smallest runnable example is the conversion event."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('open_source_library', 'mid', '["hero", "installation", "usage", "api_reference", "contributing"]', '["readme_install_block", "license_file", "changelog_file"]', '[]', '["readability", "authenticity"]', '[{"id": "add_usage_example", "title": "Add a runnable Usage example above the fold", "effort": 0.2, "impact": 0.85, "pillar": "readability", "trigger": "no_usage_block", "description": "Library consumers decide adoption from the first code block. Make the smallest useful example the first thing they see."}, {"id": "add_changelog", "title": "Add a CHANGELOG.md", "effort": 0.15, "impact": 0.5, "pillar": "readability", "trigger": "no_changelog", "description": "Library maturity is signaled by a CHANGELOG. Even a thin one beats none."}]'),
	('open_source_library', 'senior', '["hero", "installation", "usage", "api_reference", "design_decisions", "contributing"]', '["adrs", "changelog_file", "semver_release_history"]', '[]', '["system_thinking", "readability"]', '[{"id": "adr_design_choices", "title": "Document the library''s design decisions as ADRs", "effort": 0.5, "impact": 0.9, "pillar": "system_thinking", "trigger": "any", "description": "Senior-library evaluation hinges on API design judgment, not LOC. ADRs (sync vs. async API, error model, dependency choices) carry the signal."}, {"id": "contributing_quality", "title": "Add a high-quality CONTRIBUTING.md", "effort": 0.3, "impact": 0.6, "pillar": "readability", "trigger": "any", "description": "Mature library senior signal: external contributors can land changes without DMing the author. Document the workflow."}]'),
	('open_source_library', 'staff', '["hero", "design_decisions", "governance", "ecosystem"]', '["adrs", "rfc_documents", "governance_doc"]', '[]', '["system_thinking"]', '[{"id": "governance_model", "title": "Document the library''s governance model", "effort": 0.6, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Staff-level OSS signal: how decisions get made, how breaking changes are deliberated, how maintainers join. Required for credible cross-org adoption."}]'),
	('internal_tool', 'junior', '["hero", "usage", "ai_usage", "learning_journey"]', '["readme_demo_block"]', '[]', '["authenticity", "readability"]', '[{"id": "explain_problem", "title": "Open the README with the problem this tool solves", "effort": 0.1, "impact": 0.85, "pillar": "readability", "trigger": "any", "description": "Internal-tool repos with no \"why\" read as homework. One sentence framing the problem flips it."}, {"id": "ai_transparency_section", "title": "Add an AI Usage note (one paragraph)", "effort": 0.15, "impact": 0.7, "pillar": "authenticity", "trigger": "ai_fingerprints_detected_or_recent", "description": "Even one paragraph beats silence in 2026."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('internal_tool', 'mid', '["hero", "usage", "examples"]', '["readme_demo_block"]', '[]', '["readability", "authenticity"]', '[{"id": "clarify_purpose", "title": "Add a one-line ''what + who-for'' to the README hero", "effort": 0.1, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Internal tools often have invisible purpose to outsiders. One line converts the repo from \"some script\" to \"solves X for Y\"."}]'),
	('internal_tool', 'senior', '["hero", "usage", "design_decisions", "operational_practices"]', '["adrs", "runbook"]', '[]', '["system_thinking"]', '[{"id": "tool_design_rationale", "title": "Document why this exists vs. existing tools", "effort": 0.3, "impact": 0.8, "pillar": "system_thinking", "trigger": "any", "description": "Senior internal-tool signal: \"build vs. buy vs. use what''s there\" reasoning. The decision is the artifact."}]'),
	('internal_tool', 'staff', '["hero", "design_decisions", "organizational_context"]', '["rfc_documents", "adrs"]', '[]', '["system_thinking"]', '[{"id": "organizational_context", "title": "Frame the tool in organizational context", "effort": 0.4, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Staff signal: who else uses this, what it replaced, what it unlocked. The story is the work; the code is the proof."}]'),
	('ml_research', 'junior', '["hero", "data", "methodology", "results", "reproducibility", "ai_usage"]', '["notebook_index", "readme_results_block"]', '[]', '["authenticity", "readability"]', '[{"id": "add_results_block", "title": "Add a one-table or one-chart Results block to the README", "effort": 0.3, "impact": 0.9, "pillar": "readability", "trigger": "any", "description": "ML repos without results read as coursework. One headline metric makes the work legible."}, {"id": "ai_transparency_section", "title": "Add an AI Usage section", "effort": 0.2, "impact": 0.7, "pillar": "authenticity", "trigger": "ai_fingerprints_detected_or_recent", "description": "For ML work in 2026, AI-tool disclosure (Copilot, code-gen, doc-gen) is a credibility signal."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('ml_research', 'mid', '["hero", "data", "methodology", "results", "reproducibility"]', '["readme_results_block", "notebook_index"]', '[]', '["authenticity", "readability"]', '[{"id": "add_results_block", "title": "Add a Results block (one table or chart) to the README", "effort": 0.3, "impact": 0.9, "pillar": "readability", "trigger": "any", "description": "ML repos without a results summary look like coursework. A single table or chart above the fold converts the repo into a paper-style artifact."}, {"id": "reproducibility_steps", "title": "Document reproducibility (env + commands + seed)", "effort": 0.3, "impact": 0.85, "pillar": "production_reality", "trigger": "any", "description": "Reviewers cannot trust results they cannot rerun. A 5-line repro block is the highest-leverage credibility signal for ML repos."}]'),
	('ml_research', 'senior', '["hero", "methodology", "results", "design_decisions", "reproducibility", "limitations"]', '["adrs", "model_card", "dataset_card"]', '[]', '["system_thinking", "production_reality"]', '[{"id": "model_card", "title": "Add a model card (architecture, training data, intended use, limitations)", "effort": 0.5, "impact": 0.9, "pillar": "system_thinking", "trigger": "any", "description": "Senior ML signal: you''ve thought about misuse, bias, edge cases. Model card is the canonical artifact."}, {"id": "experiment_tracking", "title": "Surface experiment tracking (W&B / MLflow / sacred)", "effort": 0.4, "impact": 0.75, "pillar": "production_reality", "trigger": "any", "description": "Reproducibility at senior level means runs, configs, and metrics are queryable, not buried in notebooks."}]'),
	('ml_research', 'staff', '["hero", "methodology", "ecosystem_impact", "design_decisions", "limitations"]', '["rfc_documents", "model_card"]', '[]', '["system_thinking"]', '[{"id": "ecosystem_impact", "title": "Frame the work in research/industry ecosystem context", "effort": 0.5, "impact": 0.9, "pillar": "system_thinking", "trigger": "any", "description": "Staff ML signal: where this fits in existing literature / production systems, what it changes, what''s still open."}]'),
	('devops_infra', 'junior', '["hero", "getting_started", "deployment", "ai_usage"]', '["readme_demo_block", "runbook"]', '[]', '["production_reality", "readability"]', '[{"id": "what_does_this_run", "title": "Open with what this infra runs and where", "effort": 0.1, "impact": 0.85, "pillar": "readability", "trigger": "any", "description": "Infra repos without context look like config dumps. One sentence (\"runs the Y service on EKS in eu-west-1\") fixes it."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('devops_infra', 'mid', '["hero", "architecture", "deployment", "operational_practices", "runbook"]', '["architecture_diagram", "runbook"]', '[]', '["system_thinking", "production_reality"]', '[{"id": "ops_runbook", "title": "Add an operational runbook", "effort": 0.4, "impact": 0.9, "pillar": "production_reality", "trigger": "no_runbook", "description": "Infra repos without a runbook read as code dumps. A short runbook (deploy, rollback, common failure modes) is the difference between \"I write Helm\" and \"I operate Helm in production\"."}]'),
	('devops_infra', 'senior', '["hero", "architecture", "deployment", "operational_practices", "runbook", "postmortems_or_incidents"]', '["architecture_diagram", "runbook", "adrs", "rfc_documents"]', '[]', '["system_thinking", "production_reality"]', '[{"id": "ops_runbook", "title": "Add an operational runbook (deploy, rollback, common failure modes)", "effort": 0.4, "impact": 0.95, "pillar": "production_reality", "trigger": "no_runbook", "description": "Senior infra hires write runbooks. Their absence reads as \"writes Helm, doesn''t operate Helm\"."}, {"id": "failure_mode_doc", "title": "Document at least one real incident or near-miss", "effort": 0.4, "impact": 0.8, "pillar": "production_reality", "trigger": "any", "description": "Senior signal: you''ve been on-call for this thing and survived. One postmortem beats a perfect README."}]'),
	('devops_infra', 'staff', '["hero", "architecture", "cross_system_reasoning", "design_decisions", "operational_practices"]', '["rfc_documents", "adrs", "runbook"]', '[]', '["system_thinking"]', '[{"id": "platform_thesis", "title": "Add a ''platform thesis'' — what this platform is for and what it explicitly is not", "effort": 0.5, "impact": 0.9, "pillar": "system_thinking", "trigger": "any", "description": "Staff infra signal: scope discipline. What this enables, what it refuses to do, and why. Prevents the platform from becoming a kitchen-sink."}]'),
	('monorepo', 'junior', '["hero", "packages_overview", "getting_started", "ai_usage"]', '["package_map"]', '[]', '["readability", "authenticity"]', '[{"id": "packages_map", "title": "Add a ''Packages'' table (one line per workspace)", "effort": 0.2, "impact": 0.9, "pillar": "readability", "trigger": "any", "description": "Monorepos read as mazes without a map. One line per package converts opacity into navigation."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('monorepo', 'mid', '["hero", "architecture", "packages_overview", "contributing"]', '["architecture_diagram", "package_map"]', '[]', '["system_thinking", "readability"]', '[{"id": "packages_map", "title": "Add a ''Packages'' section listing each workspace + purpose", "effort": 0.2, "impact": 0.85, "pillar": "readability", "trigger": "any", "description": "Monorepos look opaque without a package map. One line per workspace converts the repo from a maze into a system."}]'),
	('monorepo', 'senior', '["hero", "architecture", "packages_overview", "design_decisions", "build_tooling"]', '["architecture_diagram", "adrs", "package_map"]', '[]', '["system_thinking", "production_reality"]', '[{"id": "monorepo_rationale", "title": "Document why monorepo over polyrepo (one ADR)", "effort": 0.3, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Senior signal: every monorepo is a decision. State the constraint (shared deps, atomic refactors, build caching) and the trade."}]'),
	('monorepo', 'staff', '["hero", "architecture", "build_tooling", "cross_system_reasoning", "design_decisions"]', '["rfc_documents", "adrs"]', '[]', '["system_thinking"]', '[{"id": "build_perf_story", "title": "Document build/CI perf story (cache hit rate, cold vs. warm, hermeticity)", "effort": 0.5, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Staff monorepo signal: you''ve measured and optimized the dev-loop tax this shape imposes. Numbers beat narrative."}]'),
	('cli_tool', 'junior', '["hero", "installation", "usage", "ai_usage"]', '["readme_install_block", "asciinema_or_screencast"]', '[]', '["readability", "authenticity"]', '[{"id": "add_demo_recording", "title": "Add an asciinema or GIF demo above the fold", "effort": 0.25, "impact": 0.9, "pillar": "readability", "trigger": "no_demo_media", "description": "CLI tools are bought in 5 seconds. A recording converts more visitors than any README paragraph."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('cli_tool', 'mid', '["hero", "installation", "usage", "commands_reference"]', '["readme_install_block", "asciinema_or_screencast"]', '[]', '["readability", "authenticity"]', '[{"id": "add_demo_recording", "title": "Add an asciinema or GIF demo above the fold", "effort": 0.25, "impact": 0.9, "pillar": "readability", "trigger": "no_demo_media", "description": "CLI tools live or die on the 5-second demo. A recording is worth more than 200 lines of README text."}]'),
	('cli_tool', 'senior', '["hero", "usage", "commands_reference", "design_decisions", "contributing"]', '["adrs", "man_page"]', '[]', '["system_thinking", "readability"]', '[{"id": "ux_decisions", "title": "Document CLI UX decisions (flag taxonomy, exit codes, machine-readable output)", "effort": 0.4, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Senior CLI signal: you''ve thought about scripts piping into your tool, not just humans typing it."}]'),
	('cli_tool', 'staff', '["hero", "ecosystem", "design_decisions", "governance"]', '["rfc_documents", "adrs", "governance_doc"]', '[]', '["system_thinking"]', '[{"id": "ecosystem_strategy", "title": "Document ecosystem strategy (plugins, integrations, what this composes with)", "effort": 0.5, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Staff CLI signal: tools that endure are composable. State the extension points and the boundaries."}]'),
	('mobile_app', 'junior', '["hero", "screenshots", "build_and_run", "ai_usage"]', '["readme_screenshot", "store_link"]', '[]', '["readability", "production_reality"]', '[{"id": "screenshots_above_fold", "title": "Put 2-3 screenshots above the fold", "effort": 0.15, "impact": 0.95, "pillar": "readability", "trigger": "no_screenshots", "description": "Mobile apps without screenshots invisibilise the entire UI work. Images are the work."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('mobile_app', 'mid', '["hero", "screenshots", "architecture", "build_and_run"]', '["readme_screenshot", "store_link"]', '[]', '["readability", "production_reality"]', '[{"id": "screenshots_above_fold", "title": "Put screenshots above the fold", "effort": 0.15, "impact": 0.95, "pillar": "readability", "trigger": "no_screenshots", "description": "Mobile-app repos without screenshots underrepresent the work entirely. Even 2-3 images convert the repo from text to artifact."}]'),
	('mobile_app', 'senior', '["hero", "screenshots", "architecture", "design_decisions", "deployment", "operational_practices"]', '["architecture_diagram", "adrs", "store_link"]', '[]', '["system_thinking", "production_reality"]', '[{"id": "mobile_arch_decisions", "title": "Document state-mgmt / nav / offline-sync decisions", "effort": 0.4, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Senior mobile signal: opinionated choices on Redux-vs-Zustand, nav lib, offline strategy. The reasoning is the moat."}, {"id": "release_pipeline_doc", "title": "Document the release pipeline (TestFlight / Play internal track)", "effort": 0.3, "impact": 0.8, "pillar": "production_reality", "trigger": "any", "description": "Senior signal: you''ve shipped, not just built. Pipeline = proof."}]'),
	('mobile_app', 'staff', '["hero", "architecture", "cross_system_reasoning", "design_decisions", "operational_practices"]', '["rfc_documents", "adrs"]', '[]', '["system_thinking"]', '[{"id": "platform_strategy", "title": "Document multi-platform strategy (iOS / Android / web parity)", "effort": 0.5, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Staff mobile signal: cross-platform consistency, code-sharing strategy, feature-flag rollouts, A/B story."}]'),
	('static_site', 'junior', '["hero", "getting_started", "ai_usage"]', '["readme_demo_link"]', '[]', '["readability"]', '[{"id": "demo_link", "title": "Put the live site URL above the fold", "effort": 0.1, "impact": 0.9, "pillar": "readability", "trigger": "any", "description": "Static-site repo without a link is just markdown. The URL is the artifact."}, {"id": "learning_journey_doc", "title": "Add a ''What I Learned'' section to the README", "effort": 0.15, "impact": 0.7, "pillar": "readability", "trigger": "any", "description": "Juniors-specific signal validated in 2026 portfolio advice (DEV.to / Hashnode / r/cscareerquestions): document the problems you hit and what you''d do differently. Converts a project from \"thing I built\" into \"evidence of how I think\"."}]'),
	('static_site', 'mid', '["hero", "getting_started", "structure"]', '["readme_demo_link"]', '[]', '["readability"]', '[{"id": "demo_link", "title": "Surface the live site URL in the README hero", "effort": 0.1, "impact": 0.9, "pillar": "readability", "trigger": "any", "description": "A static-site repo without a live link is just markdown. The URL is the artifact."}]'),
	('static_site', 'senior', '["hero", "getting_started", "structure", "design_decisions", "performance"]', '["readme_demo_link", "lighthouse_scores"]', '[]', '["readability", "production_reality"]', '[{"id": "perf_story", "title": "Add a performance / Lighthouse story", "effort": 0.3, "impact": 0.8, "pillar": "production_reality", "trigger": "any", "description": "Senior frontend / static-site signal: measured, optimized, documented. Score numbers beat \"it''s fast\"."}]'),
	('static_site', 'staff', '["hero", "design_decisions", "cross_system_reasoning", "ecosystem"]', '["rfc_documents", "adrs"]', '[]', '["system_thinking"]', '[{"id": "content_system", "title": "Document the content system (CMS, MDX pipeline, i18n)", "effort": 0.5, "impact": 0.85, "pillar": "system_thinking", "trigger": "any", "description": "Staff signal: site is a platform, not a one-off. State the model that makes ongoing publishing cheap."}]');


--
-- Data for Name: project_system_tours; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: project_tags; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: prompt_invocations; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: prompt_feedback; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: rag_eval_runs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: rag_eval_results; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_commit_files; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_commit_perf; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_commits; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_contributors; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_evidence_quality; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_facts; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_file_state; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_profile; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_pull_requests; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repo_sync_state; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repository_profiles; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: repository_profile_embeddings; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: resume_import_corrections; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: resumes; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: retrieval_probe_history; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: role_ontology; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.role_ontology (id, family_key, display_name, role_class, canonical_responsibilities, vocabulary, transferable_skills, industry_notes, curation, popularity_score, is_active, source, created_at, updated_at) VALUES
	('16854bdb-d3a7-47ad-915d-032ce6c4adc4', 'software-engineer-backend', 'Backend Software Engineer', 'builder', '{"Design and build APIs and services","Model data and own database schemas","Write tested, reviewed production code","Operate services they build"}', '{API,microservices,database,"distributed systems",latency,throughput,testing,"code review",CI/CD}', '{"systems design",debugging,"data modelling","code quality",collaboration}', '', 'curated', 0, true, 'seed-072', '2026-12-10 08:31:49.089031+00', '2026-12-10 08:31:49.089031+00'),
	('d8166356-daa9-47a6-bb5f-70deb71c7827', 'software-engineer-fullstack', 'Full-Stack Software Engineer', 'builder', '{"Build user-facing features end to end","Develop frontend and backend","Ship and iterate on product"}', '{React,TypeScript,frontend,backend,API,full-stack,UX,testing}', '{"product sense","systems design",debugging,collaboration}', '', 'curated', 0, true, 'seed-072', '2026-12-10 08:31:49.089031+00', '2026-12-10 08:31:49.089031+00'),
	('bf8fcc2e-66e5-451b-a110-2018549d9534', 'sre', 'Site Reliability Engineer', 'ops', '{"Own service reliability and SLOs","Run on-call and incident response","Reduce toil through automation","Track DORA/MTTR and drive postmortems"}', '{SLO,SLI,"error budget",on-call,incident,MTTR,DORA,reliability,observability,runbook}', '{"incident response",automation,"systems thinking","calm under pressure"}', '', 'curated', 0, true, 'seed-072', '2026-12-10 08:31:49.089031+00', '2026-12-10 08:31:49.089031+00'),
	('4f7e7fc1-da36-4c6a-8cbc-864855130c9d', 'platform-infra', 'Platform / Infrastructure Engineer', 'builder', '{"Build internal platforms and IaC","Own cloud infrastructure and golden paths","Enable other engineers via self-service"}', '{IaC,Terraform,CDK,Kubernetes,platform,"golden path",self-service,cloud}', '{"systems design",automation,"developer experience",documentation}', '', 'curated', 0, true, 'seed-072', '2026-12-10 08:31:49.089031+00', '2026-12-10 08:31:49.089031+00'),
	('b24b5856-d304-48ab-ad27-25fcdf972eb7', 'qa-engineering', 'Quality Assurance / Quality Engineering', 'hybrid', '{"Define and run test strategy and quality gates","Build monitoring and quality dashboards","Partner cross-functionally with product, engineering, and go-to-market to find process bottlenecks","Standardise operational procedures"}', '{"test strategy","quality gates",monitoring,dashboards,cross-functional,"process standardisation",reliability}', '{"attention to detail","process design","cross-functional partnership","data analysis"}', '', 'curated', 0, true, 'seed-072', '2026-12-10 08:31:49.089031+00', '2026-12-10 08:31:49.089031+00'),
	('66609940-0e4b-4951-bdcf-ae1c5aba417d', 'technical-support', 'Technical Support / Customer Engineering', 'customer_facing', '{"Triage case queues to SLA and response-time targets","Participate in on-call rotations","Manage customer relationships and account health","Educate and enable customers on the platform","Drive and coordinate escalations","Partner cross-functionally with product, engineering, and go-to-market"}', '{SLA,"response time",on-call,queue,ticket,escalation,"customer success",enablement,onboarding,churn,subscription,"account health","SaaS support","customer education"}', '{"customer empathy","incident triage","technical communication","stakeholder management","root-cause analysis",documentation}', '', 'curated', 0, true, 'seed-072', '2026-12-10 08:31:49.089031+00', '2026-12-10 08:31:49.089031+00'),
	('f0f86b70-334c-41ed-a6f1-11ca420595e0', 'product-management', 'Product Manager', 'hybrid', '{"Define product strategy and roadmap","Prioritise based on user + business value","Coordinate engineering, design, and GTM","Measure outcomes with metrics"}', '{roadmap,prioritisation,"user research",metrics,stakeholder,OKRs,discovery,go-to-market}', '{prioritisation,communication,"data-driven decisions","cross-functional leadership"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('a67ad6f4-26a7-4133-85a7-4a633581f58d', 'data-science', 'Data Scientist', 'builder', '{"Frame business problems as data problems","Build models and run experiments","Communicate insights to stakeholders"}', '{statistics,"machine learning",experimentation,"A/B testing",Python,SQL,modelling,inference}', '{"analytical thinking",experimentation,communication,"statistical rigour"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('9ac53038-448c-4233-a16f-118db45f0598', 'ml-engineering', 'Machine Learning Engineer', 'builder', '{"Productionise ML models and pipelines","Serve and monitor models at scale","Build training/inference infrastructure"}', '{MLOps,"model serving","feature store","training pipeline",inference,GPU,LLM,RAG,vector}', '{"systems design","ML fundamentals",automation,debugging}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('b4dccabb-1e75-49aa-86f4-b1ad46143ca1', 'data-engineering', 'Data Engineer', 'builder', '{"Build and operate data pipelines","Model warehouses and own data quality","Enable analytics and ML on reliable data"}', '{ETL,ELT,warehouse,pipeline,dbt,Airflow,streaming,"data quality",SQL}', '{"data modelling","pipeline reliability",SQL,"systems thinking"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('7cfffd5a-b354-4bbb-ab72-92a9bb248434', 'security-engineering', 'Security Engineer', 'ops', '{"Identify and remediate security risks","Run incident response and threat detection","Build security tooling and guardrails"}', '{"threat detection","incident response",IAM,vulnerability,SIEM,"zero trust",compliance,encryption}', '{"risk analysis","incident response","attention to detail","systems thinking"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('9e909052-995f-4bd5-a299-b77a6a2ca60a', 'solutions-engineering', 'Solutions / Sales Engineer', 'customer_facing', '{"Partner with sales on technical wins","Run demos, POCs, and architecture sessions","Translate customer needs to product + back"}', '{POC,demo,pre-sales,architecture,"customer requirements","technical win",cross-functional,enablement}', '{"technical communication","customer empathy","stakeholder management","problem framing"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('547f1224-d5ad-4034-9bdb-d3020063bf69', 'ux-design', 'Product / UX Designer', 'hybrid', '{"Design user flows and interfaces","Run user research and usability testing","Partner with product + engineering"}', '{"user research",wireframe,prototype,usability,"design system",accessibility,Figma}', '{"user empathy","visual communication",research,"cross-functional collaboration"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('a9ef9538-97b7-4d48-a7b0-22b4bc8a97c5', 'devrel', 'Developer Relations / Advocate', 'customer_facing', '{"Educate and grow a developer community","Build samples, docs, and talks","Feed developer feedback to product"}', '{community,documentation,"developer experience",content,enablement,advocacy,API}', '{"technical communication","community building",empathy,"content creation"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('151caf0d-72db-4769-a5b6-789a575d1996', 'engineering-management', 'Engineering Manager', 'hybrid', '{"Lead and grow an engineering team","Own delivery and technical direction","Coach, hire, and manage performance"}', '{"people management",delivery,hiring,coaching,roadmap,1:1s,"team health"}', '{leadership,communication,coaching,prioritisation}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('02a9eee9-e6c0-4256-9348-e3a68625bdd7', 'program-management', 'Technical Program Manager', 'hybrid', '{"Drive cross-team programs to delivery","Manage dependencies, risks, and timelines","Communicate status to stakeholders"}', '{"program management",dependencies,risk,timeline,stakeholder,cross-functional,delivery}', '{organisation,"cross-functional leadership","risk management",communication}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('c081e5c1-cc11-4e0b-9823-18e5ee237ff2', 'customer-success', 'Customer Success Manager', 'customer_facing', '{"Own customer outcomes and renewals","Drive adoption and reduce churn","Advocate for customers internally"}', '{adoption,renewal,churn,onboarding,QBR,"account health",expansion,"customer outcomes"}', '{"relationship management","customer empathy",data-driven,communication}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('249aea76-c062-4396-b331-2088617daa74', 'technical-writing', 'Technical Writer', 'customer_facing', '{"Write and maintain product documentation","Make complex systems understandable","Partner with engineering + support"}', '{documentation,"API docs",tutorials,"information architecture",content,enablement}', '{"clear writing","technical communication",empathy,"attention to detail"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('8283750e-0b34-461e-bab9-ec7bb8e09829', 'mobile-engineering', 'Mobile Engineer', 'builder', '{"Build and ship mobile apps","Optimise performance and UX on device","Integrate with backend services"}', '{iOS,Android,Swift,Kotlin,"React Native",mobile,"app store",performance}', '{"product sense",debugging,"UX awareness",collaboration}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('12760d48-0e64-46d5-98ba-19cc5e752c8f', 'marketing', 'Marketing', 'hybrid', '{"Drive awareness and demand","Run campaigns and measure funnel","Position the product to the market"}', '{campaign,funnel,positioning,content,SEO,"demand gen",brand,analytics}', '{communication,data-driven,creativity,positioning}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00'),
	('bd8f731b-e63b-4f71-83e1-90cd6a1ea28d', 'business-analyst', 'Business / Data Analyst', 'hybrid', '{"Turn data into business decisions","Build dashboards and reports","Partner with stakeholders on requirements"}', '{SQL,dashboards,reporting,requirements,KPIs,analytics,stakeholder}', '{"analytical thinking",communication,"requirements gathering","data fluency"}', '', 'curated', 0, true, 'seed-073', '2026-12-10 08:31:49.092061+00', '2026-12-10 08:31:49.092061+00');


--
-- Data for Name: role_aliases; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.role_aliases (alias, family_key, curation, source, created_at) VALUES
	('technical customer service associate', 'technical-support', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('customer service', 'technical-support', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('support engineer', 'technical-support', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('technical support', 'technical-support', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('service associate', 'technical-support', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('customer support', 'technical-support', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('cloud support', 'technical-support', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('backend engineer', 'software-engineer-backend', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('backend developer', 'software-engineer-backend', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('software engineer', 'software-engineer-backend', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('full-stack engineer', 'software-engineer-fullstack', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('fullstack developer', 'software-engineer-fullstack', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('full stack engineer', 'software-engineer-fullstack', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('site reliability engineer', 'sre', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('sre', 'sre', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('reliability engineer', 'sre', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('platform engineer', 'platform-infra', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('infrastructure engineer', 'platform-infra', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('cloud engineer', 'platform-infra', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('devops engineer', 'platform-infra', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('cloud & devops engineer', 'platform-infra', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('quality assurance analyst', 'qa-engineering', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('qa analyst', 'qa-engineering', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('quality engineer', 'qa-engineering', 'curated', 'seed', '2026-12-10 08:31:49.089031+00'),
	('product manager', 'product-management', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('product owner', 'product-management', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('data scientist', 'data-science', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('machine learning scientist', 'data-science', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('machine learning engineer', 'ml-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('ml engineer', 'ml-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('ai engineer', 'ml-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('data engineer', 'data-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('security engineer', 'security-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('security analyst', 'security-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('solutions engineer', 'solutions-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('sales engineer', 'solutions-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('solutions architect', 'solutions-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('product designer', 'ux-design', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('ux designer', 'ux-design', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('ui designer', 'ux-design', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('developer advocate', 'devrel', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('developer relations', 'devrel', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('engineering manager', 'engineering-management', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('team lead', 'engineering-management', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('technical program manager', 'program-management', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('program manager', 'program-management', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('project manager', 'program-management', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('customer success manager', 'customer-success', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('account manager', 'customer-success', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('technical writer', 'technical-writing', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('mobile engineer', 'mobile-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('ios engineer', 'mobile-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('android engineer', 'mobile-engineering', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('marketing manager', 'marketing', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('growth marketer', 'marketing', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('business analyst', 'business-analyst', 'curated', 'seed', '2026-12-10 08:31:49.092061+00'),
	('data analyst', 'business-analyst', 'curated', 'seed', '2026-12-10 08:31:49.092061+00');


--
-- Data for Name: role_learning_candidates; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: semantic_cache; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: skill_aliases; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.skill_aliases (alias, skill_id, source) VALUES
	('k8s networking', 'fab70b94-d3af-4152-9ded-d3e8a62ab75a', 'seed'),
	('kubernetes networking', 'fab70b94-d3af-4152-9ded-d3e8a62ab75a', 'seed'),
	('iac with cdk', '29f3acbf-d53b-450b-838e-64b330ec1393', 'seed'),
	('iac', '29f3acbf-d53b-450b-838e-64b330ec1393', 'seed'),
	('infrastructure as code', '29f3acbf-d53b-450b-838e-64b330ec1393', 'seed'),
	('cicd', '7758231e-1ac1-40a2-98ec-c83b48972560', 'seed'),
	('ci/cd', '7758231e-1ac1-40a2-98ec-c83b48972560', 'seed'),
	('ci/cd pipelines', '7758231e-1ac1-40a2-98ec-c83b48972560', 'seed'),
	('opentelemetry tracing', 'c534f218-63e8-45fe-abf0-a88afd2c2173', 'seed'),
	('tracing', 'c534f218-63e8-45fe-abf0-a88afd2c2173', 'seed'),
	('distributed tracing', 'c534f218-63e8-45fe-abf0-a88afd2c2173', 'seed'),
	('monitoring', '3db549a0-4676-489b-b842-35c534100548', 'seed'),
	('metrics and monitoring', '3db549a0-4676-489b-b842-35c534100548', 'seed'),
	('restful api', '9791b6bd-11a9-4edb-b449-34a5be72707f', 'seed'),
	('rest api', '9791b6bd-11a9-4edb-b449-34a5be72707f', 'seed'),
	('rest api design', '9791b6bd-11a9-4edb-b449-34a5be72707f', 'seed'),
	('retrieval augmented generation', '3ad8cd40-dd98-4b21-8c01-2da56b425722', 'seed'),
	('rag retrieval', '3ad8cd40-dd98-4b21-8c01-2da56b425722', 'seed'),
	('semantic search', 'ef461b4c-5858-40bf-8843-a0c8c95b4b65', 'seed'),
	('vector search', 'ef461b4c-5858-40bf-8843-a0c8c95b4b65', 'seed'),
	('rls', 'b47b7a15-5fba-4411-812f-39b9257927d4', 'seed'),
	('row level security', 'b47b7a15-5fba-4411-812f-39b9257927d4', 'seed'),
	('schema migrations', 'bc595cc3-8c4e-4af7-a141-12fe0eea3f47', 'seed'),
	('database migrations', 'bc595cc3-8c4e-4af7-a141-12fe0eea3f47', 'seed'),
	('connection pooling', '9e707c88-1b3b-4cc0-8371-2f6dc5deba66', 'seed'),
	('error handling', 'e7269271-a5eb-4900-bd8c-020184c3dae8', 'seed'),
	('attention to detail', 'a2f42d65-be00-467a-ad68-39c1f9a1d213', 'role_ontology'),
	('customer empathy', '3c012461-2497-4da1-89ee-7834c434b048', 'role_ontology'),
	('incident triage', '6609e040-1fa6-4795-8903-26f30c7f2e0a', 'role_ontology'),
	('clear writing', '69da8f92-21ee-4df8-9e61-d65625fdf4fb', 'role_ontology'),
	('code quality', '14fb465a-829f-49f3-9bba-0035bbe0e998', 'role_ontology'),
	('systems design', 'ef865363-dc84-408f-bacb-143522b3ac15', 'role_ontology'),
	('content creation', '3f8385dd-6ef6-4a09-bad8-591449b0ce96', 'role_ontology'),
	('problem framing', '677f7ed4-3103-4256-8051-643871258c47', 'role_ontology'),
	('data modelling', 'f24d5ecf-e845-428b-9c4a-19304077fb49', 'role_ontology'),
	('ml fundamentals', '5909a20f-d6fc-43e2-9d0f-0c5ab8651202', 'role_ontology'),
	('leadership', '66a23274-3ba6-4716-b481-b504ee460251', 'role_ontology'),
	('product sense', '653a7999-3e4d-46ad-9ea0-bc3d256ba9fb', 'role_ontology'),
	('data-driven', 'd78e0b1c-4764-446e-bf15-a390a14fb343', 'role_ontology'),
	('coaching', 'd0b16f33-ee28-4270-b3cb-2a96d68553f1', 'role_ontology'),
	('technical communication', '1b050ba6-0ab2-46ac-ae03-2da3a50b8410', 'role_ontology'),
	('collaboration', '9ca16abc-dd7a-4255-80c0-f244fe9c5ac7', 'role_ontology'),
	('systems thinking', '26452aad-6c59-44ba-9447-52b8b07c945f', 'role_ontology'),
	('risk management', '033ed661-7c4b-42aa-a756-b6cafe0923cd', 'role_ontology'),
	('ux awareness', '0c5d334b-fb69-4950-a7b0-3a42bfe572cd', 'role_ontology'),
	('communication', '108b618c-1fa0-4b30-9bd4-49f7df8c1e9b', 'role_ontology'),
	('root-cause analysis', '69edf412-4c4e-42f4-bc6c-525d72117a2b', 'role_ontology'),
	('empathy', 'ac01065f-d01d-43f9-b4e0-6a4496641512', 'role_ontology'),
	('statistical rigour', 'b21be2dd-e678-410d-9503-744da7af4f31', 'role_ontology'),
	('requirements gathering', '4f367c75-a4dc-4c99-b71f-eb1f32d03612', 'role_ontology'),
	('sql', 'b02eb436-5ce0-4ab8-93e1-5280d9bd334f', 'role_ontology'),
	('data analysis', '36cca9eb-a2d8-4082-9511-1e257166709b', 'role_ontology'),
	('automation', 'e3b51b1f-9616-4e6a-81ca-df83a03f6054', 'role_ontology'),
	('debugging', '08502059-a7d3-4991-a252-977d95d12283', 'role_ontology'),
	('data fluency', 'e9bf9f5c-12a8-4bf0-a05b-c0f271017ffd', 'role_ontology'),
	('documentation', '5efdfe91-4420-4941-8b4a-8721bd8f2bf6', 'role_ontology'),
	('prioritisation', '8ea74016-69e7-4458-a390-000105148ad4', 'role_ontology'),
	('calm under pressure', '3b8e1737-9fdc-4498-9ced-937f9c6e3eff', 'role_ontology'),
	('pipeline reliability', '33b81f7c-ef27-4916-be75-2346abb9af28', 'role_ontology'),
	('process design', 'acf6de2e-c3f9-4a51-9fe6-dc1515ab976b', 'role_ontology'),
	('incident response', '652a7164-9ba9-4655-8cf7-e59d2b836078', 'role_ontology'),
	('organisation', '5a5a0b8f-733b-4beb-978c-53fbd5ec3aec', 'role_ontology'),
	('research', '3b3d8247-99f9-4ff8-86a6-ea4c05b1102b', 'role_ontology'),
	('risk analysis', '7f5e289d-5351-4e0c-a610-a5100e66835b', 'role_ontology'),
	('analytical thinking', '55dccbd5-e78e-4b9d-a1d0-f0478662604e', 'role_ontology'),
	('developer experience', '54f55944-2914-495c-aa7b-b4182d68ed7f', 'role_ontology'),
	('cross-functional collaboration', 'c276c44e-23a3-47d9-a0a8-2967a6be2f32', 'role_ontology'),
	('experimentation', '8c2600f8-a947-473a-af7a-682f6879b3e4', 'role_ontology'),
	('positioning', 'd5aaea4d-34a3-4d93-96fb-01735a7f53ee', 'role_ontology'),
	('stakeholder management', 'a2aab565-17a7-4f19-ad93-966a66ac0fa8', 'role_ontology'),
	('visual communication', 'f8db3a5e-7e63-403b-a051-0151b02c80da', 'role_ontology'),
	('community building', 'aa2d9f10-4f8a-4ea7-bf07-9dcf30a9cdd9', 'role_ontology'),
	('creativity', 'f2c192dc-c317-49cb-93fa-27fea5405e27', 'role_ontology'),
	('relationship management', '55c2f6a9-fbdc-465b-9b5a-8dad1414eaa1', 'role_ontology'),
	('on-call', '652a7164-9ba9-4655-8cf7-e59d2b836078', 'seed'),
	('kubernetes orchestration', 'f982dc7c-7f06-487c-ba3d-08868d207f4c', 'seed'),
	('orchestration', 'f982dc7c-7f06-487c-ba3d-08868d207f4c', 'seed'),
	('container orchestration', 'f982dc7c-7f06-487c-ba3d-08868d207f4c', 'seed'),
	('argocd gitops', '3a6a8fb6-31ea-4625-9a60-3edfe8e137b1', 'seed'),
	('gitops', '3a6a8fb6-31ea-4625-9a60-3edfe8e137b1', 'seed'),
	('o11y', '2e0626cb-340c-4708-8423-b933c95cf6ca', 'seed'),
	('observability', '2e0626cb-340c-4708-8423-b933c95cf6ca', 'seed'),
	('finops', '68f51766-c21b-4b08-8d1e-0b0b82c22f4d', 'seed'),
	('cost optimization', '68f51766-c21b-4b08-8d1e-0b0b82c22f4d', 'seed'),
	('cost optimisation', '68f51766-c21b-4b08-8d1e-0b0b82c22f4d', 'seed'),
	('prompting', '2349cbc0-fba0-4719-9283-89b6edeec9c2', 'seed'),
	('prompt engineering', '2349cbc0-fba0-4719-9283-89b6edeec9c2', 'seed'),
	('rag', '45ef3d34-1ce6-42a9-8be5-00fc390bf68f', 'seed'),
	('vector retrieval', '45ef3d34-1ce6-42a9-8be5-00fc390bf68f', 'seed'),
	('embeddings retrieval', '45ef3d34-1ce6-42a9-8be5-00fc390bf68f', 'seed'),
	('function calling', 'e0041566-e2e2-4675-9458-eba58354068e', 'seed'),
	('tool use', 'e0041566-e2e2-4675-9458-eba58354068e', 'seed'),
	('structured output', 'e0041566-e2e2-4675-9458-eba58354068e', 'seed'),
	('authorization', 'dbce2ef9-ebe9-40f9-9a0f-959527efbd8d', 'seed'),
	('authorisation', 'dbce2ef9-ebe9-40f9-9a0f-959527efbd8d', 'seed'),
	('authz', 'dbce2ef9-ebe9-40f9-9a0f-959527efbd8d', 'seed'),
	('access control', 'dbce2ef9-ebe9-40f9-9a0f-959527efbd8d', 'seed'),
	('secret management', '8e648fd5-5218-4f73-b0e2-23d303f2c446', 'seed'),
	('secrets management', '8e648fd5-5218-4f73-b0e2-23d303f2c446', 'seed'),
	('eda', '2d604da4-e008-48fd-ba0a-74fa345cfcea', 'seed'),
	('event-driven architecture', '2d604da4-e008-48fd-ba0a-74fa345cfcea', 'seed'),
	('event driven architecture', '2d604da4-e008-48fd-ba0a-74fa345cfcea', 'seed'),
	('caching', 'e8863c0a-21f4-4443-a25b-88c2e2e8880e', 'seed'),
	('caching strategy', 'e8863c0a-21f4-4443-a25b-88c2e2e8880e', 'seed'),
	('cross-functional partnership', 'c276c44e-23a3-47d9-a0a8-2967a6be2f32', 'role_ontology'),
	('cross-functional leadership', 'c276c44e-23a3-47d9-a0a8-2967a6be2f32', 'role_ontology'),
	('data-driven decisions', 'd78e0b1c-4764-446e-bf15-a390a14fb343', 'role_ontology'),
	('user empathy', '3c012461-2497-4da1-89ee-7834c434b048', 'role_ontology'),
	('ci/cd pipeline design', '7758231e-1ac1-40a2-98ec-c83b48972560', 'p2-concepts'),
	('ci-cd', '7758231e-1ac1-40a2-98ec-c83b48972560', 'p2-concepts'),
	('process automation', 'e8be1ef4-42b4-4592-b253-191af033211f', 'p2-concepts'),
	('distributed systems', '82c5ca52-a213-4c82-996d-f4060214d0d4', 'p2-concepts');


--
-- Data for Name: stage_expectations; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.stage_expectations (id, company_type, role_family, stage, focus_areas, question_patterns, expectation_note, source, as_of) VALUES
	('*|*|phone-screen', '*', '*', 'phone-screen', '["role & motivation fit", "background/experience overview", "compensation & logistics alignment", "communication clarity", "basic technical sanity"]', '[{"type": "career-arc", "prompt_hint": "walk me through your background / what you recently worked on"}, {"type": "motivation", "prompt_hint": "why this role / why are you looking to move"}, {"type": "logistics", "prompt_hint": "expectations, timeline, location, compensation range"}, {"type": "role-fit-probe", "prompt_hint": "specifics about your responsibilities on a past project"}]', 'A short (15-30 min) recruiter-led filter assessing fit, motivation, and logistics rather than deep technical depth. Coding is generally NOT asked here — it is deferred to the technical screen.', 'Indeed / RippleMatch / Tech Interview Handbook — indeed.com/career-advice/interviewing/software-engineering-phone-interview-questions; ripplematch.com (recruiter phone-screen guide); retrieved 2026-06-01', '2026-06-01'),
	('*|*|technical-1', '*', '*', 'technical-1', '["data structures & algorithms", "complexity analysis", "coding fluency in a shared editor", "edge-case / testing discipline", "communicating approach & tradeoffs"]', '[{"type": "algorithmic-coding", "prompt_hint": "solve a DS&A problem live in a collaborative editor (e.g. CoderPad)"}, {"type": "complexity-reasoning", "prompt_hint": "state and justify time/space complexity"}, {"type": "optimization-followup", "prompt_hint": "improve the brute-force / handle a tighter constraint"}, {"type": "edge-case-testing", "prompt_hint": "test against normal and corner cases"}]', 'A 30-45 min coding round testing problem-solving, technical competency, communication, and testing. Evaluation weighs HOW you reason and communicate, not just whether the final answer compiles.', 'Tech Interview Handbook — techinterviewhandbook.org/coding-interview-prep; retrieved 2026-06-01', '2026-06-01'),
	('*|*|behavioural', '*', '*', 'behavioural', '["past-performance signals", "teamwork & collaboration", "conflict resolution", "ownership & impact", "adaptability / handling ambiguity"]', '[{"type": "conflict-story", "prompt_hint": "a disagreement with a teammate and how you resolved it"}, {"type": "impact-story", "prompt_hint": "a high-impact project and your specific role"}, {"type": "failure-learning", "prompt_hint": "a time something went wrong / what you learned"}, {"type": "adaptability", "prompt_hint": "a time you pivoted under shifting requirements"}]', 'Uses past behaviour as a predictor of future performance; answers expected in STAR shape, ~1-2 min each, drawn from a small bank of high-impact stories.', 'Tech Interview Handbook (behavioural) / MIT CAPD STAR — techinterviewhandbook.org/behavioral-interview; capd.mit.edu/resources/the-star-method-for-behavioral-interviews; retrieved 2026-06-01', '2026-06-01'),
	('*|*|system-design', '*', '*', 'system-design', '["requirements clarification", "scalability & performance", "data modeling & storage", "tradeoff reasoning", "bottleneck / deep-dive analysis"]', '[{"type": "open-ended-design", "prompt_hint": "design a well-known product/system from scratch"}, {"type": "scale-estimation", "prompt_hint": "back-of-the-envelope capacity / QPS / storage"}, {"type": "tradeoff-defense", "prompt_hint": "justify a choice and name what you sacrifice"}, {"type": "deep-dive", "prompt_hint": "drill into one component, its bottlenecks and failure modes"}]', 'An intentionally ambiguous, open-ended design problem with no single right answer; evaluated on thought process, clarifying questions, tradeoff reasoning and communication.', 'ByteByteGo framework / interviewing.io — bytebytego.com/courses/system-design-interview; interviewing.io/guides/system-design-interview; retrieved 2026-06-01', '2026-06-01'),
	('*|*|final-round', '*', '*', 'final-round', '["multiple back-to-back rounds in one loop", "coding depth", "system/architecture design", "behavioural/values fit", "cross-round consistency of signal"]', '[{"type": "coding-round", "prompt_hint": "one or more live algorithmic/coding rounds"}, {"type": "design-round", "prompt_hint": "a system/architecture design round"}, {"type": "behavioural-round", "prompt_hint": "a values / collaboration round"}, {"type": "deep-experience-probe", "prompt_hint": "drill into past work for depth and ownership"}]', 'The onsite/virtual loop is the last stage before an offer decision — usually several rounds (coding, system design, behavioural) over a few hours, designed to triangulate a consistent signal.', 'Tech Interview Handbook — techinterviewhandbook.org/software-engineering-interview-guide; retrieved 2026-06-01', '2026-06-01'),
	('faang|*|technical-1', 'faang', '*', 'technical-1', '["medium-to-hard DS&A", "optimization under follow-ups", "edge-case handling", "clean code", "verbal reasoning of tradeoffs"]', '[{"type": "leetcode-style-coding", "prompt_hint": "medium/hard algorithmic problem in a shared editor"}, {"type": "optimization-followup", "prompt_hint": "first correct solution is table stakes — optimize and discuss tradeoffs after"}, {"type": "edge-case-probe", "prompt_hint": "handle corner cases the interviewer surfaces"}]', 'At FAANG the first correct solution is the baseline, not the goal; differentiation happens in the follow-up conversation (optimization, edge cases, tradeoffs). Bar has risen in 2024-2026.', 'BeTopTen / DesignGurus FAANG guides — betopten.com/blog/what-to-expect-in-a-faang-onsite-interview; designgurus.io (FAANG 2025 prep); retrieved 2026-06-01', '2026-06-01'),
	('faang|*|behavioural', 'faang', '*', 'behavioural', '["company-specific values/principles", "navigating ambiguity", "ownership", "intellectual humility / disagreement", "user & business impact"]', '[{"type": "principle-mapped-story", "prompt_hint": "a story that maps to a specific named company principle"}, {"type": "ambiguity-navigation", "prompt_hint": "a time you operated without clear direction"}, {"type": "disagreement", "prompt_hint": "how you disagreed-and-committed / handled conflict"}]', 'FAANG behavioural rounds map explicitly to named value frameworks (e.g. Amazon LPs evaluated across every round; Google Googleyness & Leadership). Stories should be pre-mapped to those principles.', 'BeTopTen / Medium (Amazon LPs 2026) — betopten.com/blog/what-to-expect-in-a-faang-onsite-interview; retrieved 2026-06-01', '2026-06-01'),
	('faang|*|final-round', 'faang', '*', 'final-round', '["4-6 back-to-back rounds in one day", "two coding rounds", "system design (often at lower levels now)", "values/leadership round", "bar-raiser / cross-calibration"]', '[{"type": "dual-coding-rounds", "prompt_hint": "typically two separate medium/hard coding rounds"}, {"type": "system-design-round", "prompt_hint": "design round testing engineering judgment, not textbook recall"}, {"type": "values-round", "prompt_hint": "company-specific leadership/values round, sometimes embedded in coding rounds"}]', 'The loop is 4-6 rounds of 45-60 min in a single day, ~2 coding + 1 system design + 1 behavioural. 2024-2026: system design now appears at mid-levels and some loops permit AI tools — confirm format with the recruiter.', 'BeTopTen / DesignGurus — betopten.com/blog/what-to-expect-in-a-faang-onsite-interview; designgurus.io; retrieved 2026-06-01', '2026-06-01'),
	('scaleup|*|technical-1', 'scaleup', '*', 'technical-1', '["practical/applied coding over pure DS&A", "shipping feature-style code", "working in a real environment", "raw coding ability", "pragmatism"]', '[{"type": "practical-build", "prompt_hint": "build a small app / endpoint / feature live"}, {"type": "take-home", "prompt_hint": "a time-boxed (~2-3 hr) assignment resembling real work"}, {"type": "lightweight-dsa", "prompt_hint": "DS&A may appear but carries weaker hiring signal than at big tech"}]', 'Smaller/scaling companies weight practical coding ability over algorithm puzzles and more often use practical-build rounds or short take-homes. MODERATE confidence: sources discuss startups/small companies, "scaleup" extrapolated.', 'Tech Interview Handbook / YC Startup Job Guide — techinterviewhandbook.org; ycombinator.com/library/F2-interviewing-at-a-startup; retrieved 2026-06-01 (extrapolated to scaleup)', '2026-06-01'),
	('scaleup|*|final-round', 'scaleup', '*', 'final-round', '["shorter, more focused loop", "practical/applied work", "team & culture fit", "ability to ramp fast", "breadth/ownership"]', '[{"type": "practical-round", "prompt_hint": "applied coding or pairing on a realistic task"}, {"type": "culture-fit", "prompt_hint": "team fit and ways-of-working with founders/leads"}, {"type": "experience-deep-dive", "prompt_hint": "depth on past delivery and end-to-end ownership"}]', 'Scaleups favor shorter, tighter loops and emphasize whether you can ramp and ship, plus culture fit, versus FAANG''s longer standardized loop. MODERATE confidence: extrapolated from startup sources.', 'Jason Pearson (scaling-startup interview design) / Tech Interview Handbook — jasonpearson.dev; techinterviewhandbook.org; retrieved 2026-06-01 (extrapolated to scaleup)', '2026-06-01'),
	('*|backend|system-design', '*', 'backend', 'system-design', '["API design (REST, statelessness, versioning)", "databases (SQL vs NoSQL, replication, indexing)", "caching & eviction strategies", "concurrency & consistency (locking, CAP)", "scaling (load balancing, queues, sharding)"]', '[{"type": "api-design", "prompt_hint": "design the API surface and resource model for a service"}, {"type": "data-modeling", "prompt_hint": "choose and justify a storage engine + schema; replication/indexing"}, {"type": "concurrency-control", "prompt_hint": "optimistic vs pessimistic locking; consistency under contention"}, {"type": "scaling-tradeoff", "prompt_hint": "introduce caching/queues/sharding and defend the tradeoffs"}]', 'Backend design rounds center on data and service concerns: API contracts, SQL/NoSQL choice, caching, concurrency/consistency, scaling. Knowing when to use what and the tradeoffs matters more than internals depth.', 'roadmap.sh backend / SystemDesignHandbook — roadmap.sh/questions/backend; systemdesignhandbook.com; retrieved 2026-06-01', '2026-06-01'),
	('*|devops|technical-1', '*', 'devops', 'technical-1', '["Linux/OS internals (processes, signals, memory)", "networking (TCP/IP, DNS, OSI)", "CI/CD & IaC (pipelines, Terraform/Ansible)", "containers & orchestration (Docker, Kubernetes)", "scripting (Bash/Python)"]', '[{"type": "systems-internals", "prompt_hint": "explain an OS/Linux concept and its failure/performance implications"}, {"type": "scripting-task", "prompt_hint": "write a practical script/utility, often without an IDE"}, {"type": "k8s-scenario", "prompt_hint": "troubleshoot or scale a Kubernetes workload"}, {"type": "networking-reasoning", "prompt_hint": "reason about traffic along a path; pick the right diagnostic tool"}]', 'DevOps/SRE technical rounds emphasize hands-on systems depth (Linux, networking, containers, scripting) and reasoning about behaviour, performance and failure modes — not memorized commands.', 'Coditioning Google SRE / DevOps-Interview-Questions — coditioning.com/blog/17/google-sre-interview-questions; github.com/NotHarshhaa/DevOps-Interview-Questions; retrieved 2026-06-01', '2026-06-01'),
	('*|devops|system-design', '*', 'devops', 'system-design', '["non-abstract/operationally-feasible design (NALSD)", "reliability & failure modes", "hypothesis-driven troubleshooting", "monitoring & observability", "capacity/migration strategy"]', '[{"type": "nalsd-design", "prompt_hint": "design a concrete, operable production system (capacity, monitoring, failure modes)"}, {"type": "troubleshooting-scenario", "prompt_hint": "given a failing system, debug it systematically"}, {"type": "migration-design", "prompt_hint": "migrate/evolve a system without breaking reliability"}]', 'DevOps/SRE design splits into Non-Abstract Large System Design (feasible, operable, tied to monitoring/failure modes) and a distinct troubleshooting round assessing structured, hypothesis-driven debugging.', 'Coditioning / IGotAnOffer Google SRE — coditioning.com/blog/17/google-sre-interview-questions; igotanoffer.com/blogs/tech/google-site-reliability-engineer-interview; retrieved 2026-06-01', '2026-06-01');


--
-- Data for Name: story_candidates; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: system_design_concerns; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.system_design_concerns (concern_id, category, concern_question, why_interviewers_ask, detection_signals, implementation_patterns, follow_up_questions, gap_signals, jd_signal_keywords, importance, source, as_of) VALUES
	('data_isolation_tenant_scoping', 'data_isolation', 'How do you ensure users cannot access other users'' data?', 'Multi-tenant data leaks are catastrophic and interviewer-prominent in 2026; tests real authz vs theory.', '["row level security", "rls", "tenant", "tenant_id", "user_id", "scoped query", "middleware filter", "policy"]', '[{"name": "postgres_rls", "gotchas": ["superuser bypass", "policy perf"], "strengths": ["database-enforced", "hard to bypass"]}, {"name": "middleware_query_filter", "gotchas": ["easy to forget on new query"], "strengths": ["explicit", "debuggable"]}]', '["What if a developer forgets the tenant filter on a new query?", "How do you handle admin/support access?", "How do you audit cross-tenant access attempts?", "How is isolation handled in caches and search indexes?"]', '["tenant column present but queries dont filter", "middleware present but inconsistent", "no tests for isolation"]', '["multi-tenant", "tenant", "data isolation", "rls", "saas"]', 1, 'curated-2026', '2026-06-04'),
	('authn_authz_sessions', 'auth', 'How do users prove identity and how are permissions enforced?', 'Auth is the most-probed surface; interviewers test token strategy, session handling, and authz depth.', '["oauth", "jwt", "session", "cognito", "passkey", "magic link", "refresh token", "rbac", "authorization", "bearer"]', '[{"name": "oauth_oidc_provider", "gotchas": ["token lifecycle", "logout propagation"], "strengths": ["offloads identity", "standard"]}, {"name": "server_session", "gotchas": ["session store scaling"], "strengths": ["revocable", "simple"]}]', '["How do you rotate refresh tokens?", "How do you revoke a compromised session?", "How do you enforce least privilege?", "Where does authz happen — gateway, service, or DB?"]', '["auth present but no revocation", "roles checked inconsistently", "tokens not rotated"]', '["authentication", "authorization", "oauth", "identity", "sso", "rbac"]', 1, 'curated-2026', '2026-06-04'),
	('rate_limiting_dos', 'dos_protection', 'How do you protect the system from abuse, DoS, and runaway cost?', 'Cost-based and volumetric abuse are common 2026 probes; tests defense-in-depth thinking.', '["rate limit", "throttle", "token bucket", "sliding window", "waf", "shield", "cloudflare", "quota", "backpressure"]', '[{"name": "app_token_bucket", "gotchas": ["distributed counter coordination"], "strengths": ["fine-grained", "per-user"]}, {"name": "edge_waf", "gotchas": ["coarse", "cost"], "strengths": ["absorbs volumetric", "off-host"]}]', '["Per-user, per-IP, or per-endpoint limiting?", "How do you degrade gracefully under load?", "How do you prevent a single user blowing up compute cost?", "Where is the limiter state stored?"]', '["rate limiting present but single-node", "no infra-level protection", "no cost guardrails"]', '["rate limiting", "ddos", "abuse", "throttling", "waf", "scale"]', 2, 'curated-2026', '2026-06-04'),
	('reliability_self_healing', 'reliability', 'How does the system stay available when components fail?', 'Seniority signal; interviewers probe retries, circuit breakers, and self-healing posture.', '["retry", "backoff", "circuit breaker", "health check", "self-healing", "failover", "graceful degradation", "bulkhead", "timeout"]', '[{"name": "retry_with_backoff", "gotchas": ["retry storms without jitter"], "strengths": ["handles transient faults"]}, {"name": "self_healing_controller", "gotchas": ["masking real failures"], "strengths": ["auto-remediation"]}]', '["How do you avoid retry storms?", "What is your RPO/RTO target?", "How do you detect a partial outage?", "How do you roll back a bad deploy?"]', '["retries without backoff", "no circuit breaker", "no health checks"]', '["reliability", "resilience", "high availability", "failover", "sre"]', 3, 'curated-2026', '2026-06-04'),
	('api_design_protection', 'api_design', 'Why this API style (REST/GraphQL/gRPC), and how is it protected (validation, idempotency, versioning)?', 'API surface is where most defects and breaking changes leak; interviewers test deliberate protocol choice and hardening, not just "we use REST".', '["rest", "graphql", "grpc", "openapi", "schema validation", "zod", "idempotency", "idempotency key", "versioning", "api version", "pagination", "request validation", "contract"]', '[{"name": "rest_openapi_contract", "gotchas": ["over/under-fetching", "versioning churn"], "strengths": ["ubiquitous tooling", "cacheable", "easy to debug"]}, {"name": "graphql_typed_schema", "gotchas": ["n+1 resolvers", "query-cost abuse", "harder caching"], "strengths": ["client-shaped responses", "one round trip", "strong typing"]}, {"name": "schema_validated_boundary", "gotchas": ["schema drift between client and server if not generated"], "strengths": ["rejects malformed input early", "self-documenting"]}]', '["How do you make a write endpoint safe to retry (idempotency)?", "How do you version without breaking existing clients?", "Where do you validate input and what happens on a malformed request?", "How do you stop an expensive query (deep GraphQL nesting, unbounded list) from overloading the backend?"]', '["endpoints exist but no input validation", "no idempotency on writes", "no versioning strategy", "contract not enforced/generated"]', '["api", "rest", "graphql", "grpc", "openapi", "api design", "integration", "contract"]', 2, 'curated-2026', '2026-06-04'),
	('concurrency_race_conditions', 'concurrency', 'How do you handle concurrent mutations and race conditions?', 'Race conditions are the bugs that pass code review and surface in production; interviewers probe whether the candidate reasons about interleaving, not just happy paths.', '["transaction", "optimistic lock", "pessimistic lock", "select for update", "version column", "compare and swap", "mutex", "advisory lock", "unique constraint", "serializable", "upsert", "on conflict", "atomic"]', '[{"name": "optimistic_concurrency_version", "gotchas": ["retry on conflict", "write amplification under high contention"], "strengths": ["no held locks", "scales for low contention"]}, {"name": "db_row_lock_for_update", "gotchas": ["lock contention", "deadlock risk if order varies"], "strengths": ["simple correctness", "strong guarantee"]}, {"name": "db_unique_constraint_upsert", "gotchas": ["need to handle conflict path explicitly"], "strengths": ["database enforces invariant", "race-proof inserts"]}]', '["Two requests update the same row at once — what happens?", "How do you make a check-then-write atomic?", "How do you prevent a double-submit creating two records?", "Do you ever hold a lock across an external call, and why is that dangerous?"]', '["check-then-write without a transaction", "no unique constraint backing an invariant", "read-modify-write with no version/lock", "assumes single-threaded execution"]', '["concurrency", "race condition", "transactional", "consistency", "high throughput", "locking"]', 3, 'curated-2026', '2026-06-04'),
	('scaling_stateless_horizontal', 'scaling', 'How does the system scale horizontally under load?', 'Tests whether the design can add capacity by adding instances; interviewers hunt for hidden state that pins traffic to one node.', '["stateless", "horizontal scaling", "autoscale", "autoscaling", "hpa", "load balancer", "replica", "sharding", "partition", "queue", "worker pool", "kubernetes", "fan out", "sticky session"]', '[{"name": "stateless_app_external_state", "gotchas": ["must externalise sessions/cache/uploads", "cold-start of new replicas"], "strengths": ["any node serves any request", "trivial to add replicas"]}, {"name": "horizontal_pod_autoscaler", "gotchas": ["scale-up lag", "metric choice (CPU vs custom)", "thundering herd on dependencies"], "strengths": ["capacity follows demand", "cost-efficient at idle"]}, {"name": "queue_worker_decoupling", "gotchas": ["backlog visibility", "poison messages", "ordering loss"], "strengths": ["absorbs spikes", "scales producers and consumers independently"]}]', '["What state lives in-process that would break if you ran two instances?", "What metric triggers a scale-out and what is the lag before new capacity is ready?", "What is the first component to fall over under 10x load?", "How do you scale the write path, not just the read path?"]', '["in-memory session or cache assumed single-node", "no autoscaling configured", "stateful singletons in the request path", "read scaling only, write path unaddressed"]', '["scale", "scaling", "high throughput", "horizontal", "load", "distributed", "kubernetes", "autoscaling"]', 2, 'curated-2026', '2026-06-04'),
	('consistency_durability', 'consistency', 'Sync vs async writes, eventual consistency, and durability/backup strategy?', 'Interviewers test whether the candidate chose a consistency model on purpose and can defend the data-loss window and recovery story.', '["eventual consistency", "strong consistency", "async", "synchronous write", "outbox", "saga", "replication", "write ahead log", "durability", "backup", "point in time recovery", "pitr", "snapshot", "read replica", "quorum"]', '[{"name": "synchronous_strong_write", "gotchas": ["latency tied to slowest replica", "availability cost on partition"], "strengths": ["read-your-writes", "simple mental model"]}, {"name": "async_outbox_eventual", "gotchas": ["stale reads window", "needs idempotent consumers", "dual-write trap if no outbox"], "strengths": ["fast user-facing write", "resilient to downstream outages"]}, {"name": "managed_pitr_backup", "gotchas": ["restore time (RTO)", "backups untested are not backups"], "strengths": ["bounded recovery point", "tested restore path"]}]', '["Can a user read their own write immediately, or is there a lag?", "What is your worst-case data-loss window if the primary dies?", "How do you keep two systems in sync without a dual-write race?", "When did you last test a restore from backup?"]', '["dual-writes to db and cache/queue with no outbox", "no backup or untested restore", "consistency model never stated", "async everywhere with no read-your-writes story"]', '["consistency", "durability", "eventual consistency", "backup", "replication", "data integrity", "disaster recovery"]', 3, 'curated-2026', '2026-06-04'),
	('observability_ops', 'observability', 'What do you log vs metric vs trace, and how do you alert?', 'Tests operational maturity; interviewers want to know the candidate can answer "is it broken and why" in production, not just build features.', '["logging", "structured logs", "metrics", "prometheus", "grafana", "tracing", "opentelemetry", "otel", "span", "alert", "alerting", "dashboard", "slo", "sli", "error budget", "correlation id", "health endpoint"]', '[{"name": "structured_logs_correlation_id", "gotchas": ["log volume cost", "PII leakage if unfiltered"], "strengths": ["queryable", "ties a request across services"]}, {"name": "red_use_metrics", "gotchas": ["cardinality explosion", "metrics tell what not why"], "strengths": ["cheap", "alertable", "trend over time"]}, {"name": "distributed_tracing_otel", "gotchas": ["sampling decisions", "instrumentation effort"], "strengths": ["pinpoints latency across hops", "root-cause for slow requests"]}]', '["A user reports it is slow — what is the first dashboard or query you open?", "What do you alert on, and how do you avoid paging on noise?", "How do you trace one request across multiple services?", "What is logged vs measured, and why not log everything?"]', '["only ad-hoc console logs", "no metrics or dashboards", "alerts on symptoms not SLOs (or none)", "no way to correlate a request across services"]', '["observability", "monitoring", "logging", "metrics", "tracing", "prometheus", "grafana", "slo", "on-call", "sre"]', 2, 'curated-2026', '2026-06-04'),
	('performance_caching', 'performance', 'Caching layers, invalidation, and query/N+1 optimisation?', 'Interviewers test whether the candidate measures before optimising and understands the hardest problem — invalidation — rather than caching blindly.', '["cache", "caching", "redis", "memcached", "cdn", "ttl", "invalidation", "cache busting", "n+1", "query optimization", "index", "eager load", "dataloader", "materialized view", "read replica", "precompute"]', '[{"name": "redis_read_through_cache", "gotchas": ["invalidation complexity", "stampede on expiry", "stale data risk"], "strengths": ["big latency win on hot reads", "offloads the database"]}, {"name": "cdn_edge_cache", "gotchas": ["cache-key design", "purge propagation delay"], "strengths": ["serves static/near-static close to user", "absorbs read volume"]}, {"name": "query_index_and_batching", "gotchas": ["index write cost", "must find the N+1 first via profiling"], "strengths": ["fixes the root cause not the symptom", "no extra moving parts"]}]', '["How do you invalidate or expire this cache, and what happens if it is stale?", "How do you prevent a cache stampede when a hot key expires?", "Did you profile before caching, or cache to hide an N+1?", "What is your cache hit rate and how do you know?"]', '["cache with no invalidation strategy", "caching used to mask an unindexed query / N+1", "no measurement of hit rate or latency", "TTL chosen arbitrarily"]', '["performance", "caching", "cache", "redis", "latency", "optimization", "cdn", "low latency", "high performance"]', 3, 'curated-2026', '2026-06-04'),
	('cost_management', 'cost', 'How do you keep infra cost bounded (right-sizing, autoscaling, free-tier discipline)?', 'Cost is a 2026 first-class design constraint, especially with LLM spend; interviewers test whether the candidate treats the bill as an engineering metric.', '["cost", "budget", "right sizing", "spot instance", "reserved", "autoscaling", "scale to zero", "free tier", "cost explorer", "token cost", "caching to reduce cost", "batch", "tiered storage", "lifecycle policy"]', '[{"name": "right_sizing_and_autoscale", "gotchas": ["scale-up lag", "cold starts", "over-aggressive downscale causes thrash"], "strengths": ["pay for what you use", "scale to zero at idle"]}, {"name": "spot_and_reserved_mix", "gotchas": ["spot interruption handling", "commitment risk on reserved"], "strengths": ["large discount on interruptible/steady workloads"]}, {"name": "cost_attribution_and_alerts", "gotchas": ["tagging discipline required", "attribution gaps for shared infra"], "strengths": ["catches runaway spend early", "ties cost to feature/team"]}]', '["What is the single biggest line item in your bill, and why?", "How would you cut cost 30% without cutting features?", "What stops a bug or abusive user from running up a huge bill overnight?", "How do you attribute cost to a feature or model?"]', '["no cost visibility or budget alerts", "always-on resources with no scale-to-zero", "no per-model / per-feature cost attribution", "LLM calls with no caching or token budget"]', '["cost", "cost optimization", "finops", "budget", "efficiency", "cloud cost", "spend"]', 4, 'curated-2026', '2026-06-04'),
	('security_beyond_auth', 'security', 'Secret management, encryption at rest/in transit, PII and logging hygiene?', 'Auth is only the front door; interviewers probe whether secrets, data-at-rest, transport, and log hygiene are handled — the failures that become breach headlines.', '["secret", "secrets manager", "vault", "kms", "encryption at rest", "tls", "https", "mtls", "pii", "redaction", "sealed secret", "env var", "sanitize", "input validation", "sql injection", "xss", "csrf", "least privilege"]', '[{"name": "managed_secrets_store", "gotchas": ["bootstrap/access policy", "caching secrets in memory safely"], "strengths": ["rotation", "access-audited", "never in source"]}, {"name": "encryption_at_rest_and_in_transit", "gotchas": ["key management (KMS) ownership", "cert/TLS rotation"], "strengths": ["protects data on disk and on the wire", "often compliance-required"]}, {"name": "pii_redaction_in_logs", "gotchas": ["easy to forget on a new log line", "structured-log field allow-listing needed"], "strengths": ["prevents sensitive data leaking to log sinks"]}]', '["Where do secrets live, and could they ever appear in source control or logs?", "Is data encrypted at rest and in transit, and who holds the keys?", "What stops a SQL-injection or XSS payload?", "Does any PII end up in your logs or error reports?"]', '["secrets in env files or committed to source", "no encryption at rest / unmanaged keys", "PII logged unredacted", "input not validated against injection"]', '["security", "secrets", "encryption", "kms", "pii", "compliance", "tls", "vulnerability", "appsec"]', 2, 'curated-2026', '2026-06-04'),
	('ai_specific_concerns', 'ai', 'Prompt-injection defence, output validation, token cost, RAG grounding?', 'With LLM features now common, interviewers test whether the candidate treats the model as an untrusted, non-deterministic, costly component — not a magic black box.', '["prompt injection", "output validation", "grounding", "rag", "retrieval", "hallucination", "guardrail", "token cost", "model fallback", "structured output", "tool use", "schema", "eval", "bedrock", "embedding", "context window"]', '[{"name": "rag_grounded_with_citations", "gotchas": ["retrieval quality dominates", "stale or wrong context still misleads", "chunking strategy matters"], "strengths": ["answers tied to real sources", "reduces hallucination"]}, {"name": "structured_output_schema_validation", "gotchas": ["model may still fill schema with wrong values", "forced-tool schema can be brittle"], "strengths": ["machine-checkable model output", "rejects malformed/invented fields"]}, {"name": "prompt_injection_isolation", "gotchas": ["hard to fully prevent", "needs least-privilege tools and output checks"], "strengths": ["treats retrieved/user text as untrusted", "limits tool blast radius"]}]', '["How do you stop untrusted text in a document from hijacking the prompt?", "How do you know the model''s answer is grounded and not invented?", "What happens when the model returns malformed or wrong output?", "How do you bound token cost and latency per request, and what is your fallback if the model is down or slow?"]', '["LLM output trusted without validation", "RAG with no grounding/citation check", "no prompt-injection consideration on retrieved/user content", "no token budget, fallback, or eval/regression guard"]', '["ai", "llm", "rag", "prompt", "bedrock", "openai", "generative", "grounding", "agent", "ml"]', 2, 'curated-2026', '2026-06-04'),
	('data_modeling_storage', 'data_modeling', 'How did you choose your data stores and model the schema for access patterns?', 'Interviewers test whether the schema and store choice follow the access patterns; the wrong model or store is expensive to undo later.', '["schema", "data model", "normalization", "denormalize", "index", "postgres", "relational", "nosql", "document store", "key value", "jsonb", "foreign key", "access pattern", "partition key", "time series", "blob storage", "object store"]', '[{"name": "relational_normalized_postgres", "gotchas": ["joins at scale", "schema migrations need care"], "strengths": ["integrity via constraints/FKs", "flexible ad-hoc queries", "transactions"]}, {"name": "denormalized_for_read_pattern", "gotchas": ["update anomalies", "must keep copies in sync"], "strengths": ["fast reads on a known access path", "fewer joins"]}, {"name": "polyglot_store_per_workload", "gotchas": ["operational surface area", "cross-store consistency"], "strengths": ["right tool per data shape (blobs to object store, hot KV to redis)"]}]', '["What are the top read and write access patterns this schema is optimised for?", "Why this store (relational vs document vs KV) for this data?", "How would the model change at 100x the data volume?", "Where would you denormalize, and what does that cost you on writes?"]', '["schema modeled before access patterns were known", "one store forced onto a poorly-fitting workload", "no indexes for the main query path", "blobs / large objects stored in the primary database"]', '["data model", "schema", "database", "postgres", "nosql", "storage", "modeling", "relational", "data store"]', 3, 'curated-2026', '2026-06-04');


--
-- Data for Name: tavily_cache; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: tech_skill_map; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.tech_skill_map (tech_canonical, skill_canonical, source, confidence, created_at) VALUES
	('aws_cdk', 'infrastructure as code', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('cdk_nag', 'infrastructure as code', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('terraform', 'infrastructure as code', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('aws_iam', 'access control', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('aws_cloudwatch', 'metrics and monitoring', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('pgbouncer', 'connection pooling', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('pgvector', 'vector search', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('github_actions', 'ci/cd pipelines', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('argocd', 'gitops', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('kubernetes', 'container orchestration', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('calico', 'kubernetes networking', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('prometheus', 'metrics and monitoring', 'seed', 1, '2026-12-10 08:31:49.119837+00'),
	('opentelemetry', 'distributed tracing', 'seed', 1, '2026-12-10 08:31:49.119837+00');


--
-- Data for Name: technology_aliases; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.technology_aliases (alias, technology_id, source, prose_safe) VALUES
	('ts', '2ea92429-8f7e-4676-b7f7-13526e96326e', 'seed', NULL),
	('typescript', '2ea92429-8f7e-4676-b7f7-13526e96326e', 'seed', NULL),
	('js', 'dfef43a0-dc13-4121-8212-c781f43a054f', 'seed', NULL),
	('javascript', 'dfef43a0-dc13-4121-8212-c781f43a054f', 'seed', NULL),
	('py', '8338ec74-9772-4573-b060-d7093ce2a5a3', 'seed', NULL),
	('python', '8338ec74-9772-4573-b060-d7093ce2a5a3', 'seed', NULL),
	('golang', 'e5631ffb-d578-4980-b5e4-9066340f38c5', 'seed', NULL),
	('go', 'e5631ffb-d578-4980-b5e4-9066340f38c5', 'seed', NULL),
	('rust', '5cfefaca-7e79-4979-a8ab-bd8bdbca3b92', 'seed', NULL),
	('java', 'f1452779-1c9c-4017-a4ba-65a48b8aa9c6', 'seed', NULL),
	('reactjs', '1ff8e71d-a2da-4e2c-8834-cec9c01ede86', 'seed', NULL),
	('react.js', '1ff8e71d-a2da-4e2c-8834-cec9c01ede86', 'seed', NULL),
	('react', '1ff8e71d-a2da-4e2c-8834-cec9c01ede86', 'seed', NULL),
	('next', '4486cd9b-2db4-4ac4-ae5d-eccb1b47eaa1', 'seed', NULL),
	('nextjs', '4486cd9b-2db4-4ac4-ae5d-eccb1b47eaa1', 'seed', NULL),
	('next.js', '4486cd9b-2db4-4ac4-ae5d-eccb1b47eaa1', 'seed', NULL),
	('nodejs', 'c5fcc1e1-c7f8-4ada-bff0-d02efc015faf', 'seed', NULL),
	('node', 'c5fcc1e1-c7f8-4ada-bff0-d02efc015faf', 'seed', NULL),
	('node.js', 'c5fcc1e1-c7f8-4ada-bff0-d02efc015faf', 'seed', NULL),
	('pg', '8d8de275-232b-44ae-b914-eb66838deb1c', 'seed', NULL),
	('postgres', '8d8de275-232b-44ae-b914-eb66838deb1c', 'seed', NULL),
	('postgresql', '8d8de275-232b-44ae-b914-eb66838deb1c', 'seed', NULL),
	('redis', 'd1df79ec-5a3c-4dd3-904b-12ae16889a2d', 'seed', NULL),
	('pgvector', '24133319-d51c-4511-bbd4-c0a5fff14a94', 'seed', NULL),
	('docker', '0312d0a4-366a-4599-9232-607659c48256', 'seed', NULL),
	('k8s', '6dff889d-0a41-484b-8b01-3fb307892a83', 'seed', NULL),
	('kubernetes', '6dff889d-0a41-484b-8b01-3fb307892a83', 'seed', NULL),
	('helm', '5c1cbaad-41b0-415d-ac2f-ead2b35395a2', 'seed', NULL),
	('tf', '856ea403-d871-4f44-866c-7d26b9f43ce2', 'seed', NULL),
	('terraform', '856ea403-d871-4f44-866c-7d26b9f43ce2', 'seed', NULL),
	('aws-cdk-lib', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'seed', NULL),
	('cdk', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'seed', NULL),
	('aws_cdk', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'seed', NULL),
	('aws-cdk', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'seed', NULL),
	('lambda', 'c226daa8-7036-40d4-9583-e4713186a392', 'seed', NULL),
	('aws-lambda', 'c226daa8-7036-40d4-9583-e4713186a392', 'seed', NULL),
	('aws-s3', '8666d9cb-6bbc-42dd-90ca-017ea9f6a161', 'seed', NULL),
	('s3', '8666d9cb-6bbc-42dd-90ca-017ea9f6a161', 'seed', NULL),
	('rds', '68550c3e-59fd-4efc-9b37-0a9d9987148f', 'seed', NULL),
	('amazon-bedrock', '4c2ef82e-bc99-42f0-8035-58343a5307ed', 'seed', NULL),
	('bedrock', '4c2ef82e-bc99-42f0-8035-58343a5307ed', 'seed', NULL),
	('gha', 'd36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', 'seed', NULL),
	('github-actions', 'd36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', 'seed', NULL),
	('jest', '7e4fc267-99e3-48d1-838f-6f8938764570', 'seed', NULL),
	('prom-client', 'ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'seed', NULL),
	('prometheus', 'ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'seed', NULL),
	('grafana', 'b779a20b-ee53-46b1-a262-147f929585c1', 'seed', NULL),
	('bash', '0cbcd6aa-a410-4611-a0f6-6c438f572955', 'seed-035', NULL),
	('shell', '0cbcd6aa-a410-4611-a0f6-6c438f572955', 'seed-035', NULL),
	('sh', '0cbcd6aa-a410-4611-a0f6-6c438f572955', 'seed-035', NULL),
	('bun', '363b7f4b-2ae6-4e41-934f-e6a7887a6ef5', 'seed-035', NULL),
	('yarn', '2a5fa37f-f0ce-4f95-8693-ce669bf520c5', 'seed-035', NULL),
	('npm', 'edb8ceea-8b41-4e8c-9510-51bec681dd4c', 'seed-035', NULL),
	('esbuild', '200eeba0-a018-4c9e-94ab-773a37175124', 'seed-035', NULL),
	('vite', 'f855dbd1-e506-4744-896c-1adfa39b7e59', 'seed-035', NULL),
	('tailwindcss', '19115c4d-afa3-4e1e-9b45-840efbe0290a', 'seed-035', NULL),
	('tailwind', '19115c4d-afa3-4e1e-9b45-840efbe0290a', 'seed-035', NULL),
	('tailwind css', '19115c4d-afa3-4e1e-9b45-840efbe0290a', 'seed-035', NULL),
	('framer-motion', 'a12ba4a6-d825-4961-b066-e4ef9a5d93f3', 'seed-035', NULL),
	('framer motion', 'a12ba4a6-d825-4961-b066-e4ef9a5d93f3', 'seed-035', NULL),
	('motion', 'a12ba4a6-d825-4961-b066-e4ef9a5d93f3', 'seed-035', NULL),
	('hono', '8e0b7e05-cbad-40aa-8f97-fd261d15ef65', 'seed-035', NULL),
	('vitest', '2fae2ca6-3ad9-4c1f-9471-e860d587d93b', 'seed-035', NULL),
	('dynamodb', 'd3eadbab-146a-4861-8312-9165e7884758', 'seed-035', NULL),
	('aws dynamodb', 'd3eadbab-146a-4861-8312-9165e7884758', 'seed-035', NULL),
	('amazon dynamodb', 'd3eadbab-146a-4861-8312-9165e7884758', 'seed-035', NULL),
	('pgbouncer', 'f5b030f3-c70b-46c5-83e7-19265ff18d27', 'seed-035', NULL),
	('argocd', 'ba627436-8c09-448a-bdcd-5fb6bcc564de', 'seed-035', NULL),
	('argo cd', 'ba627436-8c09-448a-bdcd-5fb6bcc564de', 'seed-035', NULL),
	('argo-cd', 'ba627436-8c09-448a-bdcd-5fb6bcc564de', 'seed-035', NULL),
	('argo', 'ba627436-8c09-448a-bdcd-5fb6bcc564de', 'seed-035', NULL),
	('argocd cli', 'ba627436-8c09-448a-bdcd-5fb6bcc564de', 'seed-035', NULL),
	('argo rollouts', '904b9a8f-672b-45e5-b75f-069c91087437', 'seed-035', NULL),
	('argo-rollouts', '904b9a8f-672b-45e5-b75f-069c91087437', 'seed-035', NULL),
	('argoproj', '904b9a8f-672b-45e5-b75f-069c91087437', 'seed-035', NULL),
	('argocd image updater', '3be7d8a0-da17-4fcc-8309-f5f4371e5583', 'seed-035', NULL),
	('argocd-image-updater', '3be7d8a0-da17-4fcc-8309-f5f4371e5583', 'seed-035', NULL),
	('karpenter', '01491811-32ac-49b4-995d-45eda776d77a', 'seed-035', NULL),
	('cluster autoscaler', 'f81f1478-27b8-43cc-bd17-62e00cff31ee', 'seed-035', NULL),
	('cluster-autoscaler', 'f81f1478-27b8-43cc-bd17-62e00cff31ee', 'seed-035', NULL),
	('calico', '8bb1e944-dd6c-41aa-8555-fd9c2e1b76b3', 'seed-035', NULL),
	('cert-manager', '0a37d163-2892-463b-bbbd-10b9e50caad6', 'seed-035', NULL),
	('cert manager', '0a37d163-2892-463b-bbbd-10b9e50caad6', 'seed-035', NULL),
	('external-secrets', '43236e21-7fbe-44ef-8fd1-aef2ce00e977', 'seed-035', NULL),
	('external secrets operator', '43236e21-7fbe-44ef-8fd1-aef2ce00e977', 'seed-035', NULL),
	('external secrets', '43236e21-7fbe-44ef-8fd1-aef2ce00e977', 'seed-035', NULL),
	('eso', '43236e21-7fbe-44ef-8fd1-aef2ce00e977', 'seed-035', NULL),
	('clustersecretstore', '43236e21-7fbe-44ef-8fd1-aef2ce00e977', 'seed-035', NULL),
	('traefik', 'a206597e-8f3c-44fd-b776-21b0403d0daa', 'seed-035', NULL),
	('metrics-server', 'b1b855ac-303e-4b19-8158-e43405003c9b', 'seed-035', NULL),
	('metrics server', 'b1b855ac-303e-4b19-8158-e43405003c9b', 'seed-035', NULL),
	('aws load balancer controller', 'a824f840-2286-4935-bfe2-04cbfeb91fc3', 'seed-035', NULL),
	('aws-load-balancer-controller', 'a824f840-2286-4935-bfe2-04cbfeb91fc3', 'seed-035', NULL),
	('alb ingress controller', 'a824f840-2286-4935-bfe2-04cbfeb91fc3', 'seed-035', NULL),
	('crossplane', 'e88a9556-2d75-47a5-a32b-0d1e599e4fc8', 'seed-035', NULL),
	('aws upbound provider', 'e88a9556-2d75-47a5-a32b-0d1e599e4fc8', 'seed-035', NULL),
	('aws upbound', 'e88a9556-2d75-47a5-a32b-0d1e599e4fc8', 'seed-035', NULL),
	('ansible', 'deeb9709-a364-4358-b369-c5893983f032', 'seed-035', NULL),
	('cdk-nag', '037b94d8-7251-43c9-b7ea-4d3d2c55301e', 'seed-035', NULL),
	('cdk nag', '037b94d8-7251-43c9-b7ea-4d3d2c55301e', 'seed-035', NULL),
	('checkov', 'b6117e7b-e677-4f7b-94b3-f80bbaa694b8', 'seed-035', NULL),
	('headlamp', 'e6953be1-d805-4246-ab56-e453cb365953', 'seed-035', NULL),
	('loki', '1fb98f0e-0224-4544-a008-5894777e5d3f', 'seed-035', NULL),
	('grafana loki', '1fb98f0e-0224-4544-a008-5894777e5d3f', 'seed-035', NULL),
	('alloy', 'c586a5f6-75dc-416c-b052-2f44e07e1d72', 'seed-035', NULL),
	('grafana alloy', 'c586a5f6-75dc-416c-b052-2f44e07e1d72', 'seed-035', NULL),
	('pyroscope', '8d1a3408-94c8-4e3f-86d1-1416c09f92ab', 'seed-035', NULL),
	('grafana pyroscope', '8d1a3408-94c8-4e3f-86d1-1416c09f92ab', 'seed-035', NULL),
	('alertmanager', '6c16b2e8-c89b-4957-aacf-258193349203', 'seed-035', NULL),
	('opencost', 'fd2068e3-12eb-4779-b51b-e2bdf023d555', 'seed-035', NULL),
	('cloudwatch', '2bddb010-9611-4452-9b00-e09e3482e615', 'seed-035', NULL),
	('aws cloudwatch', '2bddb010-9611-4452-9b00-e09e3482e615', 'seed-035', NULL),
	('amazon cloudwatch', '2bddb010-9611-4452-9b00-e09e3482e615', 'seed-035', NULL),
	('aws cloudwatch logs', '2bddb010-9611-4452-9b00-e09e3482e615', 'seed-035', NULL),
	('cloudwatch logs', '2bddb010-9611-4452-9b00-e09e3482e615', 'seed-035', NULL),
	('cloudwatch agent', '2bddb010-9611-4452-9b00-e09e3482e615', 'seed-035', NULL),
	('ec2', '777f685a-21e0-4f04-b1bf-77eafc95627a', 'seed-035', NULL),
	('aws ec2', '777f685a-21e0-4f04-b1bf-77eafc95627a', 'seed-035', NULL),
	('amazon ec2', '777f685a-21e0-4f04-b1bf-77eafc95627a', 'seed-035', NULL),
	('eks', '84344664-49ea-4e4f-98a7-cffcd6602b3c', 'seed-035', NULL),
	('aws eks', '84344664-49ea-4e4f-98a7-cffcd6602b3c', 'seed-035', NULL),
	('amazon eks', '84344664-49ea-4e4f-98a7-cffcd6602b3c', 'seed-035', NULL),
	('ecr', '28677dd3-5471-43ef-9a34-b198e05618ba', 'seed-035', NULL),
	('aws ecr', '28677dd3-5471-43ef-9a34-b198e05618ba', 'seed-035', NULL),
	('amazon ecr', '28677dd3-5471-43ef-9a34-b198e05618ba', 'seed-035', NULL),
	('ecs', 'ba8d4087-9e1f-44b2-ba7b-364a06b2b343', 'seed-035', NULL),
	('aws ecs', 'ba8d4087-9e1f-44b2-ba7b-364a06b2b343', 'seed-035', NULL),
	('ebs', 'a1dd170e-a3f6-4ba4-83b6-1415f7b2b39a', 'seed-035', NULL),
	('aws ebs', 'a1dd170e-a3f6-4ba4-83b6-1415f7b2b39a', 'seed-035', NULL),
	('aws ebs csi driver', 'a1dd170e-a3f6-4ba4-83b6-1415f7b2b39a', 'seed-035', NULL),
	('aws-ebs-csi-driver', 'a1dd170e-a3f6-4ba4-83b6-1415f7b2b39a', 'seed-035', NULL),
	('cloudfront', '7d802e80-eb84-4d7c-8cca-f1ac4c4fe66f', 'seed-035', NULL),
	('aws cloudfront', '7d802e80-eb84-4d7c-8cca-f1ac4c4fe66f', 'seed-035', NULL),
	('route53', '7c30a6e9-4b41-4ff4-8214-afe3f75e7955', 'seed-035', NULL),
	('aws route53', '7c30a6e9-4b41-4ff4-8214-afe3f75e7955', 'seed-035', NULL),
	('route 53', '7c30a6e9-4b41-4ff4-8214-afe3f75e7955', 'seed-035', NULL),
	('api gateway', 'cd2fffef-64c2-4e6f-8479-103ca85ff39d', 'seed-035', NULL),
	('aws api gateway', 'cd2fffef-64c2-4e6f-8479-103ca85ff39d', 'seed-035', NULL),
	('api gateway v2', 'cd2fffef-64c2-4e6f-8479-103ca85ff39d', 'seed-035', NULL),
	('vpc', 'ff1a362f-0371-4c17-81c0-d4ff70fc4728', 'seed-035', NULL),
	('aws vpc', 'ff1a362f-0371-4c17-81c0-d4ff70fc4728', 'seed-035', NULL),
	('alb', 'e0007f04-315b-4738-882c-7b35c09d9640', 'seed-035', NULL),
	('aws alb', 'e0007f04-315b-4738-882c-7b35c09d9640', 'seed-035', NULL),
	('nlb', 'e0007f04-315b-4738-882c-7b35c09d9640', 'seed-035', NULL),
	('aws nlb', 'e0007f04-315b-4738-882c-7b35c09d9640', 'seed-035', NULL),
	('elb', 'e0007f04-315b-4738-882c-7b35c09d9640', 'seed-035', NULL),
	('waf', '47b27f44-0643-4da3-8f04-1d3db7b634f4', 'seed-035', NULL),
	('aws waf', '47b27f44-0643-4da3-8f04-1d3db7b634f4', 'seed-035', NULL),
	('aws wafv2', '47b27f44-0643-4da3-8f04-1d3db7b634f4', 'seed-035', NULL),
	('iam', '2e7838ed-8e50-4edb-ad44-5e0014c788e6', 'seed-035', NULL),
	('aws iam', '2e7838ed-8e50-4edb-ad44-5e0014c788e6', 'seed-035', NULL),
	('kms', 'a3d411ea-04b9-4b3a-8ce5-e075d203008a', 'seed-035', NULL),
	('aws kms', 'a3d411ea-04b9-4b3a-8ce5-e075d203008a', 'seed-035', NULL),
	('secrets manager', '79fda348-2fee-4b73-8f67-8011d19a2cc5', 'seed-035', NULL),
	('aws secrets manager', '79fda348-2fee-4b73-8f67-8011d19a2cc5', 'seed-035', NULL),
	('aws-secretsmanager', '79fda348-2fee-4b73-8f67-8011d19a2cc5', 'seed-035', NULL),
	('aws secretsmanager', '79fda348-2fee-4b73-8f67-8011d19a2cc5', 'seed-035', NULL),
	('cognito', 'abab27bf-6275-4153-abc5-01981e1bfd3c', 'seed-035', NULL),
	('amazon cognito', 'abab27bf-6275-4153-abc5-01981e1bfd3c', 'seed-035', NULL),
	('aws cognito', 'abab27bf-6275-4153-abc5-01981e1bfd3c', 'seed-035', NULL),
	('cognito identity provider', 'abab27bf-6275-4153-abc5-01981e1bfd3c', 'seed-035', NULL),
	('ssm', '020923cf-6df8-4f64-8fdc-c33d9fda4401', 'seed-035', NULL),
	('aws ssm', '020923cf-6df8-4f64-8fdc-c33d9fda4401', 'seed-035', NULL),
	('aws-ssm', '020923cf-6df8-4f64-8fdc-c33d9fda4401', 'seed-035', NULL),
	('aws systems manager', '020923cf-6df8-4f64-8fdc-c33d9fda4401', 'seed-035', NULL),
	('aws ssm parameter store', '020923cf-6df8-4f64-8fdc-c33d9fda4401', 'seed-035', NULL),
	('aws parameter store', '020923cf-6df8-4f64-8fdc-c33d9fda4401', 'seed-035', NULL),
	('sts', '1397680c-c16e-476d-8546-348db6a83bf1', 'seed-035', NULL),
	('aws sts', '1397680c-c16e-476d-8546-348db6a83bf1', 'seed-035', NULL),
	('sqs', 'c64ead6e-df11-48a7-9be2-ebc560ef9b04', 'seed-035', NULL),
	('aws sqs', 'c64ead6e-df11-48a7-9be2-ebc560ef9b04', 'seed-035', NULL),
	('sns', '34f178a2-a5e9-4b67-9a54-4dc2fd26f828', 'seed-035', NULL),
	('aws sns', '34f178a2-a5e9-4b67-9a54-4dc2fd26f828', 'seed-035', NULL),
	('amazon sns', '34f178a2-a5e9-4b67-9a54-4dc2fd26f828', 'seed-035', NULL),
	('eventbridge', 'b03fc72a-edf3-4524-bb4a-99049e8fa654', 'seed-035', NULL),
	('aws eventbridge', 'b03fc72a-edf3-4524-bb4a-99049e8fa654', 'seed-035', NULL),
	('step functions', 'db44b506-a32d-43e6-8218-853a9e12a59d', 'seed-035', NULL),
	('aws step functions', 'db44b506-a32d-43e6-8218-853a9e12a59d', 'seed-035', NULL),
	('firehose', 'a7a86994-e509-42c8-82ea-5cb2fd4b61ad', 'seed-035', NULL),
	('aws firehose', 'a7a86994-e509-42c8-82ea-5cb2fd4b61ad', 'seed-035', NULL),
	('textract', 'e523529c-e2b2-45a3-8c46-28d5a041d575', 'seed-035', NULL),
	('aws textract', 'e523529c-e2b2-45a3-8c46-28d5a041d575', 'seed-035', NULL),
	('amazon textract', 'e523529c-e2b2-45a3-8c46-28d5a041d575', 'seed-035', NULL),
	('cost explorer', '7fcf786f-82e5-40bf-a0c3-45674459bc47', 'seed-035', NULL),
	('aws cost explorer', '7fcf786f-82e5-40bf-a0c3-45674459bc47', 'seed-035', NULL),
	('cloudformation', '0f7c7058-b752-4048-a59f-b2139420b71d', 'seed-035', NULL),
	('aws cloudformation', '0f7c7058-b752-4048-a59f-b2139420b71d', 'seed-035', NULL),
	('cloudtrail', 'ec113232-c466-41c5-ad65-aed497c425fb', 'seed-035', NULL),
	('aws cloudtrail', 'ec113232-c466-41c5-ad65-aed497c425fb', 'seed-035', NULL),
	('aws backup', '3dc46ecd-d389-46ae-a50c-888eeb726429', 'seed-035', NULL),
	('aws sdk', '70a00682-2ac7-42f8-89d2-451fe0ae5780', 'seed-035', NULL),
	('aws-sdk', '70a00682-2ac7-42f8-89d2-451fe0ae5780', 'seed-035', NULL),
	('aws sdk v3', '70a00682-2ac7-42f8-89d2-451fe0ae5780', 'seed-035', NULL),
	('aws sdks', '70a00682-2ac7-42f8-89d2-451fe0ae5780', 'seed-035', NULL),
	('anthropic', '71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'seed-035', NULL),
	('claude', '71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'seed-035', NULL),
	('anthropic claude', '71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'seed-035', NULL),
	('claude haiku', '71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'seed-035', NULL),
	('claude sonnet', '71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'seed-035', NULL),
	('boto3', '4d6f8b97-d3fd-4d97-9f2c-579709343397', 'seed-035', NULL);
INSERT INTO public.technology_aliases (alias, technology_id, source, prose_safe) VALUES
	('jwt', '7e8a72df-4c3e-4f7a-bffa-6b08358e202e', 'seed-035', NULL),
	('bearer jwt', '7e8a72df-4c3e-4f7a-bffa-6b08358e202e', 'seed-035', NULL),
	('json web tokens', '7e8a72df-4c3e-4f7a-bffa-6b08358e202e', 'seed-035', NULL),
	('bcrypt', 'c91e8384-1769-4110-94a9-a942a0dfa92d', 'seed-035', NULL),
	('zod', '77ab3f2f-92c0-47e4-bba4-3b32b68d506b', 'seed-035', NULL),
	('opentelemetry', 'af11974b-81f4-4bd6-933b-36e4c6c9d45e', 'seed-035', NULL),
	('otel', 'af11974b-81f4-4bd6-933b-36e4c6c9d45e', 'seed-035', NULL),
	('adot', 'af11974b-81f4-4bd6-933b-36e4c6c9d45e', 'seed-035', NULL),
	('grpc', '5bba8d6b-18cd-4c90-8eb1-8ea5a6a0d209', 'seed-035', NULL),
	('graphql', '16940660-562d-438c-a68d-a1552f708267', 'seed-035', NULL),
	('rest', 'adef431c-c46b-4f7d-92a7-999cef4c7d58', 'seed-035', NULL),
	('networkpolicy', 'c56aaefa-da64-49b1-a21c-8142af63634b', 'seed-060', NULL),
	('k8s_networkpolicy', 'c56aaefa-da64-49b1-a21c-8142af63634b', 'seed-060', NULL),
	('rbac', '2ce5aa03-4268-4b3a-989d-f79b7e4175e2', 'seed-060', NULL),
	('k8s_rbac', '2ce5aa03-4268-4b3a-989d-f79b7e4175e2', 'seed-060', NULL),
	('openai', '01f9467c-f532-4baf-9514-f961ee204618', 'transfer-seed', false),
	('chat gpt', '893ae7fd-82a1-4f14-a88d-c18e9073fa12', 'transfer-seed', false),
	('chatgpt', '893ae7fd-82a1-4f14-a88d-c18e9073fa12', 'transfer-seed', false),
	('codex', 'ae380160-935e-43ae-8135-c078338a6c6e', 'transfer-seed', false),
	('openai gpt', '707a2445-9e0a-4931-9d02-d01608dc5c3a', 'transfer-seed', false),
	('gpt-4o', '707a2445-9e0a-4931-9d02-d01608dc5c3a', 'transfer-seed', false),
	('gpt-4', '707a2445-9e0a-4931-9d02-d01608dc5c3a', 'transfer-seed', false),
	('gpt', '707a2445-9e0a-4931-9d02-d01608dc5c3a', 'transfer-seed', false),
	('amazon titan', '0d82cf7b-0c2d-44d3-80f8-4f021e83bde3', 'transfer-seed', false),
	('titan', '0d82cf7b-0c2d-44d3-80f8-4f021e83bde3', 'transfer-seed', false),
	('claude code', '96c260b2-ecd8-4690-af73-736eddf85a9f', 'transfer-seed', false),
	('amazon web services', '8663cfc2-ad1e-4140-a54c-64eacab34545', 'transfer-seed', false),
	('aws', '8663cfc2-ad1e-4140-a54c-64eacab34545', 'transfer-seed', false),
	('self-hosted cluster', '90af3a2d-7623-4832-95df-40491f614f61', 'k8s-succession-seed', false),
	('self-managed k8s', '90af3a2d-7623-4832-95df-40491f614f61', 'k8s-succession-seed', false),
	('self-hosted k8s', '90af3a2d-7623-4832-95df-40491f614f61', 'k8s-succession-seed', false),
	('self-managed kubernetes', '90af3a2d-7623-4832-95df-40491f614f61', 'k8s-succession-seed', false),
	('self hosted kubernetes', '90af3a2d-7623-4832-95df-40491f614f61', 'k8s-succession-seed', false),
	('self-hosted kubernetes', '90af3a2d-7623-4832-95df-40491f614f61', 'k8s-succession-seed', false),
	('kubeadm cluster', '64f877f9-8219-48b3-ad50-fab61077bd11', 'k8s-succession-seed', false),
	('kube-adm', '64f877f9-8219-48b3-ad50-fab61077bd11', 'k8s-succession-seed', false),
	('kubeadm', '64f877f9-8219-48b3-ad50-fab61077bd11', 'k8s-succession-seed', false),
	('google kubernetes engine', '55878d5e-6111-4f1e-b5ee-208c47437596', 'jd_transfer_seed', NULL),
	('gke', '55878d5e-6111-4f1e-b5ee-208c47437596', 'jd_transfer_seed', NULL),
	('azure kubernetes service', '65ad88f5-4828-448a-9592-bb9524425990', 'jd_transfer_seed', NULL),
	('aks', '65ad88f5-4828-448a-9592-bb9524425990', 'jd_transfer_seed', NULL),
	('vertexai', 'a5e84a6d-43eb-4c54-b295-7ad9d7cc49a6', 'jd_transfer_seed', NULL),
	('vertex ai', 'a5e84a6d-43eb-4c54-b295-7ad9d7cc49a6', 'jd_transfer_seed', NULL),
	('google gemini', '78756163-8e83-497a-be1d-c8a76851eedf', 'jd_transfer_seed', NULL),
	('gemini', '78756163-8e83-497a-be1d-c8a76851eedf', 'jd_transfer_seed', NULL),
	('azure openai', 'beaee165-bc42-4211-93be-56a0388337de', 'jd_transfer_seed', NULL),
	('pinecone', 'dffcefed-feaa-47e5-919e-46bb90ca6864', 'jd_transfer_seed', NULL),
	('weaviate', '300e9608-6370-4d02-a794-36a52567073c', 'jd_transfer_seed', NULL),
	('qdrant', '6cbbae2f-b83d-427e-9470-ed0b04994044', 'jd_transfer_seed', NULL),
	('jenkins', 'fddb360e-e805-44d2-98c6-396597fb8d10', 'jd_transfer_seed', NULL),
	('gitlab-ci', '334566d1-50a4-4897-a988-7a7dc6ddc72c', 'jd_transfer_seed', NULL),
	('gitlab ci', '334566d1-50a4-4897-a988-7a7dc6ddc72c', 'jd_transfer_seed', NULL),
	('circle ci', '339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'jd_transfer_seed', NULL),
	('circleci', '339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'jd_transfer_seed', NULL),
	('pulumi', '9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', 'jd_transfer_seed', NULL),
	('apache kafka', 'a338f492-2184-4ee2-8f14-82cec66553ce', 'jd_transfer_seed', NULL),
	('kafka', 'a338f492-2184-4ee2-8f14-82cec66553ce', 'jd_transfer_seed', NULL),
	('rabbitmq', '323c1d23-42ed-43f2-80e3-c91b5558e03d', 'jd_transfer_seed', NULL),
	('datadog', '68236a3e-52ee-4af4-b174-66d5d5f40044', 'jd_transfer_seed', NULL),
	('new relic', '4ba07d60-3b87-4b64-b400-e60740c9eee7', 'jd_transfer_seed', NULL),
	('langgraph', 'f904ecc3-c0ed-458b-afcd-2651260e163d', 'jd_transfer_seed', NULL),
	('crew ai', '1dd14194-74d7-40e3-bca9-128f0dd45f8c', 'jd_transfer_seed', NULL),
	('crewai', '1dd14194-74d7-40e3-bca9-128f0dd45f8c', 'jd_transfer_seed', NULL),
	('llama index', 'f7ba7e4b-3faf-4fae-b8d8-020ab1ae8b0f', 'jd_transfer_seed', NULL),
	('llamaindex', 'f7ba7e4b-3faf-4fae-b8d8-020ab1ae8b0f', 'jd_transfer_seed', NULL),
	('podman', '4b89f494-4d40-4c88-b7b8-f6f57113c280', NULL, NULL),
	('swarm mode', 'b5021bed-bff7-477e-8916-7a93a18043b3', NULL, NULL),
	('docker swarm', 'b5021bed-bff7-477e-8916-7a93a18043b3', NULL, NULL),
	('docker-compose', '93e6cc3d-91d7-4de6-b054-a224f7573400', NULL, NULL),
	('docker compose', '93e6cc3d-91d7-4de6-b054-a224f7573400', NULL, NULL),
	('php', 'af1b5a4a-8e9d-4b1a-87c2-b8de8215dc8e', NULL, NULL),
	('hacklang', '6c46b0e8-9d89-49ea-9937-901a6bf3fcb5', NULL, NULL),
	('hack', '6c46b0e8-9d89-49ea-9937-901a6bf3fcb5', NULL, NULL),
	('azure cloud', '0fd17e75-5d29-4592-b2fd-bd87208322fe', 'transfer_class_seed', NULL),
	('microsoft azure', '0fd17e75-5d29-4592-b2fd-bd87208322fe', 'transfer_class_seed', NULL),
	('azure', '0fd17e75-5d29-4592-b2fd-bd87208322fe', 'transfer_class_seed', NULL),
	('google cloud platform', 'd9b9bb3c-8865-4b3c-a5e6-b2458afcf207', 'transfer_class_seed', NULL),
	('google cloud', 'd9b9bb3c-8865-4b3c-a5e6-b2458afcf207', 'transfer_class_seed', NULL),
	('gcp', 'd9b9bb3c-8865-4b3c-a5e6-b2458afcf207', 'transfer_class_seed', NULL),
	('mongo db', 'ec16feec-69d8-4331-83cc-668a5da2880d', 'transfer_class_seed', NULL),
	('mongo', 'ec16feec-69d8-4331-83cc-668a5da2880d', 'transfer_class_seed', NULL),
	('mongodb', 'ec16feec-69d8-4331-83cc-668a5da2880d', 'transfer_class_seed', NULL),
	('aws documentdb', '34046de5-991f-438d-bc73-a6a1d00fce15', 'transfer_class_seed', NULL),
	('amazon documentdb', '34046de5-991f-438d-bc73-a6a1d00fce15', 'transfer_class_seed', NULL),
	('documentdb', '34046de5-991f-438d-bc73-a6a1d00fce15', 'transfer_class_seed', NULL),
	('hashicorp vault', 'cd03e172-ceef-4fb5-8afe-bb305fefda00', 'transfer_class_seed', NULL),
	('vault', 'cd03e172-ceef-4fb5-8afe-bb305fefda00', 'transfer_class_seed', NULL),
	('azure-key-vault', '3c2a43de-35f1-418e-b1ed-fb3c07654ac5', 'transfer_class_seed', NULL),
	('azure key vault', '3c2a43de-35f1-418e-b1ed-fb3c07654ac5', 'transfer_class_seed', NULL),
	('azure bicep', 'c9db78a8-3d89-4e3f-8046-9441edb6eb79', 'transfer_class_seed', NULL),
	('bicep', 'c9db78a8-3d89-4e3f-8046-9441edb6eb79', 'transfer_class_seed', NULL);


--
-- Data for Name: technology_candidates; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: technology_evidence; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: technology_parity_runs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: technology_relationships; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.technology_relationships (from_id, to_id, kind, transfer_class, transfer_tier, transfer_basis) VALUES
	('4c2ef82e-bc99-42f0-8035-58343a5307ed', '8663cfc2-ad1e-4140-a54c-64eacab34545', 'part_of', NULL, NULL, NULL),
	('ff1a362f-0371-4c17-81c0-d4ff70fc4728', '8663cfc2-ad1e-4140-a54c-64eacab34545', 'part_of', NULL, NULL, NULL),
	('71fe7b42-c2f9-4c71-afc9-797f59d9c353', '4c2ef82e-bc99-42f0-8035-58343a5307ed', 'runs_on', NULL, NULL, NULL),
	('0d82cf7b-0c2d-44d3-80f8-4f021e83bde3', '4c2ef82e-bc99-42f0-8035-58343a5307ed', 'runs_on', NULL, NULL, NULL),
	('893ae7fd-82a1-4f14-a88d-c18e9073fa12', '01f9467c-f532-4baf-9514-f961ee204618', 'runs_on', NULL, NULL, NULL),
	('ae380160-935e-43ae-8135-c078338a6c6e', '01f9467c-f532-4baf-9514-f961ee204618', 'runs_on', NULL, NULL, NULL),
	('707a2445-9e0a-4931-9d02-d01608dc5c3a', '01f9467c-f532-4baf-9514-f961ee204618', 'runs_on', NULL, NULL, NULL),
	('71fe7b42-c2f9-4c71-afc9-797f59d9c353', '01f9467c-f532-4baf-9514-f961ee204618', 'related_to', NULL, NULL, NULL),
	('01f9467c-f532-4baf-9514-f961ee204618', '71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'related_to', NULL, NULL, NULL),
	('4c2ef82e-bc99-42f0-8035-58343a5307ed', '01f9467c-f532-4baf-9514-f961ee204618', 'related_to', NULL, NULL, NULL),
	('01f9467c-f532-4baf-9514-f961ee204618', '4c2ef82e-bc99-42f0-8035-58343a5307ed', 'related_to', NULL, NULL, NULL),
	('71fe7b42-c2f9-4c71-afc9-797f59d9c353', '707a2445-9e0a-4931-9d02-d01608dc5c3a', 'related_to', NULL, NULL, NULL),
	('707a2445-9e0a-4931-9d02-d01608dc5c3a', '71fe7b42-c2f9-4c71-afc9-797f59d9c353', 'related_to', NULL, NULL, NULL),
	('96c260b2-ecd8-4690-af73-736eddf85a9f', 'ae380160-935e-43ae-8135-c078338a6c6e', 'related_to', NULL, NULL, NULL),
	('ae380160-935e-43ae-8135-c078338a6c6e', '96c260b2-ecd8-4690-af73-736eddf85a9f', 'related_to', NULL, NULL, NULL),
	('0d82cf7b-0c2d-44d3-80f8-4f021e83bde3', '707a2445-9e0a-4931-9d02-d01608dc5c3a', 'related_to', NULL, NULL, NULL),
	('707a2445-9e0a-4931-9d02-d01608dc5c3a', '0d82cf7b-0c2d-44d3-80f8-4f021e83bde3', 'related_to', NULL, NULL, NULL),
	('84344664-49ea-4e4f-98a7-cffcd6602b3c', '90af3a2d-7623-4832-95df-40491f614f61', 'succeeds', NULL, NULL, NULL),
	('84344664-49ea-4e4f-98a7-cffcd6602b3c', '64f877f9-8219-48b3-ad50-fab61077bd11', 'succeeds', NULL, NULL, NULL),
	('64f877f9-8219-48b3-ad50-fab61077bd11', '90af3a2d-7623-4832-95df-40491f614f61', 'implements', NULL, NULL, NULL),
	('4486cd9b-2db4-4ac4-ae5d-eccb1b47eaa1', '1ff8e71d-a2da-4e2c-8834-cec9c01ede86', 'related_to', NULL, NULL, NULL),
	('a5e84a6d-43eb-4c54-b295-7ad9d7cc49a6', '4c2ef82e-bc99-42f0-8035-58343a5307ed', 'related_to', NULL, NULL, NULL),
	('af11974b-81f4-4bd6-933b-36e4c6c9d45e', 'ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'related_to', NULL, NULL, NULL),
	('856ea403-d871-4f44-866c-7d26b9f43ce2', 'deeb9709-a364-4358-b369-c5893983f032', 'related_to', NULL, NULL, NULL),
	('b779a20b-ee53-46b1-a262-147f929585c1', '1fb98f0e-0224-4544-a008-5894777e5d3f', 'related_to', NULL, NULL, NULL),
	('beaee165-bc42-4211-93be-56a0388337de', '01f9467c-f532-4baf-9514-f961ee204618', 'related_to', NULL, NULL, NULL),
	('84344664-49ea-4e4f-98a7-cffcd6602b3c', '55878d5e-6111-4f1e-b5ee-208c47437596', 'related_to', NULL, NULL, NULL),
	('55878d5e-6111-4f1e-b5ee-208c47437596', '65ad88f5-4828-448a-9592-bb9524425990', 'related_to', NULL, NULL, NULL),
	('78756163-8e83-497a-be1d-c8a76851eedf', 'a5e84a6d-43eb-4c54-b295-7ad9d7cc49a6', 'related_to', NULL, NULL, NULL),
	('24133319-d51c-4511-bbd4-c0a5fff14a94', 'dffcefed-feaa-47e5-919e-46bb90ca6864', 'related_to', NULL, NULL, NULL),
	('dffcefed-feaa-47e5-919e-46bb90ca6864', '300e9608-6370-4d02-a794-36a52567073c', 'related_to', NULL, NULL, NULL),
	('300e9608-6370-4d02-a794-36a52567073c', '6cbbae2f-b83d-427e-9470-ed0b04994044', 'related_to', NULL, NULL, NULL),
	('a338f492-2184-4ee2-8f14-82cec66553ce', '323c1d23-42ed-43f2-80e3-c91b5558e03d', 'related_to', NULL, NULL, NULL),
	('68236a3e-52ee-4af4-b174-66d5d5f40044', '4ba07d60-3b87-4b64-b400-e60740c9eee7', 'related_to', NULL, NULL, NULL),
	('f904ecc3-c0ed-458b-afcd-2651260e163d', '1dd14194-74d7-40e3-bca9-128f0dd45f8c', 'related_to', NULL, NULL, NULL),
	('1dd14194-74d7-40e3-bca9-128f0dd45f8c', 'f7ba7e4b-3faf-4fae-b8d8-020ab1ae8b0f', 'related_to', NULL, NULL, NULL),
	('93e6cc3d-91d7-4de6-b054-a224f7573400', '0312d0a4-366a-4599-9232-607659c48256', 'part_of', NULL, NULL, NULL),
	('4b89f494-4d40-4c88-b7b8-f6f57113c280', '0312d0a4-366a-4599-9232-607659c48256', 'related_to', NULL, NULL, NULL),
	('84344664-49ea-4e4f-98a7-cffcd6602b3c', '6dff889d-0a41-484b-8b01-3fb307892a83', 'implements', NULL, NULL, NULL),
	('856ea403-d871-4f44-866c-7d26b9f43ce2', 'c9db78a8-3d89-4e3f-8046-9441edb6eb79', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('856ea403-d871-4f44-866c-7d26b9f43ce2', '9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('856ea403-d871-4f44-866c-7d26b9f43ce2', '0f7c7058-b752-4048-a59f-b2139420b71d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('856ea403-d871-4f44-866c-7d26b9f43ce2', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'c9db78a8-3d89-4e3f-8046-9441edb6eb79', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('45c62614-9c1c-4f97-a5a2-0ac089fe6aac', '9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('45c62614-9c1c-4f97-a5a2-0ac089fe6aac', '0f7c7058-b752-4048-a59f-b2139420b71d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('45c62614-9c1c-4f97-a5a2-0ac089fe6aac', '856ea403-d871-4f44-866c-7d26b9f43ce2', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('0f7c7058-b752-4048-a59f-b2139420b71d', 'c9db78a8-3d89-4e3f-8046-9441edb6eb79', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('0f7c7058-b752-4048-a59f-b2139420b71d', '9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('0f7c7058-b752-4048-a59f-b2139420b71d', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('0f7c7058-b752-4048-a59f-b2139420b71d', '856ea403-d871-4f44-866c-7d26b9f43ce2', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', 'c9db78a8-3d89-4e3f-8046-9441edb6eb79', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', '0f7c7058-b752-4048-a59f-b2139420b71d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', '856ea403-d871-4f44-866c-7d26b9f43ce2', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('c9db78a8-3d89-4e3f-8046-9441edb6eb79', '9256b5b7-2fd1-456c-a8c5-26fd2a45da3d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('c9db78a8-3d89-4e3f-8046-9441edb6eb79', '0f7c7058-b752-4048-a59f-b2139420b71d', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('c9db78a8-3d89-4e3f-8046-9441edb6eb79', '45c62614-9c1c-4f97-a5a2-0ac089fe6aac', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('c9db78a8-3d89-4e3f-8046-9441edb6eb79', '856ea403-d871-4f44-866c-7d26b9f43ce2', 'related_to', 'iac-declarative', 'full', 'Declarative infrastructure-as-code: resource modelling, state, plan/apply discipline transfer directly'),
	('d36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', '339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('d36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', 'fddb360e-e805-44d2-98c6-396597fb8d10', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('d36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', '334566d1-50a4-4897-a988-7a7dc6ddc72c', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('fddb360e-e805-44d2-98c6-396597fb8d10', '339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('fddb360e-e805-44d2-98c6-396597fb8d10', '334566d1-50a4-4897-a988-7a7dc6ddc72c', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('fddb360e-e805-44d2-98c6-396597fb8d10', 'd36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('334566d1-50a4-4897-a988-7a7dc6ddc72c', '339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('334566d1-50a4-4897-a988-7a7dc6ddc72c', 'fddb360e-e805-44d2-98c6-396597fb8d10', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('334566d1-50a4-4897-a988-7a7dc6ddc72c', 'd36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'fddb360e-e805-44d2-98c6-396597fb8d10', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('339dc25d-0092-4ed1-ab67-e40a05d6bca6', '334566d1-50a4-4897-a988-7a7dc6ddc72c', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('339dc25d-0092-4ed1-ab67-e40a05d6bca6', 'd36cb450-2dfd-4c32-a2ad-fc3c63dfeb28', 'related_to', 'ci-pipelines', 'full', 'Pipeline-as-code CI: stages, triggers, secrets and artefact flows transfer directly'),
	('6dff889d-0a41-484b-8b01-3fb307892a83', 'ba8d4087-9e1f-44b2-ba7b-364a06b2b343', 'related_to', 'container-orchestration', 'full', 'Container scheduling and service orchestration concepts transfer directly'),
	('6dff889d-0a41-484b-8b01-3fb307892a83', 'b5021bed-bff7-477e-8916-7a93a18043b3', 'related_to', 'container-orchestration', 'full', 'Container scheduling and service orchestration concepts transfer directly'),
	('ba8d4087-9e1f-44b2-ba7b-364a06b2b343', 'b5021bed-bff7-477e-8916-7a93a18043b3', 'related_to', 'container-orchestration', 'full', 'Container scheduling and service orchestration concepts transfer directly'),
	('ba8d4087-9e1f-44b2-ba7b-364a06b2b343', '6dff889d-0a41-484b-8b01-3fb307892a83', 'related_to', 'container-orchestration', 'full', 'Container scheduling and service orchestration concepts transfer directly'),
	('b5021bed-bff7-477e-8916-7a93a18043b3', 'ba8d4087-9e1f-44b2-ba7b-364a06b2b343', 'related_to', 'container-orchestration', 'full', 'Container scheduling and service orchestration concepts transfer directly'),
	('b5021bed-bff7-477e-8916-7a93a18043b3', '6dff889d-0a41-484b-8b01-3fb307892a83', 'related_to', 'container-orchestration', 'full', 'Container scheduling and service orchestration concepts transfer directly'),
	('8663cfc2-ad1e-4140-a54c-64eacab34545', 'd9b9bb3c-8865-4b3c-a5e6-b2458afcf207', 'related_to', 'cloud-platform', 'partial', 'Platform breadth transfers (compute, IAM, networking concepts); service-specific names do not'),
	('8663cfc2-ad1e-4140-a54c-64eacab34545', '0fd17e75-5d29-4592-b2fd-bd87208322fe', 'related_to', 'cloud-platform', 'partial', 'Platform breadth transfers (compute, IAM, networking concepts); service-specific names do not'),
	('0fd17e75-5d29-4592-b2fd-bd87208322fe', 'd9b9bb3c-8865-4b3c-a5e6-b2458afcf207', 'related_to', 'cloud-platform', 'partial', 'Platform breadth transfers (compute, IAM, networking concepts); service-specific names do not'),
	('0fd17e75-5d29-4592-b2fd-bd87208322fe', '8663cfc2-ad1e-4140-a54c-64eacab34545', 'related_to', 'cloud-platform', 'partial', 'Platform breadth transfers (compute, IAM, networking concepts); service-specific names do not'),
	('d9b9bb3c-8865-4b3c-a5e6-b2458afcf207', '0fd17e75-5d29-4592-b2fd-bd87208322fe', 'related_to', 'cloud-platform', 'partial', 'Platform breadth transfers (compute, IAM, networking concepts); service-specific names do not'),
	('d9b9bb3c-8865-4b3c-a5e6-b2458afcf207', '8663cfc2-ad1e-4140-a54c-64eacab34545', 'related_to', 'cloud-platform', 'partial', 'Platform breadth transfers (compute, IAM, networking concepts); service-specific names do not'),
	('d3eadbab-146a-4861-8312-9165e7884758', '34046de5-991f-438d-bc73-a6a1d00fce15', 'related_to', 'document-store', 'full', 'Document/key-value modelling, indexing and query patterns transfer directly'),
	('d3eadbab-146a-4861-8312-9165e7884758', 'ec16feec-69d8-4331-83cc-668a5da2880d', 'related_to', 'document-store', 'full', 'Document/key-value modelling, indexing and query patterns transfer directly'),
	('ec16feec-69d8-4331-83cc-668a5da2880d', 'd3eadbab-146a-4861-8312-9165e7884758', 'related_to', 'document-store', 'full', 'Document/key-value modelling, indexing and query patterns transfer directly'),
	('ec16feec-69d8-4331-83cc-668a5da2880d', '34046de5-991f-438d-bc73-a6a1d00fce15', 'related_to', 'document-store', 'full', 'Document/key-value modelling, indexing and query patterns transfer directly'),
	('34046de5-991f-438d-bc73-a6a1d00fce15', 'd3eadbab-146a-4861-8312-9165e7884758', 'related_to', 'document-store', 'full', 'Document/key-value modelling, indexing and query patterns transfer directly'),
	('34046de5-991f-438d-bc73-a6a1d00fce15', 'ec16feec-69d8-4331-83cc-668a5da2880d', 'related_to', 'document-store', 'full', 'Document/key-value modelling, indexing and query patterns transfer directly'),
	('79fda348-2fee-4b73-8f67-8011d19a2cc5', '3c2a43de-35f1-418e-b1ed-fb3c07654ac5', 'related_to', 'secrets-managers', 'full', 'Secret lifecycle, rotation and injection patterns transfer directly'),
	('79fda348-2fee-4b73-8f67-8011d19a2cc5', 'cd03e172-ceef-4fb5-8afe-bb305fefda00', 'related_to', 'secrets-managers', 'full', 'Secret lifecycle, rotation and injection patterns transfer directly'),
	('cd03e172-ceef-4fb5-8afe-bb305fefda00', '3c2a43de-35f1-418e-b1ed-fb3c07654ac5', 'related_to', 'secrets-managers', 'full', 'Secret lifecycle, rotation and injection patterns transfer directly'),
	('cd03e172-ceef-4fb5-8afe-bb305fefda00', '79fda348-2fee-4b73-8f67-8011d19a2cc5', 'related_to', 'secrets-managers', 'full', 'Secret lifecycle, rotation and injection patterns transfer directly'),
	('3c2a43de-35f1-418e-b1ed-fb3c07654ac5', 'cd03e172-ceef-4fb5-8afe-bb305fefda00', 'related_to', 'secrets-managers', 'full', 'Secret lifecycle, rotation and injection patterns transfer directly'),
	('3c2a43de-35f1-418e-b1ed-fb3c07654ac5', '79fda348-2fee-4b73-8f67-8011d19a2cc5', 'related_to', 'secrets-managers', 'full', 'Secret lifecycle, rotation and injection patterns transfer directly'),
	('ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', '2bddb010-9611-4452-9b00-e09e3482e615', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', '68236a3e-52ee-4af4-b174-66d5d5f40044', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'b779a20b-ee53-46b1-a262-147f929585c1', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('b779a20b-ee53-46b1-a262-147f929585c1', '2bddb010-9611-4452-9b00-e09e3482e615', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('b779a20b-ee53-46b1-a262-147f929585c1', '68236a3e-52ee-4af4-b174-66d5d5f40044', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('b779a20b-ee53-46b1-a262-147f929585c1', 'ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('2bddb010-9611-4452-9b00-e09e3482e615', '68236a3e-52ee-4af4-b174-66d5d5f40044', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('2bddb010-9611-4452-9b00-e09e3482e615', 'ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('2bddb010-9611-4452-9b00-e09e3482e615', 'b779a20b-ee53-46b1-a262-147f929585c1', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('68236a3e-52ee-4af4-b174-66d5d5f40044', '2bddb010-9611-4452-9b00-e09e3482e615', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('68236a3e-52ee-4af4-b174-66d5d5f40044', 'ed9e05c1-68e8-4192-aba3-c6490b0ad1f9', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly'),
	('68236a3e-52ee-4af4-b174-66d5d5f40044', 'b779a20b-ee53-46b1-a262-147f929585c1', 'related_to', 'observability-stacks', 'full', 'Metrics, dashboards and alerting concepts transfer directly');


--
-- Data for Name: tier_config; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: trial_nudges; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: unified_parity_runs; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: usage_quotas; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_identities; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_profile_rollup; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: user_token_budgets; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: webhook_events_seen; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Name: semantic_cache_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.semantic_cache_id_seq', 1, false);


--
-- PostgreSQL database dump complete
--

-- Loaded LAST on purpose: AFTER-STATEMENT triggers on technology_ontology
-- and technology_aliases bump ontology_version.version. With the row absent
-- until now those bumps update nothing, so the dumped version is exact.
INSERT INTO public.ontology_version (singleton, version) VALUES
	(true, 17);

-- pg_dump set search_path and other session settings above; the runner
-- applies every migration on one connection, so restore the defaults.
RESET ALL;
