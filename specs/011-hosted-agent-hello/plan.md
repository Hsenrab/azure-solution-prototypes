# Implementation Plan: Hosted agent hello world (notebook 08)

**Date**: 2026-11-25 | **Spec**: [spec.md](./spec.md)

## Summary

Prove a MAF agent with one custom tool (pirate tide times) can run as a Foundry hosted agent, deployed from a zip of source, using the connected model `byom01-gateway/gpt-5.4` via the project endpoint. One small agent source folder and one notebook; no Bicep.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` | Settings load from `env/.env`, `project_client`/`openai_client` setup, trace query, cleanup | Adapt | Copy the **load settings**, client setup and **trace** cells. Replace agent creation with hosted-agent steps. Invocation uses `get_openai_client(agent_name=...)` + `responses.create`, not `agent_reference`. |
| `demos/byom01-capability-testing/notebooks/X_destroy.ipynb`, `00_setup.ipynb` | Canonical setup/destroy | Reuse unchanged | Notebook 08 deletes its own agent in its final cell. |
| `demos/byom01-capability-testing/infra/gateway.bicep` | `byom01-gateway` connection, `byom01-tracing` connection; APIM logger removed | Reuse unchanged | Connection calls APIM as project identity, already accepted by gateway policy. |
| `specs/010-toolbox-agent/` | Layout reference | Reuse | Same artifact layout. |
| Microsoft Learn hosted agents docs | Zip deploy via `create_version_from_code`, `azure-ai-projects` >= 2.2.0 (venv has 2.11.0), flat zip | New | Researched in the spec; no further research needed. |

## Technical decisions and constraints

- **Demo location**: `demos/byom01-capability-testing/`; agent source in `hosted_agent_hello/` (`main.py`, `requirements.txt`: `agent-framework`, `agent-framework-foundry-hosting`, `azure-identity`, `python-dotenv`).
- **Agent**: `Agent(client=FoundryChatClient(project_endpoint, model, credential=DefaultAzureCredential()), instructions=..., tools=[tide_times], default_options={"store": False})` served by `ResponsesHostServer(agent).run()`. Model name comes from an environment variable set to `byom01-gateway/gpt-5.4`.
- **Infrastructure**: none; no Bicep or APIM change. If the connected model name is rejected, record in the spec and stop (no fallback).
- **Identity**: the hosted agent's own Entra identity calls the project endpoint. The deployer needs Foundry Project Manager (verify at run time).
- **Deployment and live resources**: `HostedAgentDefinition(cpu="1", memory="2Gi", code_configuration=CodeConfiguration(runtime="python_3_13", entry_point=["python","main.py"], dependency_resolution="remote_build"), protocol_versions=[responses 2.0.0], environment_variables={..., "PYTHONNOUSERSITE": "1"})`. Poll `get_version` until `active`; raise on `failed`. The user runs the notebook manually; the notebook deletes the agent afterwards.
- **Notebook journey** (small cells): intro; load settings; zip source (flat, with sha256); create version; wait for `active`; ask for tide times; check trace in Application Insights; delete agent.
- **Dependencies**: no new notebook dependency (venv already has `azure-ai-projects` 2.11.0); agent dependencies live only in the agent's `requirements.txt`.

## Changed files and validation

| Path | Necessary change | Observable hypothesis check / existing gate |
|---|---|---|
| `demos/byom01-capability-testing/hosted_agent_hello/main.py` | New MAF agent and tide tool | Response contains tool-returned tide times |
| `demos/byom01-capability-testing/hosted_agent_hello/requirements.txt` | New | Remote build succeeds, version reaches `active` |
| `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb` | New notebook | Run end to end manually by the user; trace appears in Application Insights |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Add notebook 08 row and `last_updated` | Metadata check workflow |
| `specs/011-hosted-agent-hello/spec.md` | Record pass/fail and connected-model finding | n/a |

Validation journey: run notebook 08 top to bottom. Pass = `active` status, tool output in the reply, trace visible, agent deleted. Offline checks: `nbstripout` and pre-commit (outputs stripped before commit). Nothing has been run yet.

## Deferred artifacts

None.
