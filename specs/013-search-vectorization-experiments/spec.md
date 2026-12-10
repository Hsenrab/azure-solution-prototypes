# Feature Specification: Search Vectorization Experiments

**Feature directory**: `specs/013-search-vectorization-experiments`

**Created**: 2026-11-25

**Status**: Spec Kit Specify and Clarify complete; approved scope; ready for planning

**Input**: Test three embedding routes: APIM Premium classic/v1,
APIM Premium v2, and a deployment in the consuming
Foundry resource. Use the direct deployment as the baseline. Upload ten files to
Blob Storage, index them, run the same text queries for each configuration, and
compare indexing and query-time vectorization results. Deploy each expensive
Premium APIM instance within its own experiment notebook and make it easy to
delete at the end.

**Naming update:** Use descriptive route names in the notebook and results.
Keep existing Search object names; no old-format compatibility is required.

## Problem and hypothesis

**Approved optional embedding key (2026-12-09):** Notebook 12 may use
`EMBEDDING_API_KEY` for both indexing embeddings and query-time vectorization.
The user confirmed the existing gateway accepts the native `api-key` header.
Hypothesis: the same Search pipeline can authenticate embedding requests using
that key without Search managed-identity setup; absent/empty retains identity.
Keep this key separate from Search admin and Blob credentials, out of the
configuration dataclass, notebook output and results. Azure Search stores it
in the skill/vectorizer definitions. No infrastructure, gateway policy, custom
header, dependency or live-operation changes are in scope.

**Approved optional Search admin key (2026-12-09):** For notebook 12, a nonempty
`AZURE_SEARCH_API_KEY` selects admin-key authentication for Search configuration,
indexer execution, content checks and queries; absent/empty retains Entra.
The user confirmed API-key authentication is enabled on the existing service.
Hypothesis: the same Search journey can use either client credential without
changing Blob or Search-to-APIM authentication. Announce the method, never the
key; exclude credentials from result JSON. Query keys are insufficient.
No live operations or infrastructure changes are authorized by this delta.

**Approved optional Blob account key (2026-12-09):** Notebook 12 may consume an
existing storage account that permits Shared Key access. A nonempty
`SEARCH_STORAGE_ACCOUNT_KEY` selects account-key authentication for both source
uploads and the Search indexer's Blob connection; otherwise retain Entra.
Announce the selected method without exposing credentials in output or result
files. Hypothesis: the same ingestion pipeline works with either authentication
method without changing its corpus, Search configuration or embedding route.
Keep Bicep-created storage keyless; do not enable Shared Key or change live
resources. Offline checks must prove both credential selections and ensure the
key is not copied into results; Azure acceptance remains user-operated.

**Approved existing-gateway follow-up (2026-11-30):** Add
`12_search_integrated_vectorization.ipynb` using the existing shared Standard APIM.
Test whether the same native embedding skill and vectorizer work through that
gateway without a Foundry connected embedding model. Mirror the experiments'
29-cell section order, corpus, model, configure/index/query and gateway evidence
checks; use distinct Search names and a fresh route-specific results file.
Bicep adds only the embedding API, backend access and resource logs, preserving
the shared service's tier, authentication, Responses route and GPT-5.4 connection.
Keep matching cleanup sections as explanatory placeholders: never delete or
purge the shared gateway or its backend role assignment. Standard compatibility
remains unverified until indexing, relevance and routing evidence succeed.
Validate offline only; this approval does not authorize live Azure operations.

**Approved configuration extraction (2026-12-03):** The baseline run notebook is
now numbered 12. Shared gateway access and billing permissions move to
`11_configure_search.ipynb`; baseline/enriched Search configuration remains in
notebooks 12/13 respectively. Baseline
Search object names, corpus, query set and runtime evidence paths remain unchanged.

**Approved follow-up (2026-11-26):** Add a separate, user-operated backend cleanup
notebook. It reviews the explicitly selected subscription, backend resource
group, account and group contents; requires separate confirmations before
deleting the entire backend group and permanently purging its exact Foundry
account; and verifies their absence. It works after a failed deployment or
group deletion without guessing missing targets. Preserve the canonical
`X_destroy.ipynb`, the consumer group, and Premium experiment cleanup. This
explicit full-backend teardown is distinct from assistant validation cleanup,
which must not delete pre-existing groups.

The BYOM demo provisions Azure AI Search but has no ingestion or retrieval
pipeline. The engineer needs to distinguish a broken pipeline from an embedding
route that Search cannot use.

**Hypothesis**: One Blob-to-Search integrated-vectorization pipeline can establish
a working direct-Foundry baseline and then expose the compatibility of two
alternative embedding routes, with indexing and query-time outcomes measured
separately rather than inferred from model registration or gateway deployment.

## User journey

### P1 - Establish the baseline and compare embedding routes

As an engineer experimenting with BYOM, I want to run the same ingestion and
retrieval journey through each embedding route so that I can identify which
routes actually work and at which stage the others fail.

1. Follow the existing setup/deployment journey for the shared foundation.
   Provision the required embedding deployments, Blob Storage, and identities/RBAC
   through Bicep-defined infrastructure. Generate settings from successful
   deployments rather than manually editing environment values.
2. Open the route-specific `experiment_search_*.ipynb` notebook. Each notebook
   uploads the same ten synthetic source files to Blob Storage.
3. Configure and run the baseline: Search calls an embedding deployment in the
   consuming Foundry resource directly. Index the source documents and run the
   fixed text-query set using Search's query-time vectorizer.
4. Independently of the no-APIM test, deploy each isolated Premium APIM instance
   from its own notebook, with a cost warning but no separate cost confirmation.
   Each incurs capacity charges while retained. Use Bicep templates through the existing SDK
   deployment pattern; do not require a separate deployment notebook for these
   services. Persist their exact subscription, resource IDs, names, locations,
   and experiment ownership locally so cleanup can run after a kernel restart,
   failed deployment, or failed experiment. Run the same pipeline and queries
   with each experimental route below. Give each configuration its own index,
   skillset, and indexer so a prior successful run cannot mask another route's
   failure.

   | ID | Configuration | Intended embedding route |
   |---|---|---|
   | C01 | Direct baseline | Search -> consuming Foundry embedding deployment |
   | C03 | Premium classic/v1 | Search -> separate APIM Premium classic -> backend Foundry embedding deployment |
   | C04 | Premium v2 | Search -> separate APIM Premium v2 -> backend Foundry embedding deployment |

5. Display each route's indexing outcome, query-time vectorization outcome,
   returned titles and passages, and errors or untested stages.
6. Save each route's evidence before cleanup. At the end of each Premium notebook,
   provide cleanup cells that delete that experiment-created
   Premium APIM instance, purge its applicable soft-deleted record, and verify
   removal. Allow cleanup to run independently of successful experiments and
   explain that stopping or closing the notebook does not stop capacity charges.
   Retain the existing Standard gateway, GPT-5.4 deployment/connection, shared
   pipeline resources, and unrelated resources. Recreating the isolated gateways
   is an explicit step when rerunning those experiments.

### Observable acceptance

- [ ] **SC-001 - Corpus ingestion:** Exactly ten synthetic source files are uploaded to Blob Storage. All ten
  contribute indexed content in the successful baseline; chunk counts need not
  equal source-file counts.
- [ ] **SC-002 - Working baseline:** The baseline indexer completes without indexing errors, stores nonempty
  vectors, and the fixed text queries return relevant titles/passages through
  Search's query-time vectorizer. The notebook does not precompute query vectors
  locally as a substitute. The fixed query set identifies expected source
  documents/passages so relevance can be checked against the synthetic content.
  If the baseline fails, record that limitation when drawing comparative conclusions;
  it does not prevent the gateway tests.
- [ ] **SC-003 - Controlled comparison:** Each alternative route is attempted independently with the same corpus,
  query set, chunking, and matching model/version/dimensions.
- [ ] **SC-004 - Honest failure evidence:** Results distinguish configuration rejection, indexing failure, query-time
  vectorization failure, success, and stages not run because their prerequisites
  failed. Preserve the underlying error details. Failure in one experiment does
  not erase its evidence or prevent explicitly running the remaining experiments.
- [ ] **SC-005 - Route evidence:** Successful gateway experiments show that embedding requests reached their
  intended APIM route/backend during indexing and querying. A registered
  connection, deployment success, or a model response from a different endpoint
  is not sufficient evidence.
- [ ] **SC-006 - Comparable results:** The direct, Premium classic and Premium v2 notebooks show their separate
  indexing/query outcomes. A failed experimental route is a valid finding, not
  an overall success claim for that route.
- [ ] **SC-007 - Existing behavior preserved:** The existing GPT-5.4 Responses route and Foundry connection remain
  unchanged in behavior. Cleanup removes only identified experiment-owned
  resources and reports any retained resources and applicable soft-delete purges.
- [ ] **SC-008 - Premium lifecycle:** Each Premium gateway can be deployed and
  removed using its own notebook's final cleanup cells.
  Cleanup reloads persisted ownership/target settings, works independently of
  experiment success, verifies deletion and applicable purges, and explicitly
  reports any remaining chargeable gateway. It never targets the pre-existing
  Standard service or another pre-existing service.

## Scope and constraints

### In scope

The following functional requirements define the approved delta.

- **FR-001 - Reuse the foundation:** Extend `demos/byom01-capability-testing/`; reuse its Search service, consuming
  Foundry resource, and separate backend Foundry resource.
- **FR-002 - Matching deployments:** One embedding deployment in each Foundry account, using matching model,
  version, and dimensions. Resolve regional availability and capacity during
  planning/implementation; do not silently substitute another model or region.
- **FR-003 - Reusable synthetic corpus:** Ten fictional, broadly DfE-relevant Markdown documents in a new corpus,
  distinct from Brackenford. Include varied education-support topics, fictional
  organizations/people/places, dates, programme figures, and multilingual
  passages useful for later NER, translation, and LLM enrichment. Clearly mark
  the corpus as synthetic; use no real pupil or customer data.
- **FR-004 - Integrated vectorization:** Blob ingestion, chunking, embedding skill, vector index, indexer, and
  query-time vectorizer for the three configurations.
- **FR-005 - Removed experiment:** Do not run the connected-model embedding probe.
  Leave any previously deployed resources untouched.
- **FR-006 - Isolated Premium lifecycle:** Separate, explicitly provisioned Premium classic and Premium v2 APIM
  instances for the direct gateway experiments. Do not convert or replace the
  existing Standard instance. Deploy and clean up each instance from its own
  experiment notebook, with persisted ownership/target
  settings, and reruns targeting the same experiment-owned names rather than
  creating duplicate paid services. Record targets before deployment so partial
  deployments remain cleanable; an existing name alone is not proof of ownership.
  Each Premium notebook cleans only its own gateway, with explicit final cleanup.
- **FR-007 - Runnable journey and evidence:** Necessary Bicep, generated-settings handoff, three matching Search notebooks,
  dependencies, README/metadata, result evidence, and cleanup instructions.
  Each run starts with fresh results; saving overwrites only that route's previous result file.
- **FR-008 - Support boundaries:** Clearly label Premium classic as outside
  Microsoft's currently documented Search support boundary.
  Premium v2 is the documented gateway path, not a guarantee of live success.

### Out of scope

- Migrating/replacing the existing Standard gateway or moving the GPT-5.4
  connection to another service.
- Implementing the complex hosted MAF agent; retain feature 012 and its reserved
  notebook 09 as a later placeholder.
- NER, translation, LLM enrichment, knowledge bases, agentic retrieval, RAG answer
  generation, performance/load testing, or production hardening.
- Custom embedding proxy services or locally generated embeddings that bypass a
  failed built-in integrated-vectorization route.
- Automatic fallback between endpoints, tiers, models, regions, or credentials.

### Compatibility boundaries

- "Local Foundry" means the existing consuming Azure Foundry resource, not a
  model running on the engineer's computer.
- Preserve the explicitly selected subscription, existing consumer/backend
  regions, public authenticated endpoint pattern, and key-disabled backend.
  Validate embedding-model and Premium v2 regional availability before committing
  to a deployable plan; surface blockers rather than silently relocating.
- Use Search managed identity for service-to-service embedding/Blob access,
  APIM caller validation, and APIM managed identity for backend inference.
  Scope RBAC to the required resources; do not enable shared keys to make an
  experiment pass.
- Define infrastructure, tier selection, authentication, and gateway policies
  in Bicep first. Notebooks consume deployed behavior through SDKs and generated
  settings; they do not patch infrastructure drift.
- Experimental error capture is explicitly required for comparative evidence.
  Keep it narrow to the selected experiment/stage, preserve the original error,
  and never turn failure into a successful result or silent fallback.
- Preserve canonical setup/destroy flows and existing notebook hygiene gates.
  Keep added runtime files and dependencies self-contained in this demo.
- Additional APIM instances incur ongoing capacity charges when idle; embedding,
  Storage, Search, and telemetry operations may add usage charges. No live Azure
  deployment, paid test, cutover, or deletion is authorized by this specification.
  Obtain explicit live-operation approval for the agreed resources/SKUs, then
  clean up validation-created resources and verify applicable purges without
  deleting pre-existing resources. Notebook cleanup must be explicit, not
  automatic at invocation completion, and must not depend on in-memory variables
  from successful experiment stages. Use the recorded subscription and exact
  experiment-owned service targets, not broad resource-group deletion.

## Existing context

Bounded discovery follows
[the Azure Demo Authoring workflow](../../.github/skills/azure-demo-authoring/references/workflow.md).
Paths below are repository-relative.

- `demos/byom01-capability-testing/infra/main.bicep` — consumer Foundry/project,
  Standard APIM with system-assigned identity, and Search S1. Search currently
  has no configured identity or ingestion pipeline. Reuse this foundation,
  adapting only the necessary Search/experiment infrastructure.
- `demos/byom01-capability-testing/infra/backend.bicep` — separate backend
  Foundry account/project and GPT-5.4 deployment. Preserve the existing model
  and add only the required embedding deployment.
- `demos/byom01-capability-testing/infra/gateway.bicep` and
  `infra/gateway-policy.xml` — GPT-5.4 Responses API, caller allowlist,
  managed-identity backend access, and `byom01-gateway` project connection.
  Its Responses-specific contract is not an embeddings implementation.
- `demos/byom01-capability-testing/notebooks/01_deploy_infra.ipynb` and
  `02_configure.ipynb` — existing deployment/configuration and generated-settings
  journey. Preserve successful-operation handoff rather than editing
  `env/.env` manually.
- `demos/byom01-capability-testing/README.md` and `metadata.json` — currently
  exclude Search ingestion. Update those boundaries when implementing this
  approved extension; preserve recorded results of earlier experiments.
- `specs/006-byom-connected-model/` — existing GPT-5.4 connected-model contract;
  not proof that connected embedding models are callable by Search.
- `specs/012-hosted-agent-review/spec.md` — complex MAF follow-up and reserved
  notebook 09; leave deferred.

Official capability evidence, checked during discovery:

- [Azure OpenAI Embedding skill](https://learn.microsoft.com/en-us/azure/search/cognitive-search-skill-azure-openai-embedding)
  and [Azure OpenAI vectorizer](https://learn.microsoft.com/en-us/azure/search/vector-search-vectorizer-azure-open-ai)
  document separate indexing/query configurations using resource endpoints and
  deployment IDs.
- [Search model calls through APIM](https://learn.microsoft.com/en-us/azure/search/search-how-to-configure-azure-openai-api-management)
  documents the native embeddings route and currently lists Premium v2 as the
  only officially supported APIM tier, excluding classic tiers. Test classic
  Premium as an experiment without claiming official support.
- [Foundry connected models](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/connected-models)
  currently lists Foundry IQ/Azure AI Search among unsupported features.
  The connected-model embedding probe has been removed; connection registration
  does not prove an embeddings inference contract.
- [APIM v2 tiers](https://learn.microsoft.com/en-us/azure/api-management/v2-service-tiers-overview)
  documents that classic-to-v2 in-place upgrades are unavailable. Isolated
  services avoid switching one existing instance between incompatible tiers.

## Assumptions

- The user originally approved four-path experimentation rather than the earlier proposed
  gateway replacement. The direct baseline provides a comparison, not a
  prerequisite or fallback for the gateway experiments.
- The same backend embedding deployment can serve the gateway experiments;
  the baseline needs its own matching deployment in the consuming account.
- If a route cannot be configured or invoked under the available service/API
  contract, record the exact blocker and leave dependent stages untested. Do
  not fabricate results or introduce a custom proxy to claim compatibility.
- Specification approval authorizes this spec only. Planning, implementation,
  and live execution remain separate steps.
