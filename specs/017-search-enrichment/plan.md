# Implementation Plan: Search indexing enrichment

**Date**: 2026-12-03 | **Spec**: [spec.md](./spec.md)

## Summary

### Approved native GPT-5 token-parameter trial (2026-12-10)

Adapt only **Define Enrichment Skills** in
`demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`: import the
existing SDK's `ChatCompletionExtraParametersBehavior`, omit explicit legacy
`max_tokens`, add `extra_parameters={'max_completion_tokens': 1024}` and set
`PASS_THROUGH`. Preserve temperature 1.0 and all other skill/index/credential
settings. Adapt notebook guidance and `demos/byom01-capability-testing/README.md`;
reuse the shared helper, infra, `.env`, metadata and other notebooks unchanged.
This changes a model-request definition, not platform/auth behavior.

Evidence: [native skill extension contract](https://learn.microsoft.com/en-us/python/api/azure-search-documents/azure.search.documents.indexes.models.chatcompletionskill?view=azure-python)
and Microsoft's preview-scoped
[gateway skill serialization test](https://github.com/Azure/azure-sdk-for-net/blob/ae14b0293c55e704577ff8038b94ca59a01b3cbb/sdk/search/Azure.Search.Documents/tests/Models/ModelSerializationMockTests.cs).
Neither proves stable Search-service forwarding; documented service defaults
remain a live-validation question. Do not treat direct gateway success as native
skill success or modify gateway policy as part of this bounded trial.

Validate actual notebook construction and supplied-skillset configuration
forwarding with synthetic credentials/mocked clients. Require no legacy
`maxTokens` in the serialized summary, exact model-specific parameter/behavior,
and unchanged index, other skills, summary URI/model/prompts/auth/projections.
Check notebook JSON/Python, output/result secrecy and whitespace. No new scripts,
dependencies, secret reads, real result-file writes, output stripping or Azure
operations. Native indexing acceptance remains pending under T006.

### Approved opt-in gateway checks and APIM summary model (2026-12-09)

| Source | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` | Adapt | Default `RUN_GATEWAY_CHECKS = False` in **Load Configuration**, announce checks disabled and initialize routing as `not-run`. Guard the evidence imports/settings/queries behind this flag; disabled execution saves an explicit `not-run` reason. Enabled checks preserve existing strict behavior. Use required `APIM_MODEL_NAME` for `summaryModel`. |
| `demos/byom01-capability-testing/notebooks/05_direct_api.ipynb`, `05b_direct_api.ipynb`, `02_configure.ipynb` | Reuse unchanged as sources | Existing APIM model-name/alias contract and producer; do not infer a backend deployment or use Foundry connection references. |
| `demos/byom01-capability-testing/README.md`, `env/.env.example` | Adapt | Describe opt-in evidence and the existing model variable's summary use. |
| Shared helper, infra, metadata, other notebooks and local `.env` | Reuse unchanged | Consumer-side prerequisite/workflow fix only; no endpoint, credential, service or platform change. |

Offline checks execute actual load/results/definition/evidence source without
backend deployment or telemetry settings. Verify default-off checks do not load
log settings/import the log client/query logs and persist `not-run`; the summary
SDK definition must contain the supplied APIM alias. Verify key/identity flows,
missing/empty APIM-model failures, process overrides, enabled missing-evidence
failures, strict KQL filters and verified/pending results with mocked clients.
Check notebook JSON/Python and whitespace; preserve outputs and existing catches.
No real secrets, live operations, result-file writes, new scripts or dependencies.
T006 still requires explicitly enabling checks to establish routing evidence.

### Approved unused-environment cleanup (2026-12-09)

Adapt `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`:
remove subscription and model-version requirements, remove the subscription
print and read model version as optional result metadata (`not recorded` for
absent/empty). Reuse its settings precedence, runtime checks, credential
selections, Search definitions and gateway-evidence logic unchanged. Preserve
the shared Configuration schema and existing outputs; no local `.env` edits.
Update notebook guidance and `demos/byom01-capability-testing/README.md`.
Validate actual load/results and SDK definitions offline without a subscription
for absent/empty/present model versions, process precedence and retained runtime
requirements. Check notebook JSON/Python and whitespace; no live operations,
new scripts, dependencies, infrastructure or other-notebook changes.

### Approved gateway-evidence settings separation (2026-12-09)

Adapt `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`:
move the backend OpenAI endpoint, APIM resource ID, workspace GUID and embedding/
summary API/operation IDs from initial validation/results into **Check Gateway
Evidence**. Reread dotenv/process settings there so users can supply telemetry
details and rerun evidence without another inference call. Missing settings fail
before constructing the log client; routing remains pending, never implicitly
verified. Keep existing KQL filters, stage checks and evidence metadata names.
Reuse pipeline definitions, runtime prerequisites, credentials, shared helper,
infra, metadata and canonical notebooks unchanged; update notebook guidance
and `demos/byom01-capability-testing/README.md`.

Offline validation: execute the actual load/results source with synthetic runtime
settings and no telemetry; confirm runtime requirements still fail when missing.
Execute the evidence source with missing settings and mocked log queries; verify
explicit failures, environment refresh/precedence, unchanged backend/route filters
and verified-versus-pending outcomes. Check notebook JSON/Python and whitespace.
No live Azure operations, secret reads, result-file writes or new test tooling.

### Approved optional NER billing key (2026-12-09)

| Source | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` | Adapt | Read existing `FOUNDRY_API_KEY`; choose subdomain-based `AIServicesAccountKey` when nonempty, otherwise keep `AIServicesAccountIdentity`. Announce method; preserve non-secret previews and separate model/client credentials. |
| `demos/byom01-capability-testing/env/.env.example`, `README.md` | Adapt | Document native AIServices key/account matching, empty-key identity behavior, reconfiguration and log-reader requirement. |
| `demos/byom01-capability-testing/infra/main.bicep`, `infra/search-enrichment.bicep`, shared helper, metadata and setup/destroy notebooks | Reuse unchanged | Consumer is AIServices; user confirmed existing account permits keys. No infrastructure/auth setting changes. Keep keyless role assignment available for the empty-key path. |

Microsoft Learn's billing attachment documentation supports subdomain-based
`AIServicesByKey`; installed SDK serialization was verified with synthetic data.
Check actual notebook construction for absent/empty/key paths, serialized billing
type/key/subdomain, unchanged NER/model definitions and secret-free output/results.
No real key validation or Azure calls; live acceptance remains T006.

### Approved authentication alignment (2026-12-09)

| Source | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` | Reuse unchanged as source | Copy its key/identity selections and method announcements into notebook 13. Add a separate summary key from `APIM_API_KEY`. |
| `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` | Adapt | Use the selected Search credential for all Search operations and inspection; selected Blob credential for uploads and its connection for indexing; embedding key in both builders and APIM key in ChatCompletionSkill. Display only non-secret definition metadata. |
| `demos/byom01-capability-testing/app/search_experiments.py`, infra, metadata and setup/destroy notebooks | Reuse unchanged | Shared builders/configure already support these credentials. Preserve NER billing identity, log-reader Entra, platform constraints, services and journey. |
| `demos/byom01-capability-testing/env/.env.example`, `README.md` | Adapt | Extend optional-key documentation to 13, including summary key and remaining identity/telemetry requirements. |

Preserve process-over-dotenv precedence, required telemetry settings, separate
results and original-text embeddings. Validate notebook syntax and execute
credential selection, skill construction, uploads/configuration and Search
inspection with synthetic settings and mocked clients only. Inspect actual SDK
serialization for embedding/vectorizer/summary keys and unchanged keyless NER
billing; captured preview/output and result JSON must contain no secrets.
No real secrets, live Azure operations, output stripping or new test tooling.

Use notebook 11 for shared gateway access, notebook 12 for baseline configuration/run,
and notebook 13 for NER and GenAI Prompt summary configuration/run. Keep the existing vector
representation, queries and pipeline names.

## Existing sources and reuse decisions

All demo-relative paths below are under `demos/byom01-capability-testing/`.

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `notebooks/12_search_integrated_vectorization.ipynb` (formerly 11) | Upload, gateway, indexing, queries, evidence, retained shared gateway | adapt | Extract only gateway deployment into new notebook 11; retain baseline Search configuration, runtime and names. |
| `app/search_experiments.py` | Shared index/skillset and execution functions | adapt | Optional supplied index/skillset and API version for configuration only; existing defaults unchanged. Build enrichment definitions visibly in notebook 13. |
| `infra/search-existing-gateway.bicep` | Search-authorized embeddings route and backend RBAC | reuse unchanged | New enrichment template invokes it without changing existing behavior. |
| `infra/search-embedding-api.bicep`, `search-embedding-policy.xml` | Native gateway, Search caller restriction, no-payload logs | adapt | Reuse no-payload diagnostics on the existing chat API; preserve embedding route. |
| `infra/gateway.bicep`, `gateway-policy.xml`, `notebooks/02_configure.ipynb` | Existing Chat Completions and Responses route | adapt | Add Search to the existing shared allowlist; translate skill generation parameters for Search chat calls only. No new route. |
| `infra/search-foundation.bicep`, `env/.env.example` | Existing resources and generated settings | reuse/adapt | Resources unchanged; clarify allowlist documentation. Deployment outputs supply enrichment URLs. |
| `README.md`, `metadata.json` | Journey, hypothesis, costs | adapt | Describe enrichment and live-unverified status. |
| `specs/013-search-vectorization-experiments/spec.md` | Identity, isolation, experiment evidence | reuse unchanged | Preserve original route and historical evidence. |

## Technical decisions and constraints

- **Demo location**: existing BYOM demo; no new dependencies or application framework.
- **Infrastructure and platform behavior**: existing `infra/gateway.bicep` adds
  Search to the shared API-wide allowlist. New `infra/search-enrichment.bicep` adds
  diagnostics on that existing API and Cognitive Services User on the consuming
  Foundry account for keyless NER billing. No new chat route or model is created.
- **Identity, authentication, and network**: retain managed-identity-only deployed
  routes and disabled keys. Search authenticates to APIM; APIM authenticates to
  the model backend. NER billing uses Search's identity directly with Foundry Tools.
  Notebook data-plane uses DefaultAzureCredential and announces it.
- **Deployment, subscription, and live resources**: use the existing management SDK
  pattern and selected subscription. Authoring/validation makes no Azure calls.
  No new model/version selection; use the existing backend deployment.
- **Environment handoff and notebooks**: consume generated `.env`, overridden by
  process environment variables; no gateway JSON dependency in notebooks 11-13.
  new Bicep outputs supply summary and billing endpoints. Canonical setup/destroy unchanged.
- **Dependencies and architecture**: installed Search SDK 12.1.0 includes
  ChatCompletionSkill, EntityRecognitionSkillV3 and AIServicesAccountIdentity.
  New skillset configuration uses stable Search API 2026-10-01; other flows retain
  their current API. NER uses English defaults for this predominantly English corpus.
  Add retrievable/searchable summary and entity collections to the chunk index,
  with exact index projections. Summaries do not feed embeddings.
- **Model compatibility**: use temperature 1 for the existing GPT-5 family and
  request brief summaries; the native skill has a fixed 30-second timeout.
  The existing APIM policy translates the skill's legacy max_tokens into
  max_completion_tokens, removes unsupported generation parameters and disables
  reasoning for this short synthesis, only for Search's Chat Completions calls.
  Runtime behavior is unverified, not replaced by an alternate route on failure.
- **Sources**: [GenAI Prompt](https://learn.microsoft.com/en-us/azure/search/cognitive-search-skill-genai-prompt),
  [NER](https://learn.microsoft.com/en-us/azure/search/cognitive-search-skill-entity-recognition-v3),
  [keyless billing](https://learn.microsoft.com/en-us/azure/search/cognitive-search-attach-cognitive-services).
  Existing stable ARM API references for Search 2026-11-01, Foundry 2026-09-01,
  APIM 2024-05-01 verified against Microsoft Learn.

## Constitution Check

Azure Demo Authoring and its workflow/Foundry references applied. Approved strategy
preserves identities, networks, setup/destroy and baseline pipeline behavior. Platform changes
are Bicep-first; shared configuration reuse avoids duplicating indexer logic.
No live operations or output stripping during development. Rechecked after design:
no exception or unresolved strategy choice.

## Changed files and validation

| Path | Necessary change | Observable check |
|---|---|---|
| New/updated Bicep/XML above and `notebooks/02_configure.ipynb` | Existing chat authorization, model parameters, keyless billing | Local Bicep compilation and XML parsing; no unresolved placeholders |
| `app/search_experiments.py` | Configuration injection | Built-in Pylance syntax/diagnostics; defaults remain unchanged |
| `notebooks/11_configure_search.ipynb`, `12_search_integrated_vectorization.ipynb`, `13_search_enrichment.ipynb` | Separate configuration and runtime with a non-secret handoff | Built-in editor/notebook tools and projection-path inspection; report unsupported notebook diagnostic requests |
| `README.md`, `metadata.json` | Journey and limitations | Metadata JSON; no claims of live success |

With separate live approval: run notebook 11, then 12 and 13, confirm all ten sources/vectors,
inspect summaries and entities, confirm the same three queries' expected sources,
and collect separate indexing-time chat and embedding gateway evidence. Shared
resources/configuration remain retained, as in the original baseline.

**Approved revision:** reuse the existing gateway and add Search to its shared
allowlist. Search may access Responses, but the new indexing pipeline only invokes
Chat Completions. Rerun updated notebook 02 before notebook 11.

**Validation revision:** use built-in tools rather than creating Python validation
scripts, per user direction. Record actual checks and unsupported tool requests
in tasks; do not infer runtime success from editor diagnostics.

## Approved configuration extraction

The approved split is now numbered **11 Search gateway access**, **12 baseline
configuration/run**, **13 enriched configuration/run**. Evaluation remains 10.
The user clarified that notebook 11 must not configure Search objects.

- Adapt the existing **Prepare Gateway Target**, **Prepare Gateway Deployment**,
  and **Deploy Gateway**
  sections into `notebooks/11_configure_search.ipynb`. Use one enrichment Bicep
  deployment, which already invokes the baseline embedding gateway module.
- Create each existing named pipeline in its own run notebook, with the original chunking,
  original-text embeddings, entity/summary definitions and API versions.
  Leave indexers disabled until a run notebook starts them. Do not upload documents
  or invoke model inference from the configuration notebook.
- Notebook 02 writes `LOG_ANALYTICS_WORKSPACE_ID` and
  `LOG_ANALYTICS_WORKSPACE_RESOURCE_ID` to `.env` using its verified Bicep outputs.
  Notebook 11 reads the workspace resource ID from the environment, not gateway JSON,
  and writes Search embedding/summary API/operation IDs, summary URI and billing
  endpoint after successful deployment. Reuse existing APIM endpoint/resource ID
  and backend model variables. Use `dotenv_values` plus process overrides in
  notebooks 11-13, preserving unrelated `.env` values/comments via `set_key`.
  Missing prerequisites and failed deployment must fail fast. JSON remains runtime
  evidence only; leave other notebooks' `gateway.json` use unchanged.
- Rename baseline to `notebooks/12_search_integrated_vectorization.ipynb` and
  enrichment to `notebooks/13_search_enrichment.ipynb`. Remove deployment and
  keep Search object/skill definitions in their respective run notebooks. Load
  gateway settings in fresh kernels, construct each Configuration, initialize
  fresh runtime evidence and retain upload/configure/index/query/inspection/logs.
  Do not seed configure-success from a saved handoff; assert the actual outcome.
  Preserve outputs on retained cells and move outputs with extracted cells.
- Existing-resource users can supply equivalent environment settings and skip
  gateway setup; no local JSON configuration handoff is required.
- Provisioning stays in notebook 01; shared gateway allowlist/policy stays in 02.
  Existing Bicep, helper interfaces and paid-operation boundaries are unchanged.
- Update README, metadata and affected current spec/notebook references using
  built-in tools only. Do not create editor/validation scripts or strip outputs.
- Validate notebook structure and diagnostics through built-in notebook/editor
  tools; source inspection verifies 11 has no Search data-plane configuration and
  12/13 have no gateway deployment. Live scenario validation needs separate approval.

## Deferred artifacts

None.

## Approved semantic configuration addition

Adapt notebook 13's **Define Enrichment Skills** index definition using the
installed Search SDK's SemanticSearch, SemanticConfiguration,
SemanticPrioritizedFields and SemanticField models. Set `education-semantic`
as default, with `title` and `chunk` as title/content. Reuse unchanged the
demo's `app/search_experiments.py::index_definition` and `configure` update
flow; the baseline must not inherit this enriched-only setting. No compatible
semantic-configuration example was found in the repository. Keep auth,
environment settings, network, subscriptions, deployment and dependencies unchanged.

The index is a Search data-plane object already owned by notebook 13, not an
ARM resource; no Bicep or service-level change is necessary for this definition.
Update notebook explanation, README and metadata. Verify SDK serialization,
unchanged original fields/vector definition, notebook syntax and whitespace
offline. Do not execute ingestion, Azure requests or output stripping. Semantic
ranker enablement remains a future Bicep concern before semantic retrieval.

## Approved portability cleanup

- Adapt `infra/search-enrichment.bicep`: follow `infra/backend-access.bicep` by
  naming the NER billing assignment with scope, current principal ID and role ID.
  Put the grant in `infra/search-ner-billing-access.bicep`, passing the principal
  ID as a module parameter: BCP120 prevents using the existing Search resource's
  runtime principal directly in an assignment name in the parent deployment.
  Build the billing endpoint from `foundry.properties.customSubDomainName`,
  not the Azure resource name. Leave role/scope, auth, networking and SKUs unchanged.
- In notebooks 12/13, rename **Load Experiment Settings** to **Load Configuration**
  and describe the configured APIM rather than asserting Standard tier. Preserve
  all saved outputs and pipeline/result identifiers.
- Update README with the tier-neutral description and one-time migration:
  older deployments can have an equivalent NER grant under the old assignment
  name; verify and remove only that previous deployment-owned assignment before
  recreating it with notebook 11. Never automatically delete grants.
- Validate through the built-in Bicep compiler, notebook/editor checks and
  `git diff --check`. No live changes, validation scripts or new test tooling.
