# Implementation Plan: Search Vectorization Experiments

**Date**: 2026-11-25 | **Spec**: [Approved scope](./spec.md)

**Git branch**: `feat/byom-prompt-agent` (unchanged)

**Active feature**: `013-search-vectorization-experiments` (resolved by Spec Kit
from `.specify/feature.json`, independently of the Git branch)

**Status**: Implementation authorized after Tasks and delivered for user-run
notebook testing. No live Azure execution or feasibility results have been
collected.

**Approved change (2026-11-27):** Remove the connected-model embedding probe
from the active notebook and comparison. Leave previously deployed resources
untouched. Each run starts with fresh results; saving overwrites prior evidence.
The remaining journey is direct Foundry, Premium
classic, and Premium v2. Original C02 implementation details below are historical,
not instructions to deploy or run that experiment.

**Approved split (2026-11-27):** Replace the combined notebook with three
route-specific `experiment_search_*.ipynb` notebooks. They have matching cell
counts and order, separate result files, and one ownership manifest per Premium
gateway. Each Premium cleanup operates only on its own target. Earlier
single-notebook implementation details below are historical.

**Approved deployment fix:** The Premium classic deployment reported that the
`azuremonitor` logger did not exist. Declare the Azure Monitor logger in the
shared embedding API Bicep and reference it from the API diagnostic. Validate
the template offline; a user-run deployment is needed to verify the Azure fix.

**Approved rerun fix (2026-11-30):** Read-only Azure inspection found an owned,
successfully provisioned Premium classic service and a same-named deleted record.
Both Premium notebooks must update an owned live service without checking deleted
records; only creation when no live service exists is blocked by a deleted record.
Preserve ownership validation and do not purge records as part of deployment.

## Summary

### Approved optional embedding key (2026-12-09)

| Source | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/app/search_experiments.py` | Adapt | Add an optional keyword to index/skillset builders and `configure`; forward it to SDK `api_key` for both embedding definitions. Keep credentials outside the result-serialized `Configuration` dataclass. |
| `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` | Adapt | Consume `EMBEDDING_API_KEY`, announce key versus Search managed identity, and pass it only into configuration. |
| `demos/byom01-capability-testing/env/.env.example`, `README.md` | Adapt | Document the separate optional secret, native `api-key` header and reconfiguration after rotation. |
| `demos/byom01-capability-testing/infra/search-embedding-api.bicep`, other infra, metadata and setup/destroy notebooks | Reuse unchanged | Existing external gateway accepts keys per user confirmation; do not modify the Bicep gateway's identity path or live resources. No service/journey change. |

Microsoft Learn's Azure OpenAI embedding skill documentation confirms `apiKey`
supersedes identity and is sent as `api-key`. Use the same SDK option on the
query vectorizer. Offline verification must inspect actual SDK-serialized index
and skillset definitions for absent/empty/key paths, mock `configure` forwarding,
and verify announcements/result JSON do not contain the synthetic key.
Check notebook syntax, Pylance diagnostics and saved call signatures. No real
secrets or live Azure operations are required for these checks.

### Approved optional Search admin key (2026-12-09)

| Source | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/infra/main.bicep` | Reuse unchanged | Already declares `aadOrApiKey`; user confirms the existing service permits API keys. |
| `demos/byom01-capability-testing/app/search_experiments.py` | Adapt | Widen the four Search credential annotations to include SDK `AzureKeyCredential`; retain existing SDK calls. |
| `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` | Adapt | Select `AZURE_SEARCH_API_KEY` when nonempty, otherwise Entra; pass a separate Search credential to all four shared Search operations, leaving Blob unchanged. |
| `demos/byom01-capability-testing/env/.env.example`, `README.md` | Adapt | Document admin-key requirement, method announcement and restart instructions. |
| `demos/byom01-capability-testing/metadata.json`, setup/destroy notebooks | Reuse unchanged | Same services and journey; no dependency or platform changes. |

Verify absent/empty/key paths with synthetic credentials and mocked SDK clients;
check both keys remain isolated, all Search call sites use the selected credential,
and results/output omit keys. Validate notebook syntax and Pylance helper
diagnostics. Live verification remains user-operated; no credential reads.

### Approved optional Blob account key (2026-12-09)

| Source | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/infra/search-foundation.bicep` | Reuse unchanged | Preserve `allowSharedKeyAccess: false`; user confirmed the existing external account permits keys. No infrastructure or live changes. |
| `demos/byom01-capability-testing/app/search_experiments.py` | Adapt | Add an optional keyword-only Blob connection string to `configure`; retain the managed-identity resource connection when absent. Never copy it into results. |
| `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` | Adapt | Select a configured account key or DefaultAzureCredential for Blob uploads and pass the same selection to the indexer. Keep Search/APIM authentication unchanged and announce the Blob method. |
| `demos/byom01-capability-testing/env/.env.example`, `README.md` | Adapt | Document the optional local secret, precedence and existing-account-only constraint. |
| `demos/byom01-capability-testing/metadata.json`, setup/destroy notebooks | Reuse unchanged | No new service, dependency or notebook journey. |

Use the existing storage resource ID for its account name and endpoint for Blob
requests. Preserve environment-over-dotenv precedence. Verify syntax, Pylance
diagnostics/call compatibility, and both paths with mocked SDK clients and
synthetic credentials, including no credential leakage into results. No new test
framework, live Azure operations or output stripping is required.

### Approved existing-gateway delta (2026-11-30; runtime now notebook 12)

| Source | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/experiment_search_premium_v2.ipynb` | Adapt | Reuse its shared upload/configure/index/query/evidence flow for baseline notebook 12; only gateway deployment is extracted to notebook 11. Preserve existing APIM settings, separate Search names/results and retained shared gateway. |
| `demos/byom01-capability-testing/infra/search-embedding-api.bicep`, `infra/backend-access.bicep` | Reuse unchanged | Native embedding operation, Search caller identity, keyless backend access and Azure Monitor diagnostics. |
| `demos/byom01-capability-testing/infra/search-existing-gateway.bicep` | New | Compose those modules against existing APIM/Search resources; never redeclare the service, SKU, identity or Responses API. |
| `demos/byom01-capability-testing/app/search_experiments.py` | Reuse unchanged | Identifier `existing-apim` naturally generates a distinct index/skillset/indexer name. |
| `demos/byom01-capability-testing/infra/search-embedding-connection.bicep` | Do not reuse | The removed connected-model probe uses the project identity and v1 route, not native Search embeddings. |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Adapt | Document shared prerequisites, measured Standard compatibility and no gateway deletion. |

Use the generated subscription, APIM identity/resource ID and shared workspace.
Compile the wrapper, validate notebook Python/JSON and exact shared-cell equality,
then run the existing notebook hygiene gate. No new dependencies or live calls.

Extend `demos/byom01-capability-testing/` with three matching notebooks testing
indexing/query-time embedding routes. Include a direct consuming-Foundry
comparison without requiring it before provisioning the two expensive Premium gateways.
Each Premium notebook explicitly deletes and purges its own gateway. Preserve the
existing Standard gateway and GPT-5.4 connection.

Use the same ten synthetic source documents, chunking, model/version/dimensions,
and text queries for all configurations. Success means observed indexing and
query-time behavior through the selected route, not merely deployed resources.
Unsupported-route failures are findings; they are not successful vectorization.
Use descriptive route identifiers without old-format compatibility; retain
existing Search object names.

## Existing sources and reuse decisions

Paths are relative to the repository root.

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/infra/main.bicep` | Consumer/project, Standard APIM, Search S1; Search has no identity or explicit RBAC authentication configuration | Adapt | Define Search system identity and Entra data-plane access in the authoritative resource; retain its name, SKU, replicas, partitions, and networking. Do not change the existing APIM tier/name. |
| `demos/byom01-capability-testing/infra/backend.bicep` | Separate key-disabled Foundry account/project and GPT-5.4 deployment | Reuse unchanged | Add embeddings through an account-scoped deployment module without changing GPT-5.4 or redeclaring the account. |
| `demos/byom01-capability-testing/infra/gateway.bicep`, `infra/gateway-policy.xml`, `infra/backend-access.bicep` | Project caller validation, APIM managed-identity backend access, Responses-specific policy and connection, existing workspace | Adapt structure only | New embedding resources/policies reuse scoped-identity and connection patterns. Do not run the Responses body-validation policy on embedding requests or change its connection. |
| `demos/byom01-capability-testing/notebooks/01_deploy_infra.ipynb` | **Select Backend Model and Check Quota**, **Compile Bicep**, **Deploy Bicep**, and **Write env/.env** | Adapt | Reuse catalog/quota, compilation, SDK deployment, and successful-output handoff for shared embedding/Storage prerequisites. Premium gateways are deployed only from the experiment notebook. |
| `demos/byom01-capability-testing/notebooks/02_configure.ipynb` | **Compile Gateway Bicep**, **Deploy Gateway Configuration**, and **Read Registered Connection** | Reuse patterns | Copy necessary small cells into the experiment notebook with experiment-specific template/parameter/output substitutions. Leave the existing configure flow unchanged. |
| `demos/search01-private-endpoints/notebooks/03_configure.ipynb` | **Step 3 - Upload PDFs to Blob with DefaultAzureCredential** | Adapt | Copy the Blob SDK/file-upload loop; replace NASA PDFs/container/env names with ten checked-in synthetic Markdown files and generated Storage settings. Reject its private networking and downloaded corpus. |
| `demos/search02-hybrid-pagination/app/fixture.py` | `declared_index` and `verify_index`: typed Search schema and SDK configuration | Adapt structure only | Reuse basic Search client/field patterns. Reject synthetic 16-dimensional vectors, pagination fixtures, and the explicit prohibition on vectorizers; this experiment must call a real embedding model. |
| `demos/byom01-capability-testing/app/notebook_helpers.py` | Azure CLI executable resolution only | Reuse unchanged | Resolve Bicep CLI for compilation; do not introduce a new CLI/auth framework. |
| `demos/byom01-capability-testing/notebooks/00_setup.ipynb`, `notebooks/X_destroy.ipynb` | Canonical setup/destroy flow | Reuse unchanged | Dependency installation already reads requirements; targeted Premium teardown belongs to the new experiment notebook. |
| `demos/byom01-capability-testing/requirements.txt`, `env/.env.example`, `README.md`, `metadata.json` | Existing dependencies, settings contract, demo scope and recorded results | Adapt | Add only necessary SDKs, generated Search/Storage/model settings, experiment/cost/cleanup guidance, and accurate scope. Preserve prior evidence. |
| `specs/006-byom-connected-model/`, `specs/012-hosted-agent-review/spec.md` | GPT-5.4 connection decisions and deferred notebook 09 | Reuse unchanged | Neither proves embedding compatibility. Keep the hosted workflow deferred; use the Search experiment notebooks. |
| `.pre-commit-config.yaml`, `.github/workflows/notebook-metadata-check.yml` | nbstripout removes outputs and kernel display names; CI runs existing gates | Reuse unchanged | Apply to touched notebooks without weakening checks or adding a new test framework. |

## Technical decisions and constraints

### Shared foundation and model selection

- Keep all runtime additions in the BYOM demo. Use Bicep for Storage, embedding
  deployments, Search identity/authentication, RBAC, gateway services, policies,
  connections, and diagnostic settings. Do not patch platform configuration in
  notebook Python.
- Adapt `main.bicep` for Search identity and RBAC-enabled data-plane authentication,
  preserving existing authentication options unless the experiment requires a
  narrower change. A notebook user's Search permissions do not flow to the
  embedding endpoint.
- Add `infra/embedding-deployment.bicep` referencing an existing Foundry account.
  Add `infra/search-foundation.bicep` to compose matching embedding deployments
  in the consumer/backend groups, a public authenticated StorageV2 Standard_LRS
  account/container with shared-key access disabled, and required service roles.
  Deploy it from notebook 01 after the existing resources are available.
- Target `text-embedding-3-small` with 1,536 dimensions for this small corpus.
  Resolve one current, nondeprecated version supported in both UK South and
  Sweden Central through the existing catalog pattern. Use the same supported
  pay-per-token deployment SKU and smallest accepted capacity in both locations,
  checking catalog capacity increments and available quota before deploying.
  Never change GPT-5.4's version/capacity or silently substitute regions/models.
  Actual subscription quota and deployability remain live checks.
- Add outputs to the generated `env/.env` handoff only after foundation deployment
  succeeds: Storage endpoint/resource/container and both embedding deployment
  identifiers, endpoints, model/version/SKU/capacity/dimensions. Keep existing
  settings/comments intact; no keys or manual generated-value editing.
- Search receives Storage Blob Data Reader on the source container/account and
  Cognitive Services OpenAI User on the consuming Foundry account for C01.
  APIM identities receive Cognitive Services OpenAI User only on backend Foundry.
  The notebook user needs Search Service Contributor, Search Index Data Reader,
  Storage Blob Data Contributor, workspace query access, and deployment/RBAC
  permissions appropriate to the selected operations. Document these
  prerequisites; do not automatically grant broad user/subscription roles.
- Preserve the generated subscription and consumer/backend locations. Resolve
  them from existing settings, not the first enabled subscription. Keep endpoints
  public/authenticated and backend local authentication disabled.

### Four configurations and exact protocol boundaries

Use one configuration definition per ID, feeding the same Search construction
logic. Store the submitted non-secret endpoint/model settings with each result.
Prefer Azure Search SDK typed models with an explicit supported API version;
verify its serializer against the selected service contract during implementation.
Use SDK authenticated requests for an unexposed property only if necessary, not
another embedding implementation.

| ID | Search embedding target | Contract and interpretation |
|---|---|---|
| C01 | Consuming Foundry resource endpoint + local embedding deployment ID | Native Azure OpenAI embedding skill and vectorizer. This is the no-APIM comparison, not a gateway prerequisite. |
| C02 | Consuming Foundry project endpoint + a distinct embedding connection/model reference | Explicit compatibility probe, not a documented working embeddings contract. Try the candidate native skill/vectorizer configuration using the generated project endpoint as `resourceUri` and `<embedding-connection>/<deployment>` as `deploymentId`; record submitted settings and any SDK/service/route rejection. Do not use the GPT-5.4 connection or silently change the target to APIM. |
| C03 | New classic Premium APIM gateway base URL + backend embedding deployment ID | Same native skill/vectorizer settings as C04 except the selected gateway. Officially unsupported tier; measure actual behavior. |
| C04 | New Premium v2 APIM gateway base URL + backend embedding deployment ID | Documented native Search/APIM path. Deployment alone does not establish success. |

For C03/C04, Search appends
`/openai/deployments/<deploymentId>/embeddings?api-version=2023-05-15`.
The APIM API must accept that exact path. Forward only the configured deployment
to the generated backend endpoint, preserving the embedding input and supported
operation API version. Reject mismatching deployments. Do not require a Responses
`model` property in the native embeddings request body.

For C02, create a separate static-model connection using the existing
`ApiManagement`/`ProjectManagedIdentity` pattern, with a distinct name such as
`byom01-embedding-gateway`. Its target is an embeddings-capable OpenAI v1 base
on the existing Standard gateway, with a corresponding `/embeddings` operation.
Retain the existing GPT-5.4 connection/Responses API untouched. Do not invent an
`upstreamSurface: embeddings` value: the existing `responses` value is not proof
that such an enum/metadata contract exists. Inspect the published connection
schema and actual saved properties; registration may itself fail.

The C02 native candidate is intentionally unverified: the built-in Search skill
may reject the project URL or compound deployment reference, and Foundry may not
resolve embeddings through a project connection at all. Record the precise
rejection stage, not a generic assertion that inference was attempted. If no
connection can be registered, record configuration-blocked and mark downstream
Search stages not run. Documentation alone must not be presented as a completed
runtime test. No proxy service, local embedding call, alternative protocol retry,
or alternate target is part of this experiment.

APIM validates tenant, Cognitive Services token audience, and allowed caller
object ID. C03/C04 allow the Search identity; the C02 operation allows the Foundry
project identity. APIM obtains its own backend token with
`authentication-managed-identity`. Connection registration and Search creation
errors remain explicit experiment results rather than being hidden by fallback.

### Search pipeline and synthetic corpus

- Add `data/education-support/` with exactly ten clearly synthetic UTF-8 Markdown
  files. Use a fictional education-support partnership rather than town planning:
  attendance support, travel assistance, SEND access, digital inclusion,
  early-years transition, school meals, family language support, staff training,
  post-16 pathways, and programme delivery/review.
- Give each file a clear title and several useful passages with fictional named
  people/organizations/places, dated actions, budgets or counts, and varied
  perspectives. Include a few natural multilingual passages for later translation.
  Unicode is justified in these source documents. Do not include real pupil data.
- Adapt the existing Blob upload loop, overwrite only this corpus's known blob
  names, and display the count/names. Use DefaultAzureCredential for data-plane
  clients and announce Entra authentication without printing credentials.
- Use a shared managed-identity Blob data source with a keyless
  `ResourceId=<storage-resource-id>;` connection string. Index ordinary Markdown
  content as document text; do not introduce OCR or external data downloads.
- For C01-C04 use distinct, deterministic index/skillset/indexer names under a
  demo experiment prefix. Each skillset splits content identically and embeds
  the chunks. Start with character-based Text Split settings (2,000 characters,
  200 overlap), shared across configurations, and index projections for chunks.
- Index fields: chunk key, parent ID, title, source filename/path, chunk text,
  and 1,536-dimensional vector. Use the same cosine HNSW profile and Azure OpenAI
  vectorizer linkage for every configuration. Map the source/title fields through
  projections so all ten contributing sources can be checked.
- No automatic indexer schedule. Capture a run's start/status/errors, wait for
  completion with a bounded timeout, and verify zero failed documents and
  nonempty vectors for baseline acceptance. Reset/run only the selected
  experiment indexer on rerun so cached state cannot masquerade as a new test.
- Keep three fixed paraphrased English queries with expected source filenames in
  the notebook, covering attendance, travel support, and language assistance.
  Use `VectorizableTextQuery` and top three results, displaying title/source,
  passage, and score. Do not precompute vectors, use keyword/hybrid fallback,
  or add an answering LLM. Check expected-source retrieval, not invented ranking
  equivalence across deployments.

### Premium deployment, ownership, and teardown

- Add `infra/search-embedding-gateway.bicep`, parameterized only for the two
  approved Premium SKUs and deterministic, distinct service names. Create one
  unit each (`Premium` and `PremiumV2`), system identities, native embeddings
  routes, backend roles, and Azure Monitor diagnostics. Keep both available
  until the explicit final cleanup. Never edit the Standard service's SKU.
- Before creating either Premium service, record its resolved subscription,
  group, location, name/ID, deterministic deployment name, and run ownership in
  its ignored `env/search-experiment-premium-classic.json` or
  `env/search-experiment-premium-v2.json` manifest. A matching name is not ownership.
  Check existing targets: resume only a previously recorded experiment-owned
  service with matching ownership markers; refuse to adopt an unrelated service.
  Tag created services with the persisted experiment owner ID in Bicep.
- Maintain deployment states before submission and after successful readback.
  A partial/failed deployment stays visible for cleanup, not overwritten with
  success-shaped outputs. Keep reusable shared settings separate from Premium
  readiness so one failed deployment cannot invalidate the other experiment.
- Final **Delete Gateway**, **Purge Deleted Gateway**, and
  **Verify Gateway Cleanup** cells reload that notebook's manifest and credentials independently.
  Display its exact target; running the cell initiates cleanup. Delete the
  existing owned service, await completion, then purge applicable deleted-service
  records by the saved location/name and verify live/deleted targets are absent.
  Use `azure-mgmt-apimanagement` SDK operations, not CLI subprocess deletion.
- Treat not-found as idempotent cleanup success only for a precisely recorded
  target. Permission failures/timeouts/other errors remain visible. Do not purge an unrelated
  prior soft-deleted service or proceed if ownership cannot be established.
- Remove only experiment-created backend role assignments for the deleted
  Premium identities, using saved exact IDs; preserve existing Standard gateway
  access and all pre-existing assignments. Keep deletion/verification status in
  the manifest; do not erase the cleanup targets on failure.
- Retain shared Storage/models/Search configuration for later experimentation;
  document that these can still incur charges. Targeted optional removal of C02
  embedding API/connection resources must not touch the Responses route.
  Full-demo cleanup continues to use the canonical destroy journey.

### Evidence, notebook layout, and dependencies

Use Azure Monitor `GatewayLogs` diagnostic settings with resource-specific
`ApiManagementGatewayLogs` in the existing generated workspace. Configure
embedding-API diagnostics for full sampling, zero logged body bytes, and no
credential headers. This uses resource logs rather than the temporarily removed
Application Insights managed-identity logger; do not restore or change that
unrelated logger as part of this feature.

Capture gateway resource ID, API/operation, backend URL/deployment, request and
backend response codes, correlation ID, and timestamps. Run stages serially and
filter logs to their exact service/API/deployment and saved stage time window;
capture request correlation details when available. Run no parallel embedding
tests on the experiment APIs during measurement. Require successful backend
records for both indexing/query stages before claiming verified routing.
Delayed/unavailable logs remain route-evidence pending, separately from successful
Search results. Requery evidence without repeating inference.

Keep compact results under ignored `outputs/search-experiment-results.json`,
including C01-C04, submitted non-secret configuration, stage timing/status,
indexer counters/errors, each query's retrieved sources/passages, and routing
verification state. Record configuration/indexing/query errors narrowly at the
experiment boundary; preserve underlying type/code/message. Unrelated programming
errors must still raise. Do not add a generic catch-and-continue execution engine.

Notebook headings:

1. **Load Experiment Settings**, **Upload Source Documents**.
2. Configure, index, and query **Search Without APIM**.
3. **Confirm Premium Costs and Targets**, then deploy, configure, index, and
   query **Premium Classic** and **Premium v2**.
4. **Check Gateway Evidence**, **Compare Results**. Each stage saves results.
5. **Delete Premium Gateways**, **Purge Deleted Premium Gateways**,
   **Verify Premium Cleanup**.

Reuse SDK/Bicep compilation cells from notebook 02 and its existing CLI resolver.
All Azure CLI fallbacks retain explicit stderr/stdout on failure. Reuse SDK
management credentials pinned to the generated subscription; runtime data-plane
calls use DefaultAzureCredential and deployed service identities.

Add only `azure-search-documents`, `azure-storage-blob`, and
`azure-mgmt-apimanagement` to requirements, selecting stable compatible versions
after checking the required classes/operations. Reuse existing identity,
management, HTTP, and log-query packages. Do not introduce pandas, evaluation
SDKs, agent tooling, or a new test framework. Keep common Search setup/run/query
logic in a small demo-local `app/search_experiments.py` only for reuse across the
four paths; keep deployment, confirmations, and cleanup obvious in the notebook.

### Capability evidence and remaining live checks

- [Embedding skill](https://learn.microsoft.com/en-us/azure/search/cognitive-search-skill-azure-openai-embedding)
  and [vectorizer](https://learn.microsoft.com/en-us/azure/search/vector-search-vectorizer-azure-open-ai):
  native endpoints, deployment IDs, supported `text-embedding-3-small` model,
  dimensions, and managed-identity authentication.
- [Search/APIM integration](https://learn.microsoft.com/en-us/azure/search/search-how-to-configure-azure-openai-api-management):
  Premium v2 support boundary, exact native embeddings URL, Cognitive Services
  token audience, and distinct gateway/backend identities.
- [Connected models](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/connected-models):
  no documented embedding surface and Search listed unsupported. C02 is a probe,
  not a promised integration.
- [APIM regional availability](https://learn.microsoft.com/en-us/azure/api-management/api-management-region-availability):
  UK South lists Premium v2 available as of this planning review. This does not
  verify the user's subscription capacity or policy.
- [Search Storage identity](https://learn.microsoft.com/en-us/azure/search/search-howto-managed-identities-storage):
  keyless `ResourceId` data source contract.
- [APIM Azure Monitor logs](https://learn.microsoft.com/en-us/azure/api-management/api-management-howto-use-azure-monitor)
  and [table fields](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/apimanagementgatewaylogs):
  resource-log destination and backend evidence independent of App Insights logger.
- [APIM purge contract](https://learn.microsoft.com/en-us/rest/api/apimanagement/deleted-services/purge?view=rest-apimanagement-2024-05-01):
  subscription/location/name-scoped asynchronous purge and verification.

During implementation, verify current resource schemas and stable SDK signatures,
including the `PremiumV2` SKU enum and deployment/diagnostic contracts, before
writing code. Preserve existing stable Bicep API versions unless a required field
is missing. Search references currently disagree on the newest API version; select
one published stable version supporting native skills/vectorizers and record it,
using the same version across configurations rather than assuming a preview is
necessary. Regional model version/SKU/quota, RBAC propagation, route acceptance,
logging, and actual deletion/purge remain explicitly unverified until authorized
live execution.

## Changed files and validation

Paths in this table are under `demos/byom01-capability-testing/` unless stated.

| Path | Necessary change | Acceptance / validation |
|---|---|---|
| `infra/main.bicep` | Search identity and Entra access configuration only | Compile; C01 identity/readback and unchanged foundation settings (SC-002/007). |
| `infra/embedding-deployment.bicep`, `infra/search-foundation.bicep` (new) | Shared embeddings/Storage/service RBAC and outputs | Compile; same model settings in both accounts, keyless ingestion (SC-001/002). |
| `infra/search-embedding-gateway.bicep`, embedding API/policy modules (new) | Two isolated Premium services, scoped access, minimal resource logs | Compile/XML validation; submitted routes and backend evidence (SC-003/005/007). |
| `notebooks/01_deploy_infra.ipynb`, `env/.env.example` | Shared prerequisite deployment and generated settings only | Notebook syntax/hygiene; no Premium deployment here; successful-output handoff. |
| `notebooks/experiment_search_*.ipynb` (new) | Three matching, independent routes with per-Premium deployment and cleanup | SC-001 through SC-008. |
| `app/search_experiments.py` (new, limited to repeated Search logic) | Common index/skillset/indexer/query construction and stage results | Focused syntax/type checks; one pipeline definition feeds all routes. |
| `data/education-support/*.md` (new, exactly ten) | Reusable synthetic corpus | Ten contributing baseline sources and expected-source query checks (SC-001/002). |
| `requirements.txt`, `README.md`, `metadata.json` | Minimal dependencies, scope, costs, permissions, run/cleanup instructions | Install from setup; docs distinguish support, attempts, results, and remaining charges. |
| Repository `.gitignore` | Ignore each Premium ownership manifest; existing outputs JSON rule covers results | No ownership manifests, secrets, or run outputs committed. |

### Offline checks

Compile only changed/new Bicep templates using built-in Bicep tools; parse embedding
policy XML and check substitutions. Validate touched notebook Python syntax and
new module types with the existing interpreter/Pylance tooling. Run
`pre-commit run --files <touched-notebooks> --show-diff-on-failure` to preserve the
existing nbstripout gate. Check the corpus has exactly ten files and the fixed
queries name actual expected sources. No new automated test suite is needed:
the measured Azure scenario is the acceptance test. Do not install dependencies
until requirements change or an existing validation fails for missing tooling.

### Live journey (requires explicit authorization)

Follow the existing [demo run instructions](../../demos/byom01-capability-testing/README.md)
with the amended shared prerequisite deployment, then run each Search experiment
notebook independently. Each uploads, configures, indexes and queries; each Premium
notebook also deploys its gateway, checks evidence and
deletes/purges/verifies its own gateway. Each stage saves its results. The Premium
tests do not depend on the no-APIM result.

Pass the baseline only when all ten sources contribute, vectors are present, and
the fixed text queries retrieve expected sources. Record Premium route successes,
failures, and untested stages separately. C03 failing does not block C04. Do not
equate different nearest-neighbor rankings with route failure.

Verify GPT-5.4 still responds through the original connected-model path;
obtain live-call approval as part of the agreed validation
scope. Missing gateway evidence remains pending even when Search succeeds.
After final cleanup, verify both Premium services and applicable deleted records
are absent and report any remaining experiment resources/charges.

For assistant-run validation, inventory experiment-created resources before
changing anything and remove only those, including added shared prerequisites
if created solely for that validation. Never delete existing consumer/backend
groups as validation cleanup. Distinguish notebook's Premium-only teardown from
full validation cleanup in the final report.

### Constitution check

Before and after design: consistent with the
[constitution](../../.specify/memory/constitution.md), approved spec, and
[authoring workflow](../../.github/skills/azure-demo-authoring/references/workflow.md).
Azure Demo Authoring, Spec Kit Plan, and Microsoft Foundry guidance were loaded.
Use existing Bicep/SDK deployment patterns, not azd/agent scaffolding. Platform
changes are Bicep-first, notebooks consume them, canonical setup/destroy remains
unchanged, and existing CI gates remain intact. Error capture is limited to the
explicitly approved comparative experiment; no catch-and-explain workaround or
authentication fallback is introduced.

No unapproved architecture change or blocking scope choice is identified. C02
has no documented working contract, but an honest configuration-stage rejection
is within the approved experiment. Do not describe that as a successful runtime
integration or an executed check before it is actually attempted.

## Deferred artifacts

None. Keep decisions and concise feasibility evidence in this plan. The notebook
and README will supply the runnable journey; no separate research, contract,
data-model, or quickstart files are needed.

## Implementation contract notes

**Backend cleanup follow-up:** Add
`demos/byom01-capability-testing/notebooks/X_destroy_backend.ipynb` and update
the demo README. Reuse existing Azure management SDK credentials and the
canonical destroy flow's review/delete/purge/verify intent, not its broad purge
fallback or single-group targeting. Require explicit subscription, group,
location and account; support partial deployment by allowing missing settings
to be supplied in the notebook. Two confirmation flags default to false.
Leave the user's modified canonical destroy notebook untouched. Validate syntax
and existing notebook hygiene offline; user-run Azure deletion is separate.

- Stable package versions inspected on 2026-11-25: Search 12.1.0, Blob 12.31.1,
  APIM management 5.0.0. Requirements bound their current major versions.
  Search uses published stable API `2025-09-01` consistently across configurations,
  rather than guessing the newest API from conflicting references. The installed
  Search SDK exposes `index_projection` (singular) on its skillset model.
- APIM management signatures verified locally: `begin_delete(resource_group_name,
  service_name)`, `get_by_name(service_name, location)` and
  `begin_purge(service_name, location)`. Cleanup uses those SDK methods, not CLI.
- C02's v1 gateway policy validates the body model and forwards to
  `/openai/v1/embeddings`. Its gateway evidence therefore filters the exact
  service/API/operation/backend v1 path; model selection is policy-validated,
  not claimed visible in a backend deployment URL or logged body. C03/C04
  additionally filter the native deployment-specific path.
- Backend role assignment names retain the existing
  `guid(backend.id, principalId, role-guid)` convention. The cleanup notebook
  recovers that exact target from an ownership-verified partially deployed
  service if deployment outputs were lost, saving it before deletion.
- Two small Bicep-only supporting files are needed by resource scope/protocol:
  `infra/search-foundation-access.bicep` for account-scoped access and
  `infra/search-embedding-v1-policy.xml` for C02's body-model v1 contract.
  They remain demo-local; the existing Responses policy is unchanged.
- The experiment notebook includes **Check Local Definitions**, a no-Azure
  first test for syntax, corpus shape and SDK wire serialization. Notebook
  execution is left to the user as requested; no inline test/deployment snippets
  are required in chat.
