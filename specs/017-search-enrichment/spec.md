# Feature Specification: Search indexing enrichment

**Feature directory**: `specs/017-search-enrichment`
**Created**: 2026-12-03
**Status**: Approved in chat
**Input**: Create a notebook like 11, adding NER and an LLM indexing skill.

## Problem and hypothesis

**Approved native GPT-5 token-parameter trial (2026-12-10):** In notebook 13,
remove explicit `commonModelParameters.maxTokens` and supply
`extraParameters.max_completion_tokens = 1024` with pass-through behavior.
Keep temperature 1.0, model alias, URI, keys, NER, projections and gateway checks
unchanged. Hypothesis: the native skill can send the GPT-5-compatible token
parameter without a gateway-policy change. Prior approved direct gateway probes
returned 400 with `max_tokens` and 200 with `max_completion_tokens`, including
nonempty text, but did not exercise Search. Official SDK tests demonstrate this
extension's serialization, not live skill execution. A native indexing run must
still establish whether service defaults reintroduce the legacy parameter;
offline checks are not a pass for that acceptance. No new live operations were
authorized for this edit.

**Approved opt-in gateway checks and APIM summary model (2026-12-09):**
Notebook 13 defaults `RUN_GATEWAY_CHECKS` to `False`. With checks disabled, the
full notebook records routing as `not-run` without loading telemetry settings,
importing the log client or querying logs. Enabled checks retain the seven
required telemetry settings, Entra log access, strict filters and actual
verified/pending outcomes. Disabled checks never satisfy routing acceptance.
The summary skill uses existing `APIM_MODEL_NAME`, matching the direct APIM
examples, instead of requiring `FOUNDRY_BACKEND_DEPLOYMENT_NAME`. This is a
runtime model selection, not telemetry; a gateway model name/alias remains
required. Hypothesis: the enriched pipeline can run against an existing keyed
gateway without backend deployment metadata or log-reader setup. Preserve
endpoints, authentication, runtime requirements and saved outputs; no guessed
models, auth changes, platform changes or live operations.

**Approved unused-environment cleanup (2026-12-09):** Remove notebook 13's
`AZURE_SUBSCRIPTION_ID` prerequisite and subscription print; it performs no
subscription-level management operations. Make `EMBEDDING_MODEL_VERSION`
optional result metadata, preserving a supplied value and explicitly recording
`not recorded` when absent/empty. Hypothesis: neither metadata-only setting is
needed to initialize the enriched pipeline or construct its Search definitions.
Preserve actual runtime prerequisites, optional credentials, separate gateway
evidence checks, shared contracts and other notebooks. Do not edit local `.env`.

**Approved gateway-evidence settings separation (2026-12-09):** Notebook 13
validates its seven log-only settings in **Check Gateway Evidence**, not
**Load Configuration** or **Initialize Results**. Hypothesis: an existing-gateway
user can run the enriched pipeline without backend telemetry details while
retaining strict backend-specific routing verification when requested. The
evidence step rereads `.env` plus process overrides, requires all seven settings
and Entra log access, and preserves the existing filters and verification rules.
Missing settings fail explicitly; skipping evidence does not establish routing
success or satisfy live acceptance. Keep runtime prerequisites and credentials,
pipeline behavior, saved outputs, Bicep and dependencies unchanged.

**Approved optional NER billing key (2026-12-09):** Superseding the NER-only
identity boundary below, notebook 13 uses existing `FOUNDRY_API_KEY` when
nonempty via subdomain-based `AIServicesAccountKey`; absent/empty retains
`AIServicesAccountIdentity`. The user confirmed the key belongs to the AIServices
account at `SEARCH_BILLING_ENDPOINT` and the account permits key authentication.
Hypothesis: NER billing can use the existing native account key without Search
identity/RBAC setup for that hop, while retaining the same NER skill and billing
endpoint. Announce the method, never the key; exclude it from output/results.
Logs still use Entra. No platform, gateway, dependency or live-operation changes.

**Approved authentication alignment (2026-12-09):** Reuse notebook 12's optional
`SEARCH_STORAGE_ACCOUNT_KEY`, `AZURE_SEARCH_API_KEY` and `EMBEDDING_API_KEY`
behavior in notebook 13. Also use `APIM_API_KEY` for the summary skill when
nonempty; empty keys retain the corresponding identity flow. Hypothesis: the
same enriched journey can consume these existing gateway/storage credentials
without changing its corpus, projections, NER billing or telemetry. Keep Search
client, Blob and model credentials separate; never display/persist keys in
notebook output or result JSON. Replace full skillset display with non-secret
metadata. NER billing remains managed-identity-based and logs still use Entra,
so keep their genuinely used endpoint/resource/workspace/route settings.
No infrastructure or live-operation changes; deployed keyless resources remain
keyless. Shared Key is only for existing accounts that already permit it.

Vector retrieval alone does not demonstrate indexing-time information enrichment.
The existing Blob-to-Search pipeline can retain its original passages and vectors
while storing named entities and a short English summary for every chunk.

## User journey

Run shared setup/deployment/gateway configuration, then notebook 11 for Search
gateway access. Run notebook 12 to configure and run the baseline pipeline, or
notebook 13 to configure and run the NER/summary pipeline. Both consume the
non-secret environment settings and create their own Search objects. Notebook 02
publishes workspace settings and 11 publishes Search gateway settings to `.env`;
process environment variables take precedence. Existing resources can supply the
same variables directly without a gateway JSON file.

### Observable acceptance

- [ ] All ten sources contribute indexed chunks with nonempty vectors and summaries.
- [ ] Indexed people, organizations, and locations can be inspected with their passages;
  empty entity lists are valid for individual chunks, but the corpus yields entities.
- [ ] The original three queries still retrieve their expected source in the top three.
- [ ] Gateway evidence distinguishes embedding calls from indexing-time summary calls.
- [ ] Baseline Search objects, retrieval behavior, and historical results remain
  unchanged despite moving its runtime notebook to 12.
- [ ] Notebook 11 configures gateway access and related permissions only: no Search
  indexes, skillsets, indexers, uploads or inference. Notebooks 12 and 13 configure
  their own pipelines in fresh kernels using environment settings, with no
  `gateway.json` or `search-configuration.json` configuration dependency.

## Scope and constraints

### In scope

- `11_configure_search.ipynb` for shared Search gateway access and keyless billing
  permissions only.
- `12_search_integrated_vectorization.ipynb` for baseline pipeline configuration/run
  and `13_search_enrichment.ipynb` for enriched configuration/run with the same corpus.
- Native NER and a GenAI Prompt summary per chunk; embed original text, not summaries.
- Separate Search objects/results, necessary Bicep authorization and keyless billing,
  shared helper reuse, and aligned README/metadata.

### Out of scope

- New model deployments, custom Functions, agents, query-time answer generation,
  extra dependencies, production hardening, and live Azure validation.

### Compatibility boundaries

- Retain key-disabled resources, managed identities, public-access design, explicit
  subscription targeting, generated environment handoff, and canonical setup/destroy.
- Summarization uses Search -> configured APIM -> existing backend chat model.
  Native NER uses Search-managed Foundry Tools, not APIM; approved explicitly.
- Bicep defines platform changes. Add Search's identity to the existing API-wide
  allowlist; Responses access is acceptable, but this pipeline uses Chat Completions only.
  No new chat route is required.
- Preserve original notebook outputs during development; cleanup is commit-time only.
- Offline checks do not prove live compatibility or summary grounding.
- Reuse existing resources. Notebook 11 is unnecessary when equivalent gateway
  routes/permissions and matching environment settings already exist;
  resource existence alone does not establish that access is configured.
- Evaluation remains notebook 10. Resource provisioning remains in notebook 01;
  notebook 02 retains the shared gateway policy/allowlist. Preserve existing
  executed-cell outputs when moving cells and notebooks.
- Redeployment uses the current Search principal for the NER billing role-assignment
  name, and the Foundry account's actual custom subdomain for its billing endpoint.
  Preserve the role/scope and document migration for the previous assignment name.
- Notebooks 12/13 use **Load Configuration** and tier-neutral APIM labels. Keep
  experiment identifiers, object names, result filenames and historical outputs.

## Existing context

### Approved semantic configuration addition

Notebook 13's enriched index must define `education-semantic` as its default
semantic configuration, mapping title to `title` and content to `chunk`, so a
future index knowledge source can select the original passage text. Acceptance:
the serialized index contains these mappings while fields, vectors, documents
and existing query behavior remain unchanged. Updating the definition must not
require document ingestion. Baseline notebook 12, service-level ranker enablement,
knowledge-base creation and live Azure execution are out of scope.

- `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb`:
  baseline journey, formerly notebook 11; gateway deployment extracted into new notebook 11.
- `demos/byom01-capability-testing/app/search_experiments.py`: shared chunking,
  projections, vectors, indexer execution, and relevance checks.
- `demos/byom01-capability-testing/infra/search-existing-gateway.bicep`:
  Search-authorized embedding API and backend identity access.
- `demos/byom01-capability-testing/infra/gateway.bicep`: existing Chat Completions
  backend; add Search to the shared project/user allowlist as approved.
- `demos/byom01-capability-testing/infra/search-foundation.bicep`: existing Storage,
  Foundry account and Search identities; no resource recreation is needed.
- `specs/013-search-vectorization-experiments/spec.md`: baseline route constraints.

## Assumptions

- The existing backend chat deployment accepts Chat Completions within the native
  GenAI skill's fixed 30-second timeout; runtime compatibility remains unverified.
- Use the supported stable Search API for this new skillset without changing the
  API used by earlier experiments.
- Sources are predominantly English with multilingual excerpts; existing English
  NER defaults are sufficient for this prototype. Summaries are requested in English.
