# Tasks: BYOM Direct Model API Examples

**Inputs**: [Specification](./spec.md), [plan](./plan.md).
The user authorized the APIM implementation and then runnable, explicitly
unverified Foundry Responses experiments using the supplied endpoint/model.
New assistant-run deployments, identity lookups, and paid requests are not authorized.
Saved user-run outputs now provide Entra Responses evidence for all five direct
examples, including the consuming-project Azure AI Projects SDK call. The user
accepted manual runs plus built-in checks and source inspection as sufficient
prototype verification, without new scripts or duplicate paid runs. Live key
mode and an additional post-policy agent replay were not performed; neither is
reported as passed. No agent/backend substitution is used for the direct examples.

## Tasks

### Remove redundant companion after user validation (2026-12-03)

- [x] T032 Delete `demos/byom01-capability-testing/notebooks/05c_direct_api.ipynb`, remove active comparison references in 05b/README/environment example/metadata, and record the supplied successful 05b API-key HTTPS run. Verify 05b runtime/output preservation by hash, deletion, reference cleanup, JSON and scoped whitespace without live calls. Historical retention decisions below are superseded.

T032 evidence: the file is absent and no active 05c references remain in 05b,
README, the environment example or metadata. JSON and scoped whitespace checks
passed. 05b's hash excluding only its introductory Markdown source is unchanged,
preserving all working code, saved results and other metadata. No live calls.

### Merge optional-version support into 05b (2026-12-03)

- [x] T029 In `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb`, merge 05c's optional-version settings, SDK query and HTTPS params; update route instructions, restore fail-fast URL validation, remove invalid SDK `response.text`, clear outputs/counts and kernel display-name metadata. Preserve 19-cell layout/auth/results/placeholders and leave 05c byte-for-byte unchanged.
- [x] T030 After T029, align `demos/byom01-capability-testing/README.md`, `env/.env.example` and `metadata.json` with the combined 05b and retained 05c comparison; do not edit the local `.env` or other runtime files.
- [x] T031 After T029/T030, validate versioned/unversioned SDK/HTTPS requests and auth parity offline, URL validation and 404 propagation, clean 05b state, unchanged 05c hash, metadata and whitespace. Record evidence and the existing Application Control blocker; do not run live requests or bypass policy.

Merge validation (2026-12-03): 05b retains all 19 IDs/cells, four compiled Python
cells and Markdown-only Foundry positions. Outputs/counts and kernel display-name
metadata are cleared. Eighteen actual-cell mocked successes verified exact
SDK/HTTPS v1 and prefixed deployment URLs, absent/blank/nonempty versions, key/
custom-header/Entra parity and result handling. Both original 404 exceptions
propagated after one request, with HTTPS URL/error-body diagnostics preserved.
Four invalid base URLs failed fast. Metadata JSON and scoped whitespace passed.
05c's SHA256 matched the captured pre-merge value; no edits/deletion occurred.
No live requests, token acquisition, local `.env` reads/edits, infrastructure or
dependency changes. The upstream client-contract fix is version query propagation
with a file-supplied route, not a catch wrapper or error-message-only change.
No fallback/local workaround remains. The pre-commit launcher remains blocked by
Application Control; JSON-level hygiene was checked, but the configured hook is
not claimed as passed and still needs a policy-approved environment before commit.

### 05c deployment-specific companion (2026-12-03)

- [x] T026 Add `demos/byom01-capability-testing/notebooks/05c_direct_api.ipynb`, reusing 05b's OpenAI client/authentication and result checks with a complete `APIM_BASE_URL` and optional `APIM_API_VERSION` passed through SDK `default_query` and HTTPS `params`. Preserve 05b and all local settings; start with no saved outputs.
- [x] T027 After T026, document the new environment settings and companion in `demos/byom01-capability-testing/env/.env.example`, `README.md` and `metadata.json`, retaining v1 instructions and historical evidence.
- [ ] T028 After T026/T027, validate 05c's exact request URL/query and auth parity with offline mocked SDK/HTTPS requests; check syntax, success/404 behavior, metadata, whitespace and the existing targeted notebook hygiene hook. Record results here. No live calls, credentials or permanent harness.

T028 evidence (2026-12-03): all four new Python cells compiled; demo metadata
parsed and the companion initially had no saved outputs/execution counts.
Eighteen mocked success cases exercised both actual request cells with v1 and
prefixed deployment base URLs, missing/blank/nonempty versions, trailing-slash
normalization, custom key headers, `api-key`, bearer keys and fake Entra tokens.
Exact URLs/query, JSON bodies, authentication parity and poem/completion-ID
handling passed. Both SDK and HTTPS propagated a mocked 404 after one request;
HTTPS printed the actual URL and error body first. No credential-file reads,
token acquisition, live requests or new persistent test harness.

The configured targeted nbstripout hook was attempted but blocked by Windows
Application Control (WinError 4551); it is not reported as passed and was not
bypassed. A subsequent metadata check found a kernel display name in the active
notebook, so notebook hygiene remains outstanding. Do not strip the user's
active notebook outputs as an incidental cleanup. Rerun the configured gate
in a policy-approved environment before committing. The scoped whitespace/status
check subsequently completed successfully. Live compatibility remains
unverified. T028 stays open for the outstanding notebook hygiene check.

### Earlier revisions

- [x] T023 In `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb`, replace Foundry setup/authentication and the three failed request cells with Markdown placeholders linking to APIM. Keep 19 cells, heading order, APIM code and saved successes; remove Foundry-only prerequisites and failed outputs.
- [x] T024 After T023, update `demos/byom01-capability-testing/README.md`, `metadata.json`, the obsolete 05b comment in `env/.env.example` and existing feature spec/plan with the runnable APIM scope and historical direct-project 404 result; preserve settings/producers, infrastructure and agent examples.
- [x] T025 After T023/T024, use built-in notebook/editor checks and source inspection to verify four Python cells, preserved layout/APIM behavior and no Foundry execution or failed outputs. No terminal scripts, live calls or incidental output stripping.

T025 evidence (2026-12-01): built-in notebook summary parsed all 19 cells,
with four Python cells and Markdown-only Foundry positions. Editor diagnostics
reported no errors in 05b or demo metadata. Source inspection confirms the same
11 second-level headings/order as notebook 05, one APIM SDK request and one APIM
HTTPS request, unchanged APIM authentication/result checks and preserved settings
output and both successful poem/completion-ID outputs. No Foundry executable
symbols, settings requirements or error outputs remain in 05b. Placeholder links
target the retained APIM headings. No edits to notebook 05, Configure, Bicep,
connections, agents or dependencies; no retry/fallback/catch wrapper was added.
The notebook editor tool failed before editing; the built-in file patch tool was
used instead. No terminal command, notebook execution, hygiene hook or Azure
operation was run. The direct-project failure is recorded in the spec rather
than presented as a universal platform limitation or a fixed service bug.

- [x] T017 Add `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb` with the same 19-cell structure, settings/authentication and five examples as `05_direct_api.ipynb`; change all requests and result parsing to Chat Completions, document routing prerequisites and preserve original outputs.
- [x] T018 After T017, update `demos/byom01-capability-testing/README.md` and `metadata.json`; run built-in notebook/editor checks, protocol/auth source searches and the targeted existing nbstripout hook. No Azure operations or Python validation scripts.
- [x] T019 Add `POST /chat/completions` in `demos/byom01-capability-testing/infra/gateway.bicep` and operation-specific backend URL trace metadata in `infra/gateway-policy.xml`, preserving auth, Responses, outputs and connected-model routing; update README/05b prerequisites.
- [x] T020 After T019, compile `demos/byom01-capability-testing/infra/gateway.bicep`, parse policy XML, check editor diagnostics and the targeted 05b hygiene hook; inspect the diff. No live deployment/inference.
- [x] T021 Add the separate Chat Completions connection/outputs in `demos/byom01-capability-testing/infra/gateway.bicep`; adapt `notebooks/02_configure.ipynb` readback/writer and `env/.env.example`, then make `notebooks/05b_direct_api.ipynb` require `FOUNDRY_CHAT_MODEL_NAME`. Preserve original connection/settings and user outputs.
- [x] T022 After T021, align `demos/byom01-capability-testing/README.md` and `metadata.json`; compile/inspect both connection contracts, check notebook/editor diagnostics and run targeted existing hygiene on temporary copies. No deployment, local `.env` writes or inference.

Separate-connection offline evidence: Bicep 0.49.2 compiled with no diagnostics.
Inspected the two compiled APIM connection contracts: original retains
`upstreamSurface: responses`, Chat omits it, and each has a distinct model output
with the same backend deployment. Notebook/editor checks reported no errors;
Configure retains 12 cells and 05b retains 19. The configured nbstripout hook
passed on disposable copies; verified unchanged notebook sources and stripped
copy metadata/outputs. Original user outputs remain in five Configure cells and
four 05b cells, including the previous failure. Demo metadata JSON and diff
whitespace checks passed. No live deployment or new project inference evidence.

- [x] T001 Adapt `demos/byom01-capability-testing/infra/gateway.bicep` and `infra/gateway-policy.xml` to permit an explicit Entra user alongside the project and trace the actual validated caller, retaining tenant/audience/backend identity behavior.
- [x] T002 Adapt **Load Deployment Settings**, **Deploy Gateway Configuration**, and **Write Gateway Settings** in `demos/byom01-capability-testing/notebooks/02_configure.ipynb` to consume the user object ID and preserve existing `.env` fields while generating APIM direct-call settings.
- [x] T003 Add `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` with independent APIM SDK/HTTPS poem requests, file-only settings, key-or-Entra authentication, and visible markdown-only consuming-project blockers. Reuse the existing dotenv and Responses output patterns.
- [x] T004 Update `demos/byom01-capability-testing/requirements.txt`, `env/.env.example`, `README.md`, and `metadata.json` for direct SDK/HTTP dependencies, explicit caller setup, externally supplied configuration, and partial implementation status.
- [x] T005 Validate changed Bicep and notebook syntax using built-in checks; inspect key/header/Entra branches, missing-setting guards, settings preservation, and request count/output handling in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` and `02_configure.ipynb`. Record source-level results here, not synthetic runtime passes. The user accepted this verification scope without a permanent harness; apply the configured notebook cleanup before commit.
- [x] T006 Record the user-run pure connected-model Responses proof for the consuming project OpenAI SDK/HTTPS examples in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb`. Record the exact endpoint/model tested without replaying inference; this does not verify other endpoints, key mode, or the new Azure AI Projects SDK example (SC-006).
- [x] T007 Resolve the project-path verification using recorded manual notebook runs, the earlier verified agent baseline for `demos/byom01-capability-testing/notebooks/03_test.ipynb`, and source inspection of retained project access in `infra/gateway.bicep` and `infra/gateway-policy.xml`. The user accepted inspection instead of another paid regression run for this prototype. No new post-policy agent replay is claimed; no redeployment or test resources are required.
- [x] T008 Apply the approved forward-looking authentication convention in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` and `README.md`: file key first, otherwise DefaultAzureCredential, with a non-secret method message before each SDK/HTTPS request. Align `specs/007-byom-direct-api/spec.md` and `plan.md`; validate with built-in notebook/editor tools without live calls.
- [x] T009 In `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb`, keep only credential selection shared; move SDK import/client creation into **APIM via SDK** and HTTP import/header construction into **APIM via HTTPS**. Preserve custom key headers, token-provider behavior, retries, and independent execution. Align `specs/007-byom-direct-api/spec.md` and `plan.md`; validate with built-in notebook/editor tools without inference.
- [x] T010 Replace the blocked Foundry sections in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` with unverified Responses SDK/HTTPS experiments using independent file-supplied endpoint/model/auth settings. Update `env/.env.example`, `README.md`, `metadata.json`, `specs/007-byom-direct-api/spec.md`, and `plan.md`; use built-in diagnostics without paid calls or APIM/infra changes.
- [x] T011 Complete the producer handoff in **Write Gateway Settings** in `demos/byom01-capability-testing/notebooks/02_configure.ipynb`: generate Foundry project OpenAI v1 URL, registered model reference, and Foundry scope alongside APIM settings, preserving keys/unrelated fields. Align `notebooks/04_direct_api.ipynb`, `env/.env.example`, `README.md`, `specs/007-byom-direct-api/spec.md`, and `plan.md`. Validate with built-in tools and, if its existing kernel state is available, run only the local writer and check the three non-secret fields. No Azure operations or inference.
- [x] T012 Add **Foundry via Azure AI Projects SDK** in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` using the existing project endpoint file setting, documented client factory/auth override, and one Responses request. Preserve selected authentication, retries, and user execution outputs; update `env/.env.example`, `README.md`, `metadata.json`, `specs/007-byom-direct-api/spec.md`, and `plan.md`. Validate with built-in tools; no new dependencies, direct `.env` edits, or live calls.
- [x] T013 Clean instructional prose in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb`: retain one opening deployment/configuration note, remove development-status commentary and other deployment instructions, and preserve code and saved outputs. Notebook diagnostics passed; a text scan found none of the removed status/deployment phrases. No execution or live calls.
- [x] T014 Fix custom-header API-key parity in all three SDK examples in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` by omitting the SDK's default Authorization header only in custom-header key mode. Remove the stale settings-output status without changing saved model responses. Use built-in notebook/editor checks and searches; no live calls.
- [x] T015 Correct T014's omission placement in all three SDK examples in `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` per SC-005: keep the key in client default headers and pass `extra_headers={"Authorization": omit}` on the request only in custom-header key mode. The installed SDK merges away default omissions before header validation; its validator requires the request-level omission. Verify with built-in diagnostics and installed-source inspection; no scripts or live calls.
- [x] T016 Reconcile saved user-run evidence in `specs/007-byom-direct-api/spec.md`, `plan.md`, `tasks.md`, `demos/byom01-capability-testing/README.md`, and `metadata.json`: record all five successful Entra direct calls and the successful Configure writer, distinguish the older agent baseline from the outstanding regression, and retain unexecuted local/live checks explicitly.

Dependencies: T002 depends on T001. T003 uses T002's settings contract, but accepts
externally supplied equivalents. T004 documents T001-T003. T005 covers T001-T004.
T006 uses saved user-run outputs rather than a new live call. T007 uses T005's
checks, existing evidence, and the user's accepted inspection-only scope.
T008 depends on T003 and T004, not the blocked live checks; it does not retrofit
earlier notebooks or change gateway authorization.
T009 depends on T008 and changes presentation only, not endpoint authorization.
T010 follows T009 and the approved Responses experiment revision. It adds the
request examples without claiming that T006 runtime verification has passed.
T011 depends on T002 and T010. It fixes the configuration producer, not inference
fallbacks or platform behavior.
T012 depends on T008, T010, and T011 and adds a fifth request example without
claiming its runtime verification passed.
T013 depends on T012 and changes only notebook prose.
T014 follows T013 and fixes request construction, not gateway authorization.
T015 follows T014 and completes the request-level omission needed by the SDK
validator. T016 uses saved outputs and does not authorize or perform live calls.

T014 validation: built-in notebook summary parsed all 19 cells and retained saved
request outputs; editor diagnostics reported no errors. Built-in searches found
exactly three custom-header Authorization omissions and no stale status phrases.
The attempted scripted check was interrupted and is not counted as passed.
Runtime key/Entra request parity was not re-executed; no live calls were made.

T011 initial assistant validation: built-in diagnostics reported no errors in Configure or the
direct API notebook. The built-in cell execution tool failed before Python
execution because its selected host model was unavailable, so the revised
writer's runtime execution is not claimed as passed. Direct local additions of
the three Foundry fields were subsequently removed at the user's request; only
Notebook 2 should generate this deployment's settings. Keys and unrelated local
fields were not changed. Subsequent saved user-run outputs now show a completed
writer after successful deployment/readback; see the current evidence below.
No assistant-run deployment, identity lookup, credential acquisition, or
inference was performed for this handoff correction.

T009 validation: built-in editor diagnostics reported no errors after the move,
and the built-in notebook summary confirmed the notebook remains unexecuted.
No live requests, credential acquisition, or terminal scripts were used.

## Validation

### Chat Completions companion (2026-11-30)

- Approved Bicep follow-up: Bicep MCP compilation succeeded; inspection of the
  compiled ARM template verified exactly two model POST operations
  (`/responses`, `/chat/completions`), the shared policy's new operation
  dependency, and unchanged connected-model `upstreamSurface: responses`.
  The policy XML parsed and its trace URL expression uses the backend base plus
  documented `context.Operation.UrlTemplate`. Editor diagnostics and targeted
  05b nbstripout passed. No live deployment or inference was performed.
  The missing APIM operation is fixed upstream in Bicep, not by a notebook
  workaround; deployment remains for the user through Configure.
- Built-in notebook summary parsed all 19 cells and reported no executions.
  Notebook and metadata editor diagnostics reported no errors. The targeted
  existing nbstripout hook passed without modifying the original notebook.
- Source review found three SDK Chat Completions calls and two HTTPS
  `chat/completions` requests, each with messages, stop-finish validation,
  nonempty text and completion-ID output. No Responses request/output parsing
  remains. Settings/authentication code, request-level custom-key header
  omissions and disabled retries follow the source notebook.
- Initial notebook-only addition: no live calls, credentials, gateway changes, backend/agent substitutions,
  additional dependencies or catch-and-explain wrappers. Runtime compatibility
  remains unverified for every example, particularly project/connected models.
- The initial local client-protocol variant did not remediate the
  Responses-only gateway. The approved Bicep follow-up above adds that operation;
  configuring the Foundry connection for Chat Completions remains out of scope.

Use the existing built-in Bicep and notebook diagnostics and the configured
nbstripout gate. Focused offline checks may use synthetic settings and mocked
transports; no new test framework or persistent test suite. Preserve canonical
setup/destroy and historical feature evidence. Never enable keys in this tenant
just to exercise a client branch.

### Results (2026-11-24)

- Built-in Bicep compilation succeeded. Built-in editor diagnostics reported no
  errors in the changed Bicep, policy XML, Configure notebook, direct API notebook,
  or metadata. These checks do not prove APIM service acceptance.
- The configured nbstripout hook passed at initial implementation. The user later
  executed the direct API notebook; those outputs are preserved during this change.
- The built-in package installer failed; a targeted pip installation of the
  missing HTTPX dependency subsequently succeeded. Installed OpenAI 3.56.0 supports
  the required callable-token constructor.
- Scripted runtime/authentication and XML checks were interrupted and are not
  counted as passed. Per user direction, subsequent checks used built-in tools.
  T005 was initially left open for synthetic execution checks. The user later
  accepted built-in checks and source inspection instead; no synthetic execution
  is reported as passed.
- An empty optional user object ID retains project-only access. Direct Entra calls
  require an explicit permitted user and reapplying Configure. The authorization
  change is defined in Bicep/policy, not patched by inference code; no local
  workaround or catch-and-explain wrapper was added.
- T006 was initially blocked before executable Foundry examples were approved.
  The later T010 revision and saved user runs now provide direct Responses
  evidence. T007's post-policy agent regression has not been run by the assistant;
  saved Configure/direct-call outputs are user-run evidence, not assistant runs.
- T008: SDK and HTTPS request cells now print the selected authentication method
  before attempting the request. Built-in editor diagnostics reported no errors;
  the built-in notebook summary confirmed the notebook remains unexecuted.
  Selection behavior is unchanged; runtime branch checks remain under T005.
  No terminal scripts, live calls, or gateway changes were used for this update.
- T010: Foundry settings/authentication are independent of APIM. SDK and HTTPS
  each pass the exact supplied model name to one Responses request, with no
  agent/client-management call or fallback. Built-in editor diagnostics reported
  no errors in the notebook or metadata, and the built-in notebook summary
  confirmed all request cells remain unexecuted. The new cells have empty outputs
  and null execution counts. No terminal scripts or live operations were used.
- T006 user-run evidence: the saved settings output targets
  `https://foundry-byom01-xs7nwcodnbnn4.services.ai.azure.com/api/projects/byom01-project/openai/v1/`
  with model `byom01-gateway/gpt-5.4`. Both OpenAI SDK and HTTPS outputs show
  DefaultAzureCredential/Entra authentication, nonempty poem text, and response IDs
  after their completed-status assertions. SDK response:
  `resp_05ce0cc14807d674006b0561d570f48197a389d5f4ccd71556`; HTTPS response:
  `resp_0262718a881778a7006b0561dc47908197952c0c613713cab5`.
  This is saved user-run evidence, not an assistant-run replay or a new correlated
  gateway telemetry check. It does not validate resource-endpoint or key mode.
- T012 introduction validation: official AIProjectClient documentation and the installed SDK
  source confirm the required TokenCredential, local OpenAI factory, and explicit
  `api_key` override. Built-in diagnostics reported no notebook or metadata errors.
  At introduction, the notebook summary showed no execution output for the new example, while
  previous user outputs remain present. No new dependency, terminal script,
  environment-file edit, credential acquisition, or paid call was performed.

### Accepted evidence and limitations (2026-11-24)

- Before commit cleanup, all five direct request examples had saved nonempty poems, Entra authentication
  messages, and response IDs after their completed-status assertions. The APIM
  SDK/HTTPS IDs are `resp_06fa9594cad1b7c3006b055f69b5d48195875cc5fd56517359`
  and `resp_0061d9f265b3e28a006b055f75a9188193b7465dd5f782e38d`.
  Foundry OpenAI SDK/HTTPS IDs are recorded above. The Projects SDK ID is
  `resp_09f9146b5b3fb4ad006b0564d374bc8193baecdebbf227397f`, using the same
  consuming project and `byom01-gateway/gpt-5.4` model reference.
  These saved runs precede the custom-key correction; the Entra path is unchanged.
- Configure's saved **Write Gateway Settings** output confirms the user ran the
  writer after successful deployment/readback. Source inspection confirms only
  six URL/model/scope fields are passed to `set_key`. The installed dotenv
  implementation copies other keys/comments unchanged. This is source-level
  preservation evidence, not a synthetic before/after execution test.
- Built-in gateway Bicep compilation succeeded again. Editor diagnostics reported
  no errors in gateway Bicep/policy, Configure, the direct notebook, or metadata.
  The notebook summary parses all 19 cells and retains all saved request outputs.
  A built-in search confirms exactly three request-level Authorization omissions.
- T015 source inspection follows OpenAI's header merge and validation: request
  omissions remove the generated bearer header while remaining visible to the
  validator. Custom keys remain in their configured header. Without a custom
  header, key mode retains bearer-key authentication; without a key, the existing
  callable Entra provider is unchanged. Missing endpoint/model or missing scope
  without a key still raises before inference. No fallback or error wrapper was added.
- T005 is closed using completed source inspection and built-in diagnostics,
  together with the recorded manual runs, as accepted by the user. No synthetic
  request or settings-preservation script was run; runtime checks are not reported
  as passed. The configured notebook cleanup removes outputs and kernel display
  names before commit; the observed request results remain recorded here.
- The ignored existing agent evidence is a verified baseline from
  `2026-11-23T23:26:15.565478+00:00`, with a successful gateway record and both
  test cleanup flags true. It predates the policy update and is not a new
  regression pass. T007 is closed by the user's accepted verification scope:
  the original project identity remains in the explicit allowlist, tenant/audience
  validation remains active, and backend authentication remains managed identity.
  No new live request, redeployment, environment-file edit, or resource deletion
  was performed during this implementation pass.
- Commit preparation: the existing demo environment's `pre_commit` module ran
  the configured nbstripout hook on Configure and the direct API notebook.
  The first pass removed outputs and kernel display-name metadata; the second
  pass passed. Observed user-run response IDs remain recorded above.
