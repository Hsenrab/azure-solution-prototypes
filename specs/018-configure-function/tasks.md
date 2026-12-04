# Tasks: Configure an independent MCP Function

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

- [X] T001 Add `demos/byom01-capability-testing/infra/function.bicep` and `infra/function-access.bicep` using the plan's Flex/identity decisions; leave main Bicep unchanged.
- [X] T002 [P] Add `demos/byom01-capability-testing/function_mcp/function_app.py`, `host.json`, `requirements.txt` and `contacts.json` for one read-only synthetic-directory tool.
- [X] T003 Adapt notebook 11's deployment/environment cells into `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb`; deploy only the new Bicep, publish only the MCP app, load credentials without printing them and verify tools/list and tools/call.
- [X] T004 Update `demos/byom01-capability-testing/requirements.txt`, `env/.env.example`, `README.md` and `metadata.json` for the new journey and existing-service skip guidance.

T001 and T002 are independent; T003 depends on both. T004 documents T003.

## Validation

- [X] T005 Compile `demos/byom01-capability-testing/infra/function.bicep` and check `function_mcp/` Python/JSON and notebook 14 code/structure offline; confirm original deployment artifacts stay unchanged.
- [ ] T006 With explicit live-Azure approval, run `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb` through **Verify MCP Tool** and confirm the synthetic transport contact/hours. Provisioning, remote build, storage and telemetry incur charges. Report live acceptance as unverified until run; clean up only demo-owned validation resources if any are created.

Offline evidence (2026-12-03): built-in Bicep build succeeded with empty
diagnostics; notebook code and Function Python compiled; all changed JSON parsed;
VS Code parsed the notebook and reported no Problems for it or the app. The actual
registered Python handler returned three synthetic contacts with the expected
transport email/hours. Declared SDK/client imports passed after installing the
new dependencies into the existing demo venv. `git diff --check` passed, and the
original deployment files are unchanged. Full `nbformat` schema validation was
not run because that optional package is not installed; no tooling was added for
it. No notebook cells or Azure operations were executed. T006 remains pending
explicit live approval; no Azure resources were created or require cleanup.

## Browser-login revision

- [X] T007 Adapt main `f386471` notebook 06's browser-default selector and explicit sign-in into `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb`, sharing the credential across deployment and key retrieval. Preserve outputs and CLI publishing; update `README.md` and `env/.env.example` to explain the separate publishing login.
- [X] T008 Validate both browser/CLI selections, changed notebook code and editor diagnostics for `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb` offline, without requesting tokens or running Azure operations.

T008 depends on T007. T006 remains independently gated on live approval.

Revision evidence: all notebook code compiled; the actual selector constructed
InteractiveBrowserCredential for True and AzureCliCredential for False without
requesting tokens. Whitespace checks passed. Editor diagnostics reported only
deprecation of the existing, unchanged MCP Streamable HTTP client alias; that
unrelated API migration is not part of this login change. Existing outputs were
preserved. Browser sign-in, CLI publishing and live deployment were not run.

## Unified publishing revision

- [X] T009 Replace CLI publishing in `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb` with selected-credential Flex HTTPS upload and matching-deployment completion polling; retain local Bicep compilation and existing outputs. Update its instructions and `demos/byom01-capability-testing/README.md`.
- [X] T010 Execute notebook 14's actual changed cells with simulated upload/status responses to verify credential scope/reuse, packaged files, correlated success, failed/partial status, rejected upload and timeout; compile notebook Python and check editor diagnostics offline.

T010 depends on T009. T006 is still pending separate live approval.

Unified-publishing evidence (2026-12-03): actual publish/wait cell sources passed
offline MockTransport checks for four-file ZIP contents, the same SDK credential,
App Service token scope, previous-success rejection followed by matching build/
success, states -1/3/5/6/99, HTTP 403/409, stale-ID and in-progress timeouts, and
unexpected HTTP 200 on upload. All notebook Python compiled and whitespace checks
passed. Editor reports only the earlier unchanged MCP client deprecation.
No token requests, network uploads, live Azure changes or temporary files were
made by these checks. Bicep, original deployment and existing outputs unchanged.

## Current MCP client revision

- [X] T011 Replace the deprecated import/context in `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb` with the current API and a scoped authenticated HTTP client; align `requirements.txt` and `README.md`. Preserve outputs.
- [X] T012 Validate the actual verification cell with the current MCP client and simulated HTTP responses, compile notebook code and check editor diagnostics without Azure calls.

Current-client evidence (2026-12-04): the actual notebook verification cell ran
with real MCP 1.30 transport/session against httpx.MockTransport. Initialization,
tool discovery, directory call and existing data assertions passed; the key
header was present and the async HTTP client closed. All notebook Python compiled,
editor Problems returned no errors (deprecation removed), and whitespace checks
passed. No live network calls; saved outputs were preserved.
