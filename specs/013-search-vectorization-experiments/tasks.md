---
description: "Dependency-ordered tasks for Search vectorization experiments"
---

# Tasks: Search Vectorization Experiments

**Approved change (2026-11-27):** Remove the connected-model embedding test
from the active journey and comparison. Completed C02 tasks below document
historical work only; leave deployed resources untouched. Each run starts with
fresh results and overwrites prior results when saved.

**Approved split (2026-11-27):** Replace the single Search notebook with three
matching route-specific experiment notebooks. Each Premium notebook deploys
and cleans up only its own gateway; results and manifests are separate.
Completed single-notebook tasks below are historical.

**Inputs**: [Specification](./spec.md), [implementation plan](./plan.md)

**Scope**: Three independent notebook journeys (P1 / US1), ten synthetic documents,
and their required Bicep/settings changes. Implementation was subsequently
authorized. Live Azure operations and notebook execution remain unrun; the user
requested notebook-based tests rather than inline snippets.

## Task-generation rules

Follow the approved plan's reuse decisions and the
[authoring workflow](../../.github/skills/azure-demo-authoring/references/workflow.md).
Keep infrastructure Bicep-first, existing setup/destroy notebooks unchanged, and
generated settings based on successful deployments. Preserve GPT-5.4 and the
existing Standard gateway. No new framework, test suite, alternate embedding
proxy, or silent fallback. C02 and C03 are experiments, not promised integrations.

## Tasks

- [X] T026 Add optional `EMBEDDING_API_KEY` handling in `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` and forward it through `demos/byom01-capability-testing/app/search_experiments.py` to both embedding skill and query vectorizer; retain identity when empty and exclude the secret from results.
- [X] T027 After T026, update `demos/byom01-capability-testing/env/.env.example` and `demos/byom01-capability-testing/README.md`; verify SDK-serialized key/identity definitions, mocked configure forwarding, credential isolation and secret-free output/results, notebook syntax, call compatibility and Pylance diagnostics offline.

Optional embedding key offline evidence (2026-12-09): six combinations of
absent/empty/nonempty embedding key with other client keys present/absent passed.
The actual notebook configure expression populated `apiKey` in both SDK-serialized
skill and vectorizer definitions only when supplied; resource/deployment values
and other credentials were preserved. Synthetic keys were absent from captured
announcements, result JSON and configuration repr. Notebook Python compiled;
seven saved notebook call sites bound to the updated signatures. Pylance reported
no helper diagnostics and confirmed the index-builder call is compatible.
No live Azure calls, real-key reads or gateway/infra changes were performed.

- [X] T024 Add optional Search admin-key selection and announcement to `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb`; use it for all four Search operations and widen credential types in `demos/byom01-capability-testing/app/search_experiments.py`. Keep Blob and APIM auth unchanged.
- [X] T025 After T024, update `demos/byom01-capability-testing/env/.env.example` and `demos/byom01-capability-testing/README.md`; verify both Search authentication paths, Blob isolation and no secret output/results offline, plus notebook syntax and Pylance diagnostics. No live Azure operations.

Optional Search auth offline evidence (2026-12-09): all six combinations of
absent/empty/nonempty Search key with Entra/key Blob credentials passed mocked
configuration, indexer execution, content checks and vector queries. The actual
notebook call expressions supplied the selected Search credential throughout;
Blob credentials remained separate. Captured announcements and result JSON
contained neither synthetic key. Notebook Python compiled and Pylance reported
no helper diagnostics. No real credentials or Azure calls were used.

- [X] T022 Add the approved optional connection string in `demos/byom01-capability-testing/app/search_experiments.py` and account-key selection for uploads/indexing in `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb`; preserve Entra defaults and never save credentials in results.
- [X] T023 After T022, document `SEARCH_STORAGE_ACCOUNT_KEY` in `demos/byom01-capability-testing/env/.env.example` and `demos/byom01-capability-testing/README.md`; verify both authentication paths offline with synthetic credentials, notebook syntax and Pylance diagnostics/call compatibility. Live notebook acceptance remains user-operated.

Optional Blob auth offline evidence (2026-12-09): absent/empty keys retained
Entra and the resource-ID indexer connection; a synthetic key selected
AzureNamedKeyCredential for ten mocked uploads and an SDK-parseable keyed Blob
connection for the indexer. No key appeared in captured method/upload output or
result JSON. Notebook Python compiled; all five saved `search.configure` calls
bound to the updated signature; Pylance reported no helper diagnostics. No Azure
calls, real-key reads, output stripping or infrastructure changes were performed.

- [X] T019 Add `demos/byom01-capability-testing/infra/search-existing-gateway.bicep` composing the existing native embedding API and backend-access modules against shared APIM/Search. Preserve Responses, connected GPT-5.4, tier, identity and authentication.
- [X] T020 After T019, add `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` (renumbered from 11), mirroring the experiments' shared upload/configure/index/query/evidence code. Use `existing-apim` Search names and results, no connected embedding model, and no gateway deletion/purge. Only gateway deployment is extracted to `11_configure_search.ipynb`; the baseline configures its own Search objects.
- [ ] T021 After T020, update README/metadata and validate Bicep compilation, notebook syntax, shared-cell equality, isolated names/results, no service-deletion calls and existing notebook hygiene offline. Do not execute Azure operations.

Baseline notebook offline evidence: the Bicep MCP compiler succeeded with no
diagnostics. Its compiled template adds only child configuration and scoped
backend access, not an APIM or Search service. The built-in notebook summary
confirmed 29 unexecuted cells; editor diagnostics reported no errors. Source
review confirmed separate `existing-apim` results and no deletion/purge calls.
README and metadata are updated. The Python validation script was declined;
subsequent checks use built-in tools only. Automated shared-cell equality and
the pre-commit hook have not run, so T021 remains open. No live Azure operations
were performed for the baseline notebook; Standard indexing/query/routing remain untested.

- [X] T001 Confirm the required stable SDK/resource contracts and update `demos/byom01-capability-testing/requirements.txt` with compatible `azure-search-documents`, `azure-storage-blob`, and `azure-mgmt-apimanagement` versions only. Check native embedding skill/vectorizer/index projections, Search RBAC/identity, `Premium`/`PremiumV2`, Azure Monitor diagnostics, APIM deletion/purge, and connection serialization. Record selected API versions and any concrete incompatibility in `specs/013-search-vectorization-experiments/plan.md`; do not invent an embeddings `upstreamSurface`, run live discovery, or install packages before changing the manifest.

- [X] T002 [P] [US1] Create exactly ten clearly synthetic UTF-8 Markdown documents in `demos/byom01-capability-testing/data/education-support/`: `attendance-support.md`, `travel-assistance.md`, `send-access.md`, `digital-inclusion.md`, `early-years-transition.md`, `school-meals.md`, `family-language-support.md`, `staff-training.md`, `post16-pathways.md`, and `programme-review.md`. Use a fictional education-support partnership, varied named entities, dates, figures, several passages per file, and some multilingual content; no real pupil/customer data or Brackenford reuse. Make attendance, travel, and language-assistance facts suitable for three later expected-source queries (FR-003).

- [X] T003 [US1] Adapt `demos/byom01-capability-testing/infra/main.bicep` to enable Search system identity and Entra data-plane access while preserving its name/SKU/networking and current APIM. Add `demos/byom01-capability-testing/infra/embedding-deployment.bicep` and `demos/byom01-capability-testing/infra/search-foundation.bicep` for matching embedding deployments in existing consumer/backend accounts, key-disabled public authenticated Blob Storage/container, Search Blob-reader access, and direct-Foundry inference RBAC. Accept generated model/version/SKU/capacity inputs, emit required settings, and leave `infra/backend.bicep`/GPT-5.4 unchanged (FR-001/002/004).

- [X] T004 [US1] Adapt `demos/byom01-capability-testing/notebooks/01_deploy_infra.ipynb` and `demos/byom01-capability-testing/env/.env.example` for the shared foundation. Reuse **Select Backend Model and Check Quota**, compilation, SDK deployment, and **Write env/.env** patterns: select matching current `text-embedding-3-small` version/SKU/capacity across the two existing regions, validate quota, deploy T003, and generate Storage/model settings after success. Preserve subscription targeting and unrelated settings, use 1,536 dimensions, and deploy no Premium APIM here.

- [X] T005 [US1] Add `demos/byom01-capability-testing/infra/search-embedding-api.bicep` and `demos/byom01-capability-testing/infra/search-embedding-policy.xml`. Adapt structural patterns from `infra/gateway.bicep`, `infra/gateway-policy.xml`, and `infra/backend-access.bicep` without editing their Responses resources: native `/openai/deployments/{deploymentId}/embeddings?api-version=2023-05-15` for C03/C04, a separate OpenAI v1 embeddings operation for C02, exact deployment validation, tenant/audience/caller validation, and APIM managed-identity backend access. Native input must not require a Responses-style body `model`. Add embedding-only, body/header-safe Azure Monitor resource-log diagnostics to the existing workspace (FR-005/006; SC-005/007).

- [X] T006 [US1] Add `demos/byom01-capability-testing/infra/search-embedding-gateway.bicep` to provision separate, deterministically named/tagged one-unit `Premium` and `PremiumV2` services using T005, with Search identity as the allowed caller and backend-scoped inference roles. Add `demos/byom01-capability-testing/infra/search-embedding-connection.bicep` to compose T005 on the existing Standard service for the Foundry project caller and attempt a distinct `byom01-embedding-gateway` static-model connection. Reuse only source-verified connection fields; do not mutate `byom01-gateway`, assume embeddings support, or change the Standard tier. Emit exact resource/role/API/connection IDs for evidence and cleanup (FR-005/006/008).

- [X] T007 [US1] Add `demos/byom01-capability-testing/app/search_experiments.py` for repeated Search-only setup/run/query logic. Adapt typed field/client patterns from `demos/search02-hybrid-pagination/app/fixture.py`, rejecting its fake vectors/pagination fixture. Share a keyless Blob data source, consistent Text Split (2,000 characters, 200 overlap), index projections, title/source/chunk fields, 1,536-dimensional vectors, cosine HNSW, and Azure OpenAI skill/vectorizer across deterministic C01-C04 index/skillset/indexer names. Capture submitted configuration, reset/run only the selected indexer, poll with a bound, and return real status/counters/errors and vectorized-text-query results. Preserve precise experiment errors; no broad catch-and-continue framework (FR-004/007; SC-002/003/004).

- [X] T008 [US1] Create `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` through **Query Direct Baseline** using T007. Reuse generated-setting loading and management SDK patterns from `notebooks/02_configure.ipynb`, the unchanged `app/notebook_helpers.py` CLI resolver, and the Blob upload loop under **Step 3 - Upload PDFs to Blob with DefaultAzureCredential** in `demos/search01-private-endpoints/notebooks/03_configure.ipynb`, substituting T002 files/generated Storage settings. Upload exactly ten known files, announce Entra authentication, index C01, verify all ten source documents contribute and vectors are present, and run three fixed paraphrased text queries with expected filenames/top-three title-passage-score results. A failed baseline limits comparative conclusions but does not block Premium deployment (SC-001/002).

- [X] T009 [US1] Add **Configure Connected Embedding Model** and **Run Connected-Model Experiment** to `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb`. Adapt **Compile Gateway Bicep**, **Deploy Gateway Configuration**, and **Read Registered Connection** from `notebooks/02_configure.ipynb` for T006's separate connection. Probe C02 using the generated consuming project endpoint as `resourceUri` and the embedding connection/model reference as `deploymentId` through T007. Save actual registration/configuration/indexing/query outcomes and original errors; mark dependent stages not run when blocked. Never replace the candidate endpoint with APIM/backend or report documentation review as a runtime attempt (SC-003/004/007).

- [X] T010 [US1] Add **Confirm Premium Costs and Targets**, **Deploy Premium Classic**, **Deploy Premium v2**, and the two Premium experiment sections to `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb`. Copy the existing Bicep compilation/SDK deployment pattern with T006-specific substitutions. Before submission, persist subscription/group/location/service IDs, deployment names, owner ID, planned role targets, and per-service states in `demos/byom01-capability-testing/env/search-experiment.json`; refuse adoption of unrelated existing live/soft-deleted services. Tag/check ownership, save successful outputs and role IDs, preserve partial-failure targets, and run C03/C04 through T007 independently. Keep both services available until explicit final cleanup; do not create duplicate gateways on rerun (SC-003/004/008).

- [X] T011 [US1] Add independent **Delete Premium Gateways**, **Purge Deleted Premium Gateways**, and **Verify Premium Cleanup** cells at the end of `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb`. Reload saved targets/ownership/credentials without requiring prior experiment variables, show exact targets and require confirmation, then use the APIM SDK to delete/wait/purge/verify both experiment-created services. Remove only experiment-created backend role assignments by exact ID. Handle a recorded target's not-found state idempotently; surface other errors and retained chargeable targets independently. Preserve the existing Standard service, GPT-5.4, shared resources, and failed-cleanup manifest entries (SC-007/008).

- [X] T012 [US1] Add **Check Gateway Evidence**, **Compare Results**, and **Save Results** before cleanup in `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb`. Query resource-specific `ApiManagementGatewayLogs` by exact gateway/API/backend and saved serial stage windows, requiring successful backend evidence for indexing and querying; delayed logs stay pending and can be requeried without inference. Display C01-C04 indexing/query outcomes separately with retrieved titles/passages and errors/not-run stages. Save non-secret settings, timestamps, counters, query results, and routing state to `demos/byom01-capability-testing/outputs/search-experiment-results.json`. Add the exact ownership-manifest path to repository `.gitignore`; retain its existing outputs JSON rule (SC-004/005/006).

- [X] T013 Update `demos/byom01-capability-testing/README.md` and `demos/byom01-capability-testing/metadata.json` for the new notebook, corpus, prerequisite deployment/settings, scoped operator permissions, four route contracts/support boundaries, and measured-vs-unverified outcomes. Explain simultaneous Premium idle charges, in-notebook deployment and confirmed deletion/purge, independent recovery after failures/restarts, retained shared-resource costs, and full-demo cleanup. Preserve historical results, canonical setup/destroy, existing Standard/GPT-5.4 behavior, and the deferred notebook 09 MAF placeholder. Do not claim live acceptance before T015/T016.

## Validation

- [X] T014 Run offline validation for changed `demos/byom01-capability-testing/infra/*.bicep`, `infra/search-embedding-policy.xml`, `app/search_experiments.py`, `notebooks/01_deploy_infra.ipynb`, and `notebooks/12_search_integrated_vectorization.ipynb`: targeted Bicep compilation, XML/substitution checks, Python syntax/type checks, exactly ten corpus files and valid expected-source queries, and `pre-commit run --files demos/byom01-capability-testing/notebooks/01_deploy_infra.ipynb demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb --show-diff-on-failure`. Check generated ownership/results files are ignored and notebook outputs/kernel display names absent. Record actual checks/limitations in `specs/013-search-vectorization-experiments/tasks.md`; do not execute Azure calls as offline validation.

- [ ] T015 [US1] Only after explicit authorization for the subscription, existing-resource changes, both Premium SKUs, telemetry, and paid model/Search operations, run the shared foundation journey and the three `experiment_search_*.ipynb` notebooks through **Review Results**. Inventory pre-existing/new resources first. Attempt all-ten-source direct indexing/vectors and expected-source queries, and both Premium routes independently with the same corpus/model settings/queries; capture actual rejection stages or successful indexing/query/backend evidence. Verify original GPT-5.4 connected-model behavior remains intact using the existing `demos/byom01-capability-testing/notebooks/03_test.ipynb` invocation/cleanup journey. Record outcomes against SC-001 through SC-007 here without relabeling unsupported experiments as supported.

- [ ] T016 [US1] Under the authorized validation scope, execute final cleanup in each Premium experiment notebook even if T015 fails after creating resources. Reload settings in a fresh kernel to demonstrate independence, delete/purge the two owned Premium services and remove their new backend assignments, and verify exact live/deleted targets are absent. Repeat the check safely for already-removed targets. Remove any additional resources created solely for assistant validation using recorded exact ownership/IDs; never delete pre-existing consumer/backend groups or unrelated resources. Preserve saved comparison evidence and report all remaining resources/charges in `specs/013-search-vectorization-experiments/tasks.md` and directly related demo documentation (SC-007/008).

## Dependencies and execution boundary

| Task | Actual prerequisites |
|---|---|
| T001 | None; source/schema/package inspection only, no live discovery. |
| T002 | None; independent corpus authoring. |
| T003 | T001. |
| T004 | T003. |
| T005 | T001. |
| T006 | T005. |
| T007 | T001. |
| T008 | T002, T004, T007. |
| T009 | T006, T008. |
| T010 | T006, T008. |
| T011 | T010's persisted ownership/deployment contract. |
| T012 | T009, T010; coordinate notebook edits with T011. |
| T013 | T004 and T008-T012 finalized. |
| T014 | T001-T013. |
| T015 | T014 and explicit live authorization/prerequisites. |
| T016 | Live resources created under T015; cleanup must still run after a partial/failed validation. |

The three notebooks run independently after shared setup; Premium routes require
their own confirmed gateway deployment. Save evidence and complete confirmed cleanup.

## Implementation evidence (2026-11-25)

- The subsequent three-notebook split has matching 29-cell structures and
  shared upload, index, query and review code. JSON and Python syntax checks,
  the existing nbstripout hook, manifest/result ignore checks and
  `git diff --check` passed. No live Azure validation was performed for the split.
- T001-T013 are implemented, not live-accepted. Infrastructure behavior is
  defined in Bicep; notebooks consume its outputs. No platform-drift workaround
  or catch-and-explain-only fix was added. Narrow experiment/cleanup error
  capture is required by the approved comparison and independent teardown.
- Changed Bicep templates compiled to memory using the existing local Bicep
  executable; both embedding policy XML files parsed. The older compiler
  reported BCP081 schema-availability warnings for newer resource versions;
  compile success is not Azure deployment/schema acceptance.
- `python -m compileall -q` passed for `app/search_experiments.py`; editor
  diagnostics reported no errors in that module or the two touched notebooks.
  Existing `pre_commit`/nbstripout gate passed for both notebooks after
  normalization. `git diff --check` passed.
- Exactly ten corpus files are present; the three fixed expected filenames
  match them. Git ignore checks cover both the new ownership manifest and
  saved results.
- **User-reported test:** **Check Local Definitions** completed with “Local
  syntax, corpus and SDK serialization checks passed; no Azure calls made.”
  Combined with the recorded offline checks below, T014 is complete. No Azure
  cells were executed by the assistant.
- T015/T016 remain unrun. No live resources were created, changed, queried,
  deleted or purged for this implementation. Regional catalog/quota, C01
  ingestion/query relevance, C02-C04 compatibility, route logs, GPT-5.4 smoke
  check and Premium recovery/deletion/purge still require user-run validation.

## Approved backend-cleanup follow-up (2026-11-26)

- [X] T017 Add `demos/byom01-capability-testing/notebooks/X_destroy_backend.ipynb` with explicit subscription/group/location/account selection, resource review, separately confirmed group deletion and exact-account purge, and verification. Support partially generated settings and an already-deleted group; preserve the canonical destroy notebook and consumer group.
- [X] T018 Update `demos/byom01-capability-testing/README.md` and validate the new notebook's syntax, SDK contracts and existing notebook hygiene offline; leave user-run deletion and purge unverified.

The new notebook's JSON and Python syntax, installed SDK method signatures and
nbstripout gate passed offline. No notebook cells or Azure operations were run;
review, deletion, purge and verification remain for the user to test. No
catch-and-explain wrapper was added. The backend deployment conflict remains
unresolved; this cleanup notebook does not claim to fix it.
