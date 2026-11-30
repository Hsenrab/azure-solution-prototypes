---
description: "Minimal, dependency-ordered tasks for notebook 08 hosted agent hello world"
---

# Tasks: Hosted agent hello world (notebook 08)

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

- [X] T001 Create `demos/byom01-capability-testing/hosted_agent_hello/requirements.txt` with `agent-framework`, `agent-framework-foundry-hosting`, `azure-identity`, `python-dotenv`.
- [X] T002 Create `demos/byom01-capability-testing/hosted_agent_hello/main.py`: MAF `Agent` with `FoundryChatClient` (project endpoint and model from env vars, `DefaultAzureCredential`), one `tide_times` tool, `default_options={"store": False}`, served by `ResponsesHostServer(agent).run()`.
- [X] T003 Create `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb`, adapting the settings, client and trace cells from `07_toolbox_agent.ipynb`. Small cells: intro; load settings; zip `hosted_agent_hello/` flat with sha256; `create_version_from_code` (python_3_13, remote_build, `PYTHONNOUSERSITE=1`, model env var `byom01-gateway/gpt-5.4`); wait for `active` (raise on `failed`); ask for tide times with `get_openai_client(agent_name=...)` + `responses.create`; check trace in Application Insights; delete the agent. Depends on T001 and T002.
- [X] T004 [P] Add the notebook 08 row and a hosted-agent section to `demos/byom01-capability-testing/README.md`, and update `last_updated` in `demos/byom01-capability-testing/metadata.json`.

## Validation

- [X] T005 Manual check by the user: run `08_hosted_agent_hello.ipynb` top to bottom. Expected: version `active`, reply contains tool-returned tide times, trace visible in Application Insights, agent deleted. If the connected model name is rejected, record that in `specs/011-hosted-agent-hello/spec.md` and stop (no fallback). Depends on T003.
- [X] T006 Record the pass/fail result in `specs/011-hosted-agent-hello/spec.md`, strip notebook outputs (`nbstripout`), and run the existing pre-commit checks. Depends on T005.

## Entra telemetry correction

- [X] T007 Replace the API-key-only lookup in `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb` with tracing connection metadata and set `APPLICATIONINSIGHTS_AUTH_MODE=entra`.
- [X] T008 Add `demos/byom01-capability-testing/infra/hosted-agent-telemetry.bicep` and notebook deployment/cleanup for the agent's Monitoring Metrics Publisher role; preserve existing local-auth restrictions and project/APIM permissions. Depends on T007.
- [X] T009 Compile the telemetry Bicep and validate notebook syntax, SDK connection metadata access and output hygiene in `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb`. Depends on T008.
- [ ] T010 Verify cleanup removes the hosted-agent version and notebook-managed telemetry role assignment; record the result in `specs/011-hosted-agent-hello/spec.md`. The user has already confirmed `execute_tool tide_times` in Application Insights. Depends on T009.
- [X] T011 Add **Check Telemetry Access** to `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb`, polling for the current response's tool-call span with a five-minute timeout and explicit query failures; update related README/spec/plan. Depends on T008.
- [X] T012 Validate the new notebook cell's syntax and success/timeout/query-failure behavior offline and run notebook hygiene checks. The user-run **Check Telemetry Access** also confirmed the current response's tool span. Depends on T011.
- [X] T013 Correct the KQL in `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb` to the Application Insights `dependencies` schema after the live `SEM0100` failure; preserve exact tool-call matching and record observed tool spans in `specs/011-hosted-agent-hello/spec.md`. Depends on T011.
- [X] T014 Improve **Check Telemetry Access** output in `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb` with labelled success details and an updating elapsed-time line; preserve query/error behavior and validate formatted success, waiting and timeout offline. Depends on T013.
- [X] T015 Update `demos/byom01-capability-testing/README.md`, `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb`, and `specs/011-hosted-agent-hello/{spec,plan,tasks}.md` to record verified Entra telemetry/tracing, retain the initial missing-span result as history, and leave only version/role cleanup pending.

## Approved upstream selection extension

- [X] T016 Add **Select Upstream API** to `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb`, default False, print the selected reference/expected route, and pass the reference into `AZURE_AI_MODEL_DEPLOYMENT_NAME` for the new hosted version. Preserve agent source, protocols, authentication, telemetry, packaging, invocation and cleanup.
- [X] T017 After T016, update `demos/byom01-capability-testing/README.md`, `demos/byom01-capability-testing/metadata.json` and the existing feature spec/plan with flag values, new-version requirements and live-unverified status.
- [X] T018 After T016/T017, run built-in notebook/editor checks and inspect both mappings and the deployment environment consumer. No terminal commands, output stripping, deployment or live inference.

Extension validation: built-in notebook summary parsed the notebook with its new
selection section; editor diagnostics reported no errors in the notebook or
metadata JSON. Source inspection confirms False maps to `chatModelReference` and
`/chat/completions`, True maps to `modelReference` and `/responses`, and the hosted
deployment environment uses `model_reference`. Hosted code, Responses protocol,
packaging, authentication, telemetry, invocation, cleanup and historical results
were not changed. No Bicep changes, fallback or catch-and-explain wrapper.
No notebook execution, terminal validation, hygiene hook, deployment or live
inference was performed; Chat Completions hosted-agent routing remains
live-unverified. The existing T010 cleanup verification remains pending.
