# Implementation Plan: BYOM Direct Model API Examples

**Date**: 2026-11-24 | **Spec**: [Approved revised scope](./spec.md)

**Branch**: `005-byom-capability-testing`

## Approved companion removal (2026-12-03)

Delete `demos/byom01-capability-testing/notebooks/05c_direct_api.ipynb`.
Adapt only its active references and obsolete unverified/comparison notes in
05b's introductory Markdown, README, `env/.env.example` and metadata.
Record the supplied successful API-key HTTPS run without replaying it or
generalizing it to other combinations. Reuse 05b runtime code and saved results
unchanged; compare a hash excluding only its introductory Markdown source.
Check the deleted path, active references, JSON and scoped whitespace offline.
No infrastructure, auth, dependencies, local `.env` or other notebook changes.
The existing Application Control hook blocker remains; do not bypass it.
Earlier retention requirements below are historical and superseded.

## Approved merge into 05b (2026-12-03; historical retention decision)

| Source path | Decision | Necessary delta / constraint |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/05c_direct_api.ipynb` | Reuse unchanged | Copy only optional-version settings and query arguments into 05b. Preserve the entire comparison notebook byte-for-byte, including user outputs. |
| `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb` | Adapt | Keep 19 cells/headings/placeholders; broaden base-URL instructions and restore fail-fast validation, read optional API version, pass its query to SDK/HTTPS, remove invalid `response.text`, clear outputs/counts and kernel display-name metadata. Preserve all other source/metadata and auth/result behavior. |
| `demos/byom01-capability-testing/README.md`, `env/.env.example`, `metadata.json` | Adapt | Describe 05b's combined contract and 05c's retained comparison status. Preserve existing settings and historical evidence, distinguishing it from merged-revision live acceptance. |
| Existing infrastructure, original Responses notebook, setup/destroy, generated-settings writers, dependencies and local `.env` | Reuse unchanged | This is an external client-contract change, not platform drift; no Azure/subscription/identity operations. |

Constitution check: continue the existing feature and Azure Demo Authoring
workflow; no new scaffold, framework or permanent tests. Both requests consume
the same file-driven query mapping. No extra fallback or catch wrapper. Use
focused offline mocked SDK/HTTPS cases for absent/blank/nonempty versions and
key/custom-header/Entra modes, plus invalid base URLs and original 404 handling.
Compare 05c's captured hash before/after. Compile all four Python cells, parse
metadata, check whitespace and verify 05b's clean notebook state. The configured
pre-commit launcher was already blocked by Windows Application Control; do not
bypass that policy or claim the hook passed. Live validation is left to the
user's requested test.

## Approved 05c deployment-specific companion (2026-12-03; historical)

| Source path | Decision | Necessary delta / constraint |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb` | Reuse unchanged | Copy only settings/authentication and SDK/HTTPS poem-result patterns into the new companion. Do not copy saved outputs or the user-added SDK `response.text` access; ChatCompletion has no such field. |
| `demos/byom01-capability-testing/notebooks/05c_direct_api.ipynb` | New | Four small Python cells: settings, authentication, OpenAI request, HTTPS request. Use the complete `APIM_BASE_URL`, optional `APIM_API_VERSION` and existing deployment/auth settings. Preserve any configured gateway prefix. |
| `demos/byom01-capability-testing/env/.env.example`, `README.md`, `metadata.json` | Adapt | Document the full base URL contract and optional API-version setting without changing v1 consumers or adding customer values. |
| `specs/007-byom-direct-api/spec.md`, `plan.md`, `tasks.md` | Adapt | Append this approved companion and actual evidence; retain earlier experiments. |
| Existing Bicep/policy, Configure, environment producers, setup/destroy, requirements, original notebooks and local `.env` | Reuse unchanged | External routing mismatch is not demo infrastructure drift. No resource, network, identity, subscription or dependency change is required. |

Approved simplification: keep `OpenAI` and 05b's exact authentication pattern.
The supplied base URL already contains any deployment-specific path; do not
reconstruct it or introduce `APIM_AZURE_ENDPOINT`. Read optional
`APIM_API_VERSION` once, passing a nonempty value as `api-version` through SDK
`default_query` and HTTPS `params`. An empty version supplies no query.
Keep the existing request-level Authorization omission for custom key headers.
No automatic route/auth fallback or customer-specific routing logic.

Constitution check: follow Azure Demo Authoring and its workflow reference;
extend this existing feature instead of introducing a new scaffold. Keep all
runtime code demo-local, no Foundry/agent/platform changes, no live operations,
and no credential-file reads during validation. No catch-and-explain wrapper.
Offline mocked requests already confirmed that the installed `OpenAI` client
preserves both v1 and prefixed deployment base URLs and appends the version via
`default_query`. The final notebook cells still require their focused checks.

Validate all new Python cells locally and exercise both request cells with
synthetic environment values and intercepted transports. Check the exact
prefixed deployment URL/query, API-key headers, bearer key and fake Entra token,
one request per example, success result handling and original 404 propagation.
Run the existing targeted notebook hygiene hook and metadata JSON/whitespace
checks. No permanent test harness or paid replay. Live acceptance remains the
user-run settings/authentication plus one chosen request returning a poem and
completion ID; a successful Postman request is not a notebook validation result.

## Approved 05b APIM-only revision (2026-12-01)

| Source path | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb` | Adapt | Keep 19 cells/headings/order; convert five Foundry code positions to Markdown placeholders with APIM links. Remove their code/outputs and obsolete prerequisites. Preserve all APIM code, metadata and saved results. |
| `demos/byom01-capability-testing/notebooks/05_direct_api.ipynb` | Reuse unchanged | Heading/layout reference only; retain Responses examples and user evidence. |
| `demos/byom01-capability-testing/README.md`, `demos/byom01-capability-testing/metadata.json`, `demos/byom01-capability-testing/env/.env.example`, `specs/007-byom-direct-api/spec.md`, `specs/007-byom-direct-api/tasks.md` | Adapt | Describe two runnable APIM examples, Foundry placeholders and the observed direct-project 404 without a universal support claim. Correct the obsolete environment example comment without changing settings/producers. Retain the failed experiment as history. |
| Existing gateway Bicep/policy, Configure, environment producers, connections, agents and dependencies | Reuse unchanged | No platform remediation or runtime fallback is being introduced; direct APIM is the explicit user-selected path. |

Use built-in notebook summary, diagnostics and source inspection. Verify four
remaining Python cells, both request forms, unchanged APIM authentication/output
handling and matching heading order. Do not run notebook cells, acquire tokens,
deploy, strip preserved APIM outputs or run terminal/Python validation scripts.
The existing notebook hygiene gate remains required before committing, but is
not claimed as run for this built-in-only revision.

For a separately authorized live run, load APIM settings/authentication and run
one SDK or HTTPS request; expect a nonempty poem, normal stop finish reason and
completion ID. Foundry placeholders make no requests and need no credentials.
This revision supersedes the executable Foundry companion decisions below only.

## Initial Chat Completions companion delta (2026-11-30; historical)

| Source path | Decision | Delta / constraint |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/05_direct_api.ipynb` | Adapt into `05b_direct_api.ipynb` | Preserve 19-cell/heading order and settings/auth code. Use three `chat.completions.create` and two HTTPS `chat/completions` calls with messages; validate stop finish reason, text and completion ID. Do not edit the source or its outputs. |
| `demos/byom01-capability-testing/infra/gateway.bicep` | Reuse unchanged | Existing Responses operation is not Chat Completions; document prerequisite rather than silently changing infrastructure. |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Adapt | List the companion and separate unverified Chat Completions from historical Responses evidence. |
| Existing setup, destroy, requirements and environment handoff | Reuse unchanged | No new dependency, credentials, endpoint fallback or architecture. |

Use built-in notebook summary, diagnostics and source searches, plus the existing
targeted nbstripout hook. Do not execute requests, acquire credentials or change
live resources. Later authorized acceptance runs one selected example and checks
normal completion, nonempty poem text and its completion ID; an account endpoint
does not validate a project endpoint. No new test suite or validation scripts.

## Summary

**Approved separate connection follow-up (2026-11-30):**

| Source path | Decision | Delta / constraint |
|---|---|---|
| `demos/byom01-capability-testing/infra/gateway.bicep` | Adapt | Add `byom01-gateway-chat`, reuse the original target/static model registry, identity and audience. Omit Responses-only `upstreamSurface`; emit three separate chat connection/model outputs. Preserve every original output and the original connection. |
| `demos/byom01-capability-testing/notebooks/02_configure.ipynb` | Adapt | Verify both connection contracts in the existing readback section; generate `FOUNDRY_CHAT_MODEL_NAME` via the existing settings writer. Preserve keys, original names and unrelated settings. |
| `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb` | Adapt | Require the separate generated model reference; keep endpoint/auth selection and all request code. Preserve user-run successes and errors. |
| `demos/byom01-capability-testing/env/.env.example`, `README.md`, `metadata.json` | Adapt | Document the additional model setting, full Configure handoff and unverified project compatibility. |

The [published APIM connection schema](https://github.com/microsoft-foundry/foundry-samples/blob/main/infrastructure/infrastructure-setup-bicep/01-connections/apim/APIM-Connection-Objects.md)
documents `deploymentInPath: false` as `{target}/chat/completions`; the
[current gateway guide](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/ai-gateway#configure-the-base-url-correctly)
documents Chat Completions when Responses is not selected. Do not invent an
`upstreamSurface` value for Chat Completions. No new auth mode, key, API version,
model deployment, gateway service or framework. This Bicep-first change fixes
the missing connection/handoff, not a proven absence of project API support.

Offline checks: compile and inspect both connection contracts, built-in editor/
notebook checks and targeted hygiene on temporary copies so user outputs are
preserved. No local `.env` writes, credentials or Azure calls. Later user-run
acceptance: run Configure's settings, compile, deploy, readback and writer in
order; reload 05b Foundry settings and execute one chosen example. A remaining
deployment-not-found result remains a failed direct-project experiment, not
permission to substitute an agent or backend.

**Approved Bicep follow-up (2026-11-30):** adapt
`demos/byom01-capability-testing/infra/gateway.bicep` by adding the
`chat-completions` operation to the same API. Reuse the existing backend URL;
APIM forwards the matched `/chat/completions` suffix as it does `/responses`.
Adapt `infra/gateway-policy.xml` to compose trace backend URL from the configured
base plus documented `context.Operation.UrlTemplate`. Preserve all validation,
identities, outputs, the Responses operation and connection metadata.
Adapt README/05b prerequisite prose. No app workaround, additional resource,
new dependency or new connection. Compile with Bicep MCP, parse policy XML and
check editor diagnostics/hygiene offline; deploy only under separate live approval.

Add one notebook that reads supplied endpoint/model/authentication settings
from `env/.env` and offers five independently runnable Responses examples:
APIM/SDK, APIM/HTTPS, Foundry/OpenAI SDK, Foundry/HTTPS, and Foundry/Azure AI Projects SDK.
Each makes one pure model request for an original short poem, without agents.
An API key in the file selects key authentication; otherwise use
DefaultAzureCredential with the endpoint's configured token scope.

The prior notebooks' deployment must work after the scoped approved APIM user
allowlist update, but inference code must also accept externally supplied settings.
The user subsequently authorized implementing the feasible subset. Live changes
remain separately gated.

**Readiness:** saved user-run outputs for all five direct examples show completed
poems and response IDs with Entra, including the consuming-project Azure AI
Projects SDK call. These runs precede the custom-key header correction; the
Entra path is unchanged. Live key mode, other endpoint/model combinations, and
an additional post-policy agent replay are not established by these outputs.
The user accepted manual runs plus built-in checks and source inspection as
sufficient prototype verification; no duplicate paid run or test harness is required.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/02_configure.ipynb`, **Load Deployment Settings** | Uses `dotenv_values` to read a file | Adapt | Reuse file-reading and demo-root pattern; consume only standalone endpoint/model/auth fields, not resource IDs or `gateway.json`. |
| `demos/byom01-capability-testing/notebooks/03_test.ipynb`, **Load Gateway Settings** and **Invoke Connected Model** | AIProjectClient factory, Responses request, output text/status/ID, retries disabled | Adapt | Retain factory construction and response checks; use file settings/selected credentials and omit agent reference, conversation, gateway JSON, test markers, evidence files, and cleanup. |
| `demos/byom01-capability-testing/infra/gateway.bicep`, `infra/gateway-policy.xml` | Project-identity-only APIM connection | Adapt | Allow the explicit notebook user alongside the project; retain tenant/audience validation and backend managed identity. Trace the validated caller rather than a fixed project ID. |
| `demos/evalgw02-aoai-apim-eval/notebooks/03_test.ipynb` | APIM requests use `Ocp-Apim-Subscription-Key` | Adapt header convention only | Allow an existing key gateway's configured header; do not copy HTTP requests, resource assumptions, or evaluation flow. |
| `demos/byom01-capability-testing/requirements.txt` | AI Projects already brings the OpenAI client; dotenv and identity available | Adapt | Declare OpenAI as a direct dependency because this notebook imports it directly; retain existing SDKs and compatible version constraints. |
| `demos/byom01-capability-testing/env/.env.example` | Generated deployment settings contract | Adapt | Append optional standalone-client fields and clearly distinguish externally supplied configuration from deployment outputs. |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Existing gateway scenario and prerequisites | Adapt | Add independent poem example and caller/endpoint prerequisites without replacing the verified gateway journey. |
| `demos/byom01-capability-testing/notebooks/00_setup.ipynb`, `notebooks/X_destroy.ipynb` | Existing canonical flows | Reuse unchanged | No new setup order or cleanup flow. |
| `demos/byom01-capability-testing/notebooks/01_deploy_infra.ipynb`, `notebooks/02_configure.ipynb` | Generated settings and gateway deployment | Adapt | Carry an explicit allowed-user object ID into the gateway parameter and generate direct-call settings after successful configuration; preserve existing settings. |
| `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` | Direct OpenAI SDK/HTTPS examples | Adapt | Add one AI Projects SDK factory example alongside the four existing request examples, reusing Foundry settings/authentication. |

## Technical decisions and constraints

### Endpoint feasibility

- For direct OpenAI SDK examples use `openai.OpenAI` with file-supplied settings. Supply the complete
  Responses-compatible base URL ending in `/openai/v1/`; the SDK appends
  `responses`. Do not infer the route or model from repository resources.
- The Azure AI Projects SDK example uses `AIProjectClient` with the explicit
  `AZURE_AI_PROJECT_ENDPOINT` file setting, without `/openai/v1/`. Its
  `get_openai_client(api_key=foundry_auth, ...)` factory supplies the project
  OpenAI v1 base URL. Do not pass an agent name or call project-management APIs.
  The constructor requires DefaultAzureCredential as a TokenCredential, but the
  factory's documented API-key override selects the existing string key or
  token-provider callable for inference. No token is acquired by the factory.
- The model field is the supplied deployment name or gateway alias understood by
  that endpoint, not automatically `gpt-5.4` or `<connection>/<model>`.
- [Microsoft endpoint examples](https://learn.microsoft.com/en-us/azure/foundry-classic/openai/how-to/switching-endpoints)
  show explicit OpenAI `base_url`, API-key/Entra token-provider authentication,
  and the Responses `model`/`input` call.
- [Connected-model documentation](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/connected-models#use-a-connected-model-in-an-agent)
  documents the connection/model reference for agents and directs custom code to
  the gateway runtime endpoint. The originally proposed agentless connected-model
  project call is now required but not established by that documentation.
- Do not substitute the backend resource for the consuming Foundry endpoint.
  Pass the exact supplied model reference, including `<connection>/<model>`,
  unchanged to `responses.create` or the HTTPS JSON body. Test the service contract
  as a hypothesis without `agent_reference`; never claim support from SDK syntax.
  A successful resource request does not verify a project endpoint. No live call
  without explicit approval.
- SDK compatibility does not prove arbitrary endpoint support or authorization.
  The approved APIM caller-policy change below resolves direct-user authorization,
  but does not itself establish agentless project-connected-model inference.

### Approved APIM user authorization

- Add one explicit `allowedUserObjectId` parameter to gateway Bicep. The
  configuration journey reads the supplied user object ID from its file settings;
  do not guess it, grant tenant-wide access, or treat DefaultAzureCredential as the
  project identity. Confirm the correct object ID before live configuration.
  An empty optional value preserves the existing project-only flow.
- Keep the tenant and Cognitive Services audience validation. Set the required
  `oid` claim to `match="any"` with the existing project principal and supplied
  user object ID. This admits either specific caller, not every tenant user.
- Add `output-token-variable-name` and use the successfully validated token's
  `oid` for `callerPrincipalId` in the existing trace. Preserve the existing agent
  test's project-identity evidence and backend managed-identity hop.
- [APIM policy documentation](https://learn.microsoft.com/en-us/azure/api-management/validate-azure-ad-token-policy)
  documents multiple required-claim values with `match="any"` and the validated
  Jwt output variable. No key branch is added to this tenant's gateway policy.
- External key gateways retain their own existing policy. Client key support does
  not enable APIM/backend keys or bypass independent JWT validation.

### File settings and authentication

Read only `dotenv_values(demo_root / "env" / ".env")`; do not merge unrelated process
environment variables into the endpoint/model/key settings. DefaultAzureCredential
may still use its normal credential-chain environment or local sign-in sources.

| Setting | Requirement |
|---|---|
| `APIM_BASE_URL`, `FOUNDRY_BASE_URL` | Complete HTTPS OpenAI v1 base URLs. Foundry is the supplied consuming resource or project endpoint, not the backend resource. |
| `APIM_MODEL_NAME`, `FOUNDRY_MODEL_NAME` | Exact callable names accepted by each endpoint; recorded Entra project runs resolve the saved connected-model reference. |
| `APIM_API_KEY`, `FOUNDRY_API_KEY` | Optional endpoint-specific keys; never print. |
| `APIM_API_KEY_HEADER`, `FOUNDRY_API_KEY_HEADER` | Optional header required by the external endpoint; for example `Ocp-Apim-Subscription-Key` or `api-key`. |
| `APIM_TOKEN_SCOPE`, `FOUNDRY_TOKEN_SCOPE` | Required in Entra mode for that endpoint; no assumed shared audience. |
| `APIM_ALLOWED_USER_OBJECT_ID` | Infrastructure/configuration input for the explicitly authorized user; not a credential and not consumed by inference code. |
| `AZURE_AI_PROJECT_ENDPOINT` | Consuming project endpoint without `/openai/v1/` for the AI Projects SDK example. Already deployment-generated; external users may supply it directly. |

- Key mode: construct OpenAI with the key. When a key-header setting is supplied,
  add that header using `default_headers` and omit Authorization with request-level
  `extra_headers={"Authorization": omit}`. The installed SDK's validator recognizes
  an explicit request omission, not an omission lost while merging client defaults.
  The endpoint must already accept this contract. An APIM subscription key alone
  does not bypass an independent JWT policy.
- Entra mode: use `get_bearer_token_provider(DefaultAzureCredential(),
  configured_scope)` as the OpenAI `api_key` callable. No key lookup, key enabling,
  project-identity impersonation, or first-subscription selection.
- Set `max_retries=0`. Select one authentication method before the request; do not
  catch a 401/403 and attempt the other method.
- Record a non-secret authentication label when selecting the credential. Print
  `Using API key` or `Using Microsoft Entra ID (DefaultAzureCredential)` before
  each SDK/HTTPS request, including before HTTPS token acquisition. Use this
  convention for new BYOM notebooks; leave earlier notebooks unchanged. It does
  not add key support to Entra-only Azure management APIs or the deployed gateway.
- Require nonempty base URL/model and Entra scope when applicable. Missing settings
  fail clearly; no success-shaped defaults, auto-discovery, or alternate endpoint.
- Successful Configure generates APIM direct-call URL/model/scope from its deployed
  outputs. It also generates `FOUNDRY_BASE_URL` from the saved consuming
  `projectEndpoint` plus `/openai/v1/`, `FOUNDRY_MODEL_NAME` from `modelReference`,
  and `FOUNDRY_TOKEN_SCOPE=https://ai.azure.com/.default`. Update only these six
  fields, preserving keys and unrelated `.env` settings. A current successful
  readback permits rerunning only the local writer, not deployment.
  These generated inputs do not establish successful model resolution.
- External users may supply equivalent file settings without running our
  deployment. No discovery or repository-name assumptions in inference code.

### Notebook flow

- **Load Endpoint Settings**: read the file and show only endpoint/model.
- **Configure Authentication**: select the shared credential and authentication
  label only. Each request example prints the method, never the key or token.
- **APIM via SDK**: import OpenAI and create its client, including any SDK custom
  key headers, immediately before the model call.
- **APIM via HTTPS**: import the HTTP client and construct the HTTP headers inside
  this example. Do not depend on SDK-client creation or shared header variables.
- **Load Foundry Settings** and **Configure Foundry Authentication**:
  read Foundry-specific file values and select credentials independently of APIM.
  Do not require APIM settings, authentication, or request cells to run first.
- Five request steps: **APIM via SDK**, **APIM via HTTPS**, **Foundry via OpenAI SDK**,
  **Foundry via HTTPS**, and **Foundry via Azure AI Projects SDK**. Each shows one request, checks
  completed status/nonempty output, and prints poem/response ID. Foundry SDK client
  creation stays in its SDK cell and HTTP header construction in its HTTPS cell.
  The new Projects SDK cell reads its explicit project endpoint, constructs the
  project client and returned OpenAI client locally, and makes one model call.
  Record verification status in the feature records, not notebook instructional
  prose. Never replace a failed connected-model request with an agent or another endpoint.
- HTTPS uses an existing HTTP client such as `httpx`, with retries disabled,
  explicit URL, headers, and JSON `model`/`input`. Use `raise_for_status()` and parse
  Responses output text items. Send an Entra bearer token or configured key/header.
  Use the same scope, endpoint, model, and prompt as the corresponding SDK example.
- No tools, streaming, `agent_reference`, conversation creation, history, saved
  evidence, or additional HTTP calls for diagnostics. Re-execution intentionally
  makes another paid request.
- No response deletion is required by this scope; do not promise that the endpoint
  retains no responses. Respect its existing storage/retention behavior.

### Dependencies and governing constraints

- Keep runtime changes inside the BYOM demo. Add a direct `openai` requirement
  compatible with the existing AI Projects dependency and supporting Responses
  and callable-token authentication; verify the installed SDK contract at
  implementation rather than pinning a speculative version.
- Declare the HTTP client directly if imported; the installed OpenAI 3.56.0 uses
  `httpx2` internally, so the HTTPS example declares its own `httpx` dependency.
  No new HTTP framework or duplicated authentication helpers.
- Infrastructure-first: change the caller allowlist and telemetry source in Bicep/
  its policy XML, never patch policy in an inference cell. Preserve all other
  tenant restrictions, canonical setup/destroy, and the existing gateway scenario.
- Follow the [constitution](../../.specify/memory/constitution.md) and
  [authoring workflow](../../.github/skills/azure-demo-authoring/references/workflow.md).
  The approved external-file exception is limited to this standalone client; it
  does not replace the deployment notebook's generated-settings contract.
- Neither endpoint reuse nor planning approval authorizes live queries, inference,
  role assignment, policy changes, or resource deletion.

## Changed files and validation

| Path | Necessary change | Observable hypothesis check / existing gate |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/04_direct_api.ipynb` | File-based client setup and one poem request | SC-001 through SC-005; notebook/editor syntax diagnostics and configured nbstripout hook. |
| `demos/byom01-capability-testing/env/.env.example` | Standalone field descriptions/placeholders, no real keys | Settings contract matches code and clearly states external endpoint authorization prerequisites. |
| `demos/byom01-capability-testing/requirements.txt` | Direct OpenAI dependency if absent | Existing setup dependency installation and selected-kernel imports/signatures. |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Independent scenario, configuration/auth/cost guidance | No dependency on repo deployment or misleading claim that notebook users can call project-only APIM. |
| `demos/byom01-capability-testing/infra/gateway.bicep`, `infra/gateway-policy.xml` | Explicit user caller and actual validated-caller trace | Bicep compile/policy inspection; user requests succeed while the existing project path is retained. |
| `demos/byom01-capability-testing/notebooks/01_deploy_infra.ipynb`, `notebooks/02_configure.ipynb` | User-ID parameter and file handoff | Prior notebook deployment provides usable settings without assumptions in inference code. |

**Local checks:** inspect the SDK configuration paths and installed SDK behavior
with built-in tools, without acquiring credentials or sending requests. Check key-present,
key-absent with scope, and missing required settings. Confirm retries disabled and
only one inference call in the generation step. Use existing notebook/Pylance
tools and the configured pre-commit hook; no new test framework, scripts, or test files.

**Live, separately approved:** use an explicitly supplied Responses endpoint and
model that already authorize DefaultAzureCredential in the user's Entra-only
tenant. Apply the scoped user policy only with explicit live approval. Run each
approved SDK/HTTPS example once; require completed response, nonempty original
poem, and response ID. The recorded manual runs supply this evidence. Existing
project access is also retained by inspection of the caller allowlist and policy;
the user accepted that inspection with the earlier verified agent baseline rather
than requiring another paid agent replay. Any new paid call requires separate
approval. Record whether the supplied endpoint is resource- or
project-scoped; do not mark the whole feature passed based only on APIM examples.
Live key-mode proof remains unrun unless a key-capable endpoint and separate
approval are supplied; never enable backend keys just to exercise that branch.

**Evidence status:** the APIM notebook, scoped Bicep/policy authorization change,
Configure handoff, dependencies, and related documentation are implemented.
Built-in Bicep compilation and editor diagnostics passed, as did the configured
notebook hygiene hook. HTTPX installation succeeded after the built-in installer
failed. Scripted branch/settings checks were interrupted and are not counted as
passed; source-level branch and settings-preservation checks were subsequently
completed with built-in tools and accepted by the user.
No new assistant-run live operation was performed. Saved user-run notebook
outputs show successful Entra Responses calls for all five direct examples,
including the Projects SDK with the connected-model name. Configure also has
saved successful deployment, connection readback, and settings-writer outputs.
Source inspection confirms the writer updates only the six URL/model/scope
fields using `set_key`; a synthetic before/after preservation test was not run.
The existing agent evidence is a pre-change baseline, not a post-policy replay.
The retained project caller and unchanged managed-identity backend path were
checked by inspection; no new live regression is claimed.
No infrastructure, gateway policy, or direct local `.env` edit is required for
this addition. Execution evidence is recorded in the tasks; notebook outputs and
kernel display-name metadata are removed by the configured hook before commit.
See [task results](./tasks.md#results-2026-11-24) for checks and limitations.

## Deferred artifacts

None. No separate research, contract, data-model, or quickstart artifact is needed.
