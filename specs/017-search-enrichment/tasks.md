# Tasks: Search indexing enrichment

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

- [x] T030 Update the summary definition in `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` to omit explicit legacy `max_tokens` and supply `extra_parameters={'max_completion_tokens': 1024}` with the existing SDK's PASS_THROUGH enum; preserve temperature 1.0 and all other pipeline settings.
- [x] T031 After T030, update `demos/byom01-capability-testing/README.md` and notebook guidance; verify actual SDK serialization and mocked configuration forwarding with synthetic key/identity cases, unchanged other definitions and secret-free output/results. Check JSON/Python and whitespace offline; preserve saved outputs and do not run Azure or write real results. Native Search acceptance remains T006.

Native token-parameter trial offline evidence (2026-12-10): actual notebook
configuration, results, skill construction and mocked **Configure Enriched
Search** passed with identity and synthetic-key settings. The serialized summary
omitted `commonModelParameters.maxTokens`, retained the model and temperature
1.0, and contained exactly `extraParameters.max_completion_tokens = 1024` with
`extraParametersBehavior = passThrough`. The shared configure helper received
that exact skillset object. Summary URI/auth/prompts/response shape and outputs,
base index fields/vector search, split/embedding definitions, NER settings and
projection mappings were preserved. Notebook JSON/Python and whitespace checks
passed; captured output/result JSON contained no synthetic keys. No real settings
reads, Azure calls, real result-file writes, new scripts, gateway changes,
fallbacks or added error wrappers. Saved outputs and local `.env` were untouched.
Native service forwarding/default behavior and indexing success remain unverified
under T006; this offline evidence does not establish that the 400 is resolved.

- [x] T028 Make gateway checks explicitly opt-in in `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` with default-off `RUN_GATEWAY_CHECKS`; disabled execution saves `not-run` without telemetry settings/access, while enabled checks retain strict verification. Replace the summary's backend deployment prerequisite with existing `APIM_MODEL_NAME`; preserve endpoints, auth and outputs.
- [x] T029 After T028, update `demos/byom01-capability-testing/README.md`, `env/.env.example` and notebook guidance; validate actual source offline for disabled/enabled checks, APIM summary alias, credentials, missing runtime/evidence inputs, strict filters and persisted verification states. Check JSON/Python and whitespace; no live calls, secret reads, actual result writes or new scripts. T006 remains pending.

Opt-in gateway/APIM model offline evidence (2026-12-09): actual configuration,
results and SDK skill construction passed without backend deployment or telemetry
settings using identity, synthetic keys and a process-overridden APIM model alias.
Summary requests retained their URI and supplied APIM alias; other credentials
were unchanged. Disabled evidence neither reloaded settings nor imported the log
client nor accessed logs, and replaced a previous verified status with saved
`not-run` plus an explicit unverified reason. Missing/empty APIM model and missing
summary URI still failed. Enabling checks required every one of the seven log
settings before client construction; three mocked queries preserved strict time,
resource, API, operation, backend and response filters, and saved verified only
with records (pending without). Process workspace precedence passed.
Notebook JSON/Python and targeted whitespace checks passed; synthetic keys were
absent from output/results and no token requests occurred. No live Azure calls,
real result-file writes, new scripts, infrastructure/auth changes or added error
wrappers. Local `.env`, saved outputs and other notebooks were untouched.
Full live acceptance, including explicitly enabled routing checks, remains T006.

- [x] T026 Remove notebook 13's metadata-only subscription/model-version prerequisites in `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`; omit subscription printing, retain supplied version metadata and record `not recorded` when absent/empty. Preserve runtime inputs, keys, shared contracts and gateway-evidence checks.
- [x] T027 After T026, update `demos/byom01-capability-testing/README.md` and notebook guidance; validate actual configuration/results and SDK definitions without subscription for absent/empty/present versions, environment precedence, unchanged authentication and retained runtime failures. Check JSON/Python and whitespace offline; do not edit `.env`, saved outputs or other notebooks. T006 remains pending.

Unused-environment cleanup offline evidence (2026-12-09): actual **Load
Configuration**, **Initialize Results** and **Define Enrichment Skills** passed
without a subscription for five model-version cases: absent, empty, supplied,
process override and empty process override. Results retained supplied metadata
or explicitly recorded `not recorded`; actual SDK index/skillset serialization
was identical in all five cases. Existing credential selections and pending
routing were preserved; a missing summary URI still failed explicitly.
Notebook JSON/Python and targeted whitespace checks passed. Synthetic keys were
absent from output/results. No actual environment reads, result-file writes,
Azure calls, new scripts, infrastructure changes or error wrappers. Local `.env`,
saved outputs and other notebooks were untouched. Live acceptance remains T006.

- [x] T024 Defer notebook 13's seven log-only prerequisites and evidence metadata to **Check Gateway Evidence** in `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`; reload dotenv/process settings there, fail explicitly on missing values and preserve runtime prerequisites, credentials and strict evidence filters.
- [x] T025 After T024, update `demos/byom01-capability-testing/README.md` and notebook guidance; validate actual load/results without telemetry, retained runtime validation, explicit missing-evidence failures and mocked log verification with environment precedence. Check notebook JSON/Python and whitespace; no live calls, new scripts or saved-output changes. T006 remains pending.

Gateway-evidence separation offline evidence (2026-12-09): actual **Load
Configuration** and **Initialize Results** executed with synthetic runtime/key
settings and none of the seven telemetry settings. Runtime summary prerequisites
still failed explicitly when missing, and credential selections were unchanged.
Each missing telemetry setting failed before constructing the mocked log client;
in-memory routing reset to pending rather than retaining a previous verified
status. Adding settings after configuration and applying process overrides worked
without reinitializing the pipeline. Three mocked queries retained time, service,
API, operation, backend and response-code filters, with verified results only
when matching records existed and pending otherwise. Notebook JSON/Python and
targeted whitespace checks passed; synthetic keys were absent from captured
output/results. No live calls, secret reads, real result-file writes, new scripts,
saved-output edits, fallback paths, error wrappers or infrastructure changes.
Live acceptance remains T006.

- [x] T022 Add optional `FOUNDRY_API_KEY` NER billing in `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` using AIServicesAccountKey with the existing billing subdomain; preserve empty-key identity flow, safe previews and other credentials.
- [x] T023 After T022, update `demos/byom01-capability-testing/env/.env.example` and `README.md`; verify notebook syntax, actual SDK billing serialization for absent/empty/key cases, unchanged NER/model configuration and secret-free output/results offline. No live operations.

NER billing-key offline evidence (2026-12-09): absent/empty/synthetic-key cases
passed actual notebook selection, skill construction and mocked configuration.
SDK serialization used AIServicesByKey with the billing subdomain and supplied
key, or AIServicesByIdentity without a key. Other skills/model definitions were
identical across cases; client credentials and log-reader Entra were unchanged.
Captured previews/output and result JSON contained no synthetic secrets.
Notebook JSON/Python syntax passed. No live Azure operations, output stripping,
new scripts, error wrappers or infrastructure changes. T006 remains pending.

- [x] T020 Align authentication in `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` with notebook 12; add optional APIM summary key, pass credentials to all consumers, replace full skillset display with non-secret metadata, and preserve NER/log identity requirements.
- [x] T021 After T020, update `demos/byom01-capability-testing/env/.env.example` and `README.md`; validate notebook Python/JSON, actual SDK key serialization, default identity paths, mocked upload/configure/inspection credentials and secret-free output/results. Keep live acceptance under T006.

Authentication alignment offline evidence (2026-12-09): six absent/empty/all-key
and mixed-key cases passed actual notebook selection, skill construction, ten
mocked uploads, supplied-definition configuration and Search inspection.
SDK serialization confirmed embedding keys on both skill/vectorizer and the
separate APIM key on summaries; NER retained AIServicesAccountIdentity.
Captured previews/output and result JSON contained no synthetic keys.
Notebook Python/JSON and six shared call signatures passed; all Search consumers
use the selected Search credential, while logs retain DefaultAzureCredential and
their required settings. No new scripts, real-key reads, Azure calls, output
stripping, error wrappers or infrastructure changes. T006 remains pending.

- [x] T001 Update `demos/byom01-capability-testing/infra/gateway.bicep`, `gateway-policy.xml`, `notebooks/02_configure.ipynb` and `env/.env.example` to add Search to the existing API-wide allowlist, using Chat Completions only from the new flow. Add `infra/search-enrichment.bicep` for existing-route diagnostics and keyless NER billing; reuse the embedding gateway module. No new chat route.
- [x] T002 Adapt `demos/byom01-capability-testing/app/search_experiments.py` configuration to accept supplied index/skillset definitions and API version, retaining current defaults for all existing notebooks.
- [x] T003 Copy the baseline journey to `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`; add NER, summary skill/projections, isolated names/results, enrichment inspection and separate summary routing evidence. Keep original-text embeddings and existing queries. Configuration is subsequently extracted to notebook 11 by T007.
- [x] T004 Update `demos/byom01-capability-testing/README.md` and `metadata.json` for the enriched pipeline, costs, identity flow and unverified live status.

## Validation

- [x] T005 Use built-in Bicep/Pylance/editor tools for initial offline validation of `infra/gateway.bicep`, `infra/search-enrichment.bicep`, `app/search_experiments.py`, `notebooks/02_configure.ipynb` and `notebooks/13_search_enrichment.ipynb` (then numbered 12). No new validation scripts, Azure operations or output stripping.
- [ ] T006 With separate live-Azure approval, run `demos/byom01-capability-testing/notebooks/11_configure_search.ipynb`, then runtime notebooks 12 and 13: ten sources, vectors, summaries, inspectable entities, three expected top-three sources and separate embedding/summary gateway evidence. Explicitly enable `RUN_GATEWAY_CHECKS` in notebook 13 to collect that evidence; disabled checks are not a pass. Do not delete shared resources.

T001 and T002 are independent prerequisites for T003; T004 follows T003.
T005 follows T001-T004. T006 follows T005 and explicit live approval.

## Evidence and limitations

- Built-in Bicep compiler succeeded for both templates.
- Pylance reported no helper syntax errors or diagnostics; editor Problems reported
  no errors across the five changed Bicep/Python/notebook files.
- Dedicated Pylance notebook syntax/diagnostic requests are unsupported in this
  tool environment. The user has run some original enrichment setup cells;
  end-to-end notebook runtime, full SDK definition serialization and live
  acceptance remain unverified. The assistant has not executed Azure operations.
- Installed Search SDK 12.1.0 exposes the required NER, GenAI Prompt and keyless
  billing classes; constructor and individual billing/model-parameter serialization
  were inspected before the user requested built-in-only validation.
- Initial enrichment authoring left the baseline unchanged; generated enrichment evidence matches the
  existing ignore rules. No output cleanup, commits, deployments or paid calls occurred.

## Approved configuration extraction

T007-T010 record the initial split. The user's subsequent clarification supersedes
its Search-object placement: notebook 11 is gateway-access-only.

- [x] T007 Extract Search gateway/billing deployment and both index/skillset/indexer definitions into `demos/byom01-capability-testing/notebooks/11_configure_search.ipynb`; save the non-secret handoff to `outputs/search-configuration.json`. Keep provisioning in 01 and shared gateway policy in 02.
- [x] T008 Rename baseline runtime to `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` and enriched runtime to `notebooks/13_search_enrichment.ipynb`; load the handoff without redeploying/configuring, preserve existing outputs and leave evaluation 10 unchanged.
- [x] T009 Update `demos/byom01-capability-testing/README.md`, `metadata.json` and affected notebook/spec references for numbering and prerequisites.
- [x] T010 Use built-in notebook/editor diagnostics and structural checks to verify the split, isolated results and preserved runtime flow. No validation scripts or live Azure operations.

T008 depends on T007. T009 and T010 depend on T007/T008. T006's eventual live
validation now runs 11, then 12 and 13 with fresh kernels.

Extraction checks: built-in notebook summaries parsed all three notebooks and
editor diagnostics reported no errors. Structural checks found no upload, indexer
run or inference in 11, and no deployment, Search configuration or skill
construction in 12/13. Runtime configuration reconstructs the saved pipeline and
restores gateway/workspace inputs; enrichment inspection retains `entity_fields`.
Existing queries, results filenames, execution outputs and counts were preserved.
Parent-owned notebook references and metadata have no editor errors; stale
filenames were not found and `git diff --check` passed. No scripts, output
stripping or live Azure operations were used for this extraction. Live
end-to-end behavior remains pending T006.

## Approved gateway-only correction

- [x] T011 Limit `demos/byom01-capability-testing/notebooks/11_configure_search.ipynb` to existing gateway deployment, diagnostics and billing permissions; save only gateway outputs and target/workspace settings. Move baseline Search configuration into `notebooks/12_search_integrated_vectorization.ipynb` and enrichment definitions/configuration into `notebooks/13_search_enrichment.ipynb`. Reuse existing definitions, queries and results paths; retain outputs.
- [x] T012 Update `demos/byom01-capability-testing/README.md`, `metadata.json`, related notebook references and `specs/013-search-vectorization-experiments/` for gateway-only notebook 11. Explain reuse of existing resources and when matching gateway access/handoff allows skipping setup.
- [x] T013 Validate all three notebooks with built-in tools, check gateway-only/pipeline ownership and actual configure outcomes, and run `git diff --check`. No scripts, output stripping or live operations.

T012 and T013 follow T011. T006 remains the live acceptance task.

Gateway-only correction evidence: built-in notebook summaries parsed all three
notebooks, and editor diagnostics reported no errors in them, the two related
notebooks or metadata. Structural checks place the gateway deployment only in 11,
one `search.configure` call in each of 12/13, and enrichment definitions in 13.
Both configure calls save and assert their actual outcome; neither restores a
saved configure-success. Gateway output keys and target/workspace handoff remain
unchanged; no pipeline entries are required. `git diff --check` passed. No live
execution, new scripts, output stripping or catch-and-explain wrappers were added.

## Approved environment-only Search settings

- [x] T014 Replace JSON configuration reads/writes in `demos/byom01-capability-testing/notebooks/11_configure_search.ipynb`, `12_search_integrated_vectorization.ipynb` and `13_search_enrichment.ipynb` with environment settings (`.env` plus process overrides). Reuse existing APIM/model values; have `notebooks/02_configure.ipynb` publish workspace values and 11 publish Search gateway values via `set_key` only after successful configuration. Preserve pipeline behavior, outputs and result JSON.
- [x] T015 Update `demos/byom01-capability-testing/env/.env.example`, `README.md`, `metadata.json` and notebook caveats for existing-resource/environment-only use. Leave unrelated notebooks' gateway file use unchanged.
- [x] T016 Use built-in notebook/editor checks and targeted searches to verify no gateway JSON dependency in 11-13, all required variables have matching producers/contracts, and original result files/queries remain. Run `git diff --check`; no validation scripts, output stripping or live operations.

T015 and T016 follow T014. This revision supersedes the earlier JSON handoff design.

Environment revision evidence: built-in summaries parsed 11-13; editor Problems
reported no errors in 02/11/12/13 or metadata. Targeted searches found no JSON
configuration reads, manifest use or gateway-file paths in 11-13. All eight new
environment keys match the 02/11 writers and `.env.example`; process overrides,
both original result filenames and the three expected-source queries are present.
`git diff --check` passed. Actual `env/.env`, existing result files and saved
outputs were not edited; no Azure operations or validation scripts ran. Live
fresh-kernel acceptance remains pending T006.

## Approved portability cleanup

- [x] T017 Fix NER assignment naming and billing subdomain in `demos/byom01-capability-testing/infra/search-enrichment.bicep`, reusing the principal-based GUID/module pattern from `infra/backend-access.bicep` in `infra/search-ner-billing-access.bicep`; preserve role and scope.
- [x] T018 Rename the load heading to **Load Configuration** and make APIM labels tier-neutral in `demos/byom01-capability-testing/notebooks/12_search_integrated_vectorization.ipynb` and `notebooks/13_search_enrichment.ipynb`. Update `README.md` and the gateway notebook's deployment guidance for the one-time prior-assignment migration. Preserve saved outputs, experiment identifiers and result paths.
- [x] T019 Compile `demos/byom01-capability-testing/infra/search-enrichment.bicep` with the built-in tool, check notebook/editor diagnostics and targeted source changes, and run `git diff --check`. No live Azure operations or validation scripts.

T017 and T018 are independent; T019 follows both. Live acceptance remains T006.

## Approved semantic configuration addition

- [x] T020 Add the default title/chunk semantic configuration in `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`; preserve baseline, fields, vectors and queries.
- [x] T021 Update `demos/byom01-capability-testing/README.md` and `metadata.json` with index-only scope, existing-index update steps and separate service-ranker prerequisite/cost.
- [x] T022 Verify the actual definition's SDK serialization, unchanged base fields/vectors and notebook syntax offline, then run `git diff --check`; no live operations or output stripping.

T021 and T022 follow T020. Live acceptance remains separate under T006.

Semantic configuration evidence: actual notebook index assignments executed
offline against the installed SDK serialized the exact default/title/content
mapping. Removing the new semantic property yielded the unchanged base index
definition, including all fields and vector settings. All notebook code compiled,
metadata parsed, the built-in notebook summary parsed the structure, and
`git diff --check` passed. No Azure operations or output stripping occurred;
service-level semantic ranking and knowledge-base retrieval remain unverified.

Portability evidence: the initial direct principal-based assignment name failed
BCP120. Moving the grant to the same module-parameter pattern as backend access
resolved it; the built-in parent-template compilation succeeded with empty
diagnostics. Built-in summaries parsed notebooks 11-13. Editor checks found no
issues in 11/13 and reported two existing unused imports (`datetime` and
`HttpResponseError`) in 12, left unchanged. Source checks confirm both new load
headings and tier-neutral route labels; the old Standard label remains only in
historical saved output. `git diff --check` passed. No live changes, output
stripping, notebook fallback logic or catch-and-explain wrappers were added.
