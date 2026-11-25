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
