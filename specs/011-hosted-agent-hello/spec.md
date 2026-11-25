# Feature Specification: Hosted agent hello world (notebook 08)

**Feature directory**: `specs/011-hosted-agent-hello`

**Created**: 2026-11-25

**Status**: Spike passed (2026-11-25); trace follow-up open

**Result**: The version reached `active` and the agent answered with the `tide_times` values (`function_call` and `function_call_output` in the response). Application Insights shows `invoke_agent` and two `chat byom01-gateway/gpt-5.4` spans, so the connected model works from a hosted agent through the project endpoint. No `execute_tool tide_times` span is emitted (prompt agents do emit `execute_tool` spans); cause under investigation.

**Input**: "I want to create an interesting agent using MAF, then host it in Foundry using Foundry hosted agents. Lets make the hello world spike the first notebook."

## Problem and hypothesis

Prompt agents (notebooks 06 and 07) cannot run custom code. A Microsoft Agent Framework (MAF) agent with a custom Python tool needs a Foundry hosted agent.

**Hypothesis**: a MAF agent with one custom tool, deployed as a Foundry hosted agent from a zip of source code, can use the APIM connected model (`byom01-gateway/gpt-5.4`) through the Foundry project endpoint, with no Bicep changes.

## User journey

In notebook 08, the engineer zips the agent source, creates the hosted agent version, waits for it to become `active`, asks it for pirate tide times, checks the trace in Application Insights, then deletes the agent.

### Observable acceptance

- [ ] The version reaches `active` status (a `failed` status fails the notebook).
- [ ] The response contains tide times returned by the custom tool, so the tool ran in the container.
- [ ] The model call appears in the APIM gateway evidence or the Application Insights trace (the APIM logger is removed, so trace evidence is the Foundry trace).
- [ ] If the project endpoint rejects the connected model name, the spec records that and the work stops. There is no model fallback.

## Scope and constraints

### In scope

- `hosted_agent_hello/main.py` and `requirements.txt` (MAF `Agent` with `FoundryChatClient`, served by `ResponsesHostServer`).
- Notebook `08_hosted_agent_hello.ipynb`.
- Deploy from a zip with `create_version_from_code` (remote build, Python 3.13).
- README and `metadata.json` rows.

### Out of scope

- Container, ACR or Docker deployment path (not needed for source-code deploy).
- Multi-agent workflows (feature 012).
- Bicep or APIM changes, hardening, fallback models.

### Compatibility boundaries

- The model is only the connected model; no other deployment.
- The hosted agent's own Entra identity calls the project endpoint. The project's `byom01-gateway` connection calls APIM as the project identity, which the gateway policy already accepts, so APIM is unchanged.
- The deployer needs Foundry Project Manager on the project (to be confirmed at run time).
- The user runs the notebook manually as the live check. The notebook deletes the agent afterwards.

## Existing context

- `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` — settings loading, `project_client` setup, trace query and cleanup pattern to reuse.
- `demos/byom01-capability-testing/infra/gateway.bicep` — `byom01-tracing` connection; the APIM logger is removed.
- `specs/010-toolbox-agent/` — layout reference.
- Microsoft Learn: hosted agents are GA, deploy from source needs `azure-ai-projects` >= 2.2.0 (the venv has 2.11.0), and the zip must be flat with `main.py` and `requirements.txt` at the root.

## Assumptions

- UK South supports hosted agents (confirm at deploy time).
- `FoundryChatClient` accepts the connected model name; only the spike can confirm this.
