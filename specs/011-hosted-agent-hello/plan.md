# Implementation Plan: Hosted agent hello world (notebook 08)

**Date**: 2026-11-25 | **Spec**: [spec.md](./spec.md)

## Summary

### Tracing-name handoff (2026-12-03)

Adapt `infra/gateway.bicep` to export the existing `tracingConnection.name`,
then `notebooks/02_configure.ipynb` to write it as
`FOUNDRY_TRACING_CONNECTION_NAME` through the existing `set_key` loop.
Adapt only notebook 08's settings load and tracing lookup, plus README and
`env/.env.example`. Reuse all resource properties, authentication, telemetry,
agent code, metadata and other notebooks unchanged. This follows the
constitution/Azure Demo Authoring infra-first handoff; no new resource,
framework, dependency, catch wrapper or alternate path.

Validate actual writer and consumer cells with synthetic values and mocks:
arbitrary names survive unchanged, missing names fail locally, unrelated
settings are preserved. Compile Python cells and Bicep if a compiler is
available; preserve notebook sources/outputs outside the agreed delta.
No live Azure calls or reads/writes of the user's `.env`. The existing
Application Control blocker on the hygiene hook must not be bypassed.

Prove a MAF agent with one custom tool (pirate tide times) can run as a Foundry hosted agent, deployed from a zip of source, using the connected model `byom01-gateway/gpt-5.4` via the project endpoint, with container-side tool telemetry sent to Application Insights using Entra. The agent remains a small source folder and notebook; one narrow Bicep role assignment grants its identity telemetry access.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` | Settings load from `env/.env`, `project_client`/`openai_client` setup, trace query, cleanup | Adapt | Copy the **load settings**, client setup and **trace** cells. Replace agent creation with hosted-agent steps. Invocation uses `get_openai_client(agent_name=...)` + `responses.create`, not `agent_reference`. |
| `demos/byom01-capability-testing/notebooks/X_destroy.ipynb`, `00_setup.ipynb` | Canonical setup/destroy | Reuse unchanged | Notebook 08 deletes its own agent in its final cell. |
| `demos/byom01-capability-testing/infra/gateway.bicep` | `byom01-gateway` connection, `byom01-tracing` connection; APIM logger removed | Reuse unchanged | Connection calls APIM as project identity, already accepted by gateway policy. |
| `demos/byom01-capability-testing/infra/hosted-agent-telemetry.bicep` | Assign Monitoring Metrics Publisher to the hosted agent identity on the connected Application Insights resource | New | Required for Entra-authenticated telemetry from code inside the hosted container; does not change gateway, project permissions, or local-auth settings. |
| `specs/010-toolbox-agent/` | Layout reference | Reuse | Same artifact layout. |
| Microsoft Learn hosted agents docs | Zip deploy via `create_version_from_code`, `azure-ai-projects` >= 2.2.0 (venv has 2.11.0), flat zip | New | Researched in the spec; no further research needed. |

## Technical decisions and constraints

- **Demo location**: `demos/byom01-capability-testing/`; agent source in `hosted_agent_hello/` (`main.py`, `requirements.txt`: `agent-framework`, `agent-framework-foundry-hosting`, `azure-identity`, `python-dotenv`).
- **Agent**: `Agent(client=FoundryChatClient(project_endpoint, model, credential=DefaultAzureCredential()), instructions=..., tools=[tide_times], default_options={"store": False})` served by `ResponsesHostServer(agent).run()`. Model name comes from an environment variable set to `byom01-gateway/gpt-5.4`.
- **Infrastructure**: the original spike required no infrastructure change. The telemetry follow-up adds one Bicep role assignment for the hosted agent's telemetry identity; no APIM or gateway behavior changes. If the connected model name is rejected, record in the spec and stop (no fallback).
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

Validation journey: run notebook 08 top to bottom. The user confirmed the version reached `active`, the reply contained tool output, and **Check Telemetry Access** matched the current response to an `execute_tool tide_times` span in Application Insights using Entra-authenticated ingestion. Offline Bicep, notebook syntax, mocked telemetry-check behavior, and notebook hygiene checks passed. Final agent-version and telemetry-role cleanup remain unverified.

## Deferred artifacts

None.

## Approved extension: upstream selection (2026-11-30)

| Source path | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/06_prompt_agent.ipynb`, `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` | Reuse unchanged | Copy the dedicated default-False selector pattern. |
| `demos/byom01-capability-testing/notebooks/08_hosted_agent_hello.ipynb` | Adapt | Add the selector after loading settings and pass `model_reference` into the hosted version's model environment variable. Preserve Responses protocol, packaging, telemetry, invocation, cleanup and evidence. |
| `demos/byom01-capability-testing/hosted_agent_hello/` | Reuse unchanged | Existing code already reads the model environment variable; keep `FoundryChatClient`, custom tool and `ResponsesHostServer`. |
| `demos/byom01-capability-testing/infra/gateway.bicep`, `demos/byom01-capability-testing/infra/hosted-agent-telemetry.bicep`, `demos/byom01-capability-testing/notebooks/02_configure.ipynb` | Reuse unchanged | Existing connections, generated references, identity/network constraints and telemetry lifecycle already satisfy the selector. |
| `demos/byom01-capability-testing/README.md`, `demos/byom01-capability-testing/metadata.json`, `specs/011-hosted-agent-hello/spec.md`, `specs/011-hosted-agent-hello/tasks.md` | Adapt | Document the bounded change, required new version/telemetry setup and separate offline evidence from historical live results. |

Use built-in tools only for notebook parsing, editor diagnostics and inspection
of both mappings/environment consumption. Preserve saved outputs and the
existing notebook hygiene gate; the hook is not claimed as run for this edit.
No new helper, dependency, infrastructure behavior, auth strategy, live resource
operation or paid inference. Subscription targeting, generated environment
handoff and canonical setup/destroy flows are unchanged.

For a separately authorized live run: select upstream, package source, create a
new hosted version, wait until active, complete telemetry access, ask for tide
times and check the matching tool span. Clean up the test version and its
notebook-managed telemetry role, respecting externally managed assignments.
The expected upstream URL alone does not verify runtime routing.

## Foundry-only settings cleanup

Adapt only the settings/model cells in notebooks 06-08, the toolbox URL in 07
and telemetry subscription references in 08. Reuse existing environment
producers and SDK flows; remove gateway loading and upstream selectors.
Update related README, environment comments and metadata. Compile notebook cells
and mock settings/client construction offline; no Azure calls or new tooling.

Adapt the same settings cells with a top-of-cell browser/CLI toggle, using the
existing `azure-identity` dependency. Preserve CLI subscription targeting and
downstream credential reuse; verify both constructors with mocked clients.
Add a separate token-acquisition cell after settings using the same credential
and Foundry scope; verify token suppression and unwrapped authentication failures.

## Entra telemetry correction

Adapt notebook 08's deployment environment: read the existing tracing connection metadata instead of the API-key-only SDK helper and explicitly select Entra export. Add `infra/hosted-agent-telemetry.bicep` using the role-assignment pattern from `infra/gateway.bicep`, scoped only to the connected Application Insights resource and the active hosted agent identity. Adapt the Bicep compilation and `ResourceManagementClient` deployment flow from `02_configure.ipynb`; run it after the agent becomes active, without redeploying the gateway. Delete the notebook-managed role assignment with the version during cleanup.

This supersedes the original no-Bicep decision only for agent telemetry permissions. Reuse all identity/local-auth settings and agent source unchanged. Bicep compilation, notebook syntax and output hygiene passed offline; the user's live run confirmed the tool span after RBAC propagation. Only final resource cleanup remains to be verified.

**Check Telemetry Access** follows invocation: it uses the existing `azure-monitor-query` SDK to query `dependencies` in the Application Insights resource context and matches `customDimensions["gen_ai.tool.call.id"]` against `function_call.call_id` values in the response. It projects `timestamp`, `name`, `operation_Id`, and `id`; workspace equivalents (`AppDependencies`, `Properties`, etc.) are not available in this query context. It polls empty successful results every 15 seconds for five minutes; query/partial-result errors fail immediately and timeout does not imply RBAC failure. Offline checks cover matching, unrelated IDs, timeout and query failure; live ingestion was confirmed by the user on 2026-11-25.
