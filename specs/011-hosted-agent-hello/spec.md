# Feature Specification: Hosted agent hello world (notebook 08)

**Feature directory**: `specs/011-hosted-agent-hello`

**Created**: 2026-11-25

**Status**: Spike passed; Entra telemetry/tracing verified (2026-11-25); cleanup verification pending

**Result**: The version reached `active` and the agent answered with the `tide_times` values (`function_call` and `function_call_output` in the response). The initial trace showed `invoke_agent` and two `chat byom01-gateway/gpt-5.4` spans but no container-side `execute_tool` span. After configuring Entra-authenticated telemetry and granting the hosted agent identity Monitoring Metrics Publisher, the user reran the notebook and confirmed the matching `execute_tool tide_times` span in Application Insights. The connected model and tool work from the hosted agent through the project endpoint. Final hosted-agent version and telemetry-role cleanup has not yet been confirmed.

**Input**: "I want to create an interesting agent using MAF, then host it in Foundry using Foundry hosted agents. Lets make the hello world spike the first notebook."

## Problem and hypothesis

### Approved tracing-name handoff (2026-12-03)

Make notebook 08's existing Foundry tracing connection reusable through
`FOUNDRY_TRACING_CONNECTION_NAME` in `env/.env`, rather than a hard-coded
connection name. Export `tracingConnection.name` from the existing Bicep
resource and write that output through Configure's existing settings writer.
08 must read the name and fail fast when it is missing. Acceptance: an arbitrary
synthetic deployed name reaches the environment writer and Foundry lookup
unchanged. Preserve connection properties, identities, telemetry metadata,
agent behavior and saved outputs. No live operations, local `.env` edits or
broader gateway-file refactor in 06-08.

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

## Approved extension: upstream selection (2026-11-30)

Reuse notebook 06/07's dedicated **Select Upstream API** pattern in notebook 08.
`USE_RESPONSES_UPSTREAM = False` selects the existing `chatModelReference`;
`True` selects the original `modelReference`. Display the selected reference and
expected `/chat/completions` or `/responses` upstream URL. Pass the selected
reference as `AZURE_AI_MODEL_DEPLOYMENT_NAME` when creating the hosted version.
This extends the original fixed-connection choice without changing the model
deployment behind the gateway.

Keep hosted Python code, custom tool, Responses serving/project protocols,
authentication, telemetry, packaging and cleanup unchanged. No infrastructure
or connection mutation, new dependencies, retries or fallback paths. Changing
the flag requires cleanup of the prior test and setup of a new hosted version,
including its telemetry access; existing versions are not updated by the flag.
Missing generated settings fail normally, without a wrapper.

Acceptance for this edit is built-in notebook/editor checks plus inspection of
both selector mappings and the deployment environment consumer. No terminal
validation, deployment or live inference is authorized by this extension.
Chat Completions hosted-agent routing remains live-unverified; the original
spike/telemetry results remain unchanged and do not validate the new mode.

## Approved Foundry-only settings cleanup

Supersede the upstream selectors in notebooks 06-08: read the project endpoint,
subscription and selected `FOUNDRY_MODEL_NAME` from `env/.env`, without
`gateway.json`. Preserve authentication, tools, hosted code, telemetry and cleanup;
08 also retains its configurable tracing connection name. Verify offline only.

Approved authentication toggle: notebooks 06-08 default `USE_BROWSER_AUTH` to
`True` for interactive browser Entra login without CLI; `False` retains CLI
authentication. No automatic fallback or other workflow changes.
The approved **Sign In to Foundry** cell explicitly acquires a token after
settings and before agent creation, without displaying it or changing credentials.

## Entra telemetry follow-up (2026-11-25)

The original spike result above is unchanged. The SDK telemetry helper rejects the existing `ProjectManagedIdentity` connection because it only reads API-key credentials. Notebook 08 now reads `ApplicationInsightsConnectionString` from `byom01-tracing` metadata and sets `APPLICATIONINSIGHTS_AUTH_MODE=entra`; no API-key authentication is enabled.

The approved correction adds one narrow exception to the original no-Bicep scope: `infra/hosted-agent-telemetry.bicep` grants the active agent's `instance_identity.principal_id` Monitoring Metrics Publisher on the connected Application Insights resource. Notebook 08 deploys that template after **Wait Until Active** and removes its role assignment during cleanup. Project/APIM access and disabled local authentication remain unchanged. The deployer also needs ARM deployment and role-assignment permissions.

Live verification passed: the user reran **Create the Hosted Agent Version**, **Wait Until Active**, **Grant Telemetry Access**, **Ask the Hosted Agent**, and **Check Telemetry Access**. The check matched the current response's tool-call ID to an `execute_tool tide_times` span after Entra-authenticated ingestion. No API key or local-auth enablement was used. Hosted-agent version and role-assignment cleanup remain to be verified.

Offline verification: the new Bicep compiles without diagnostics; the notebook parses as JSON, all seven Python code cells pass syntax parsing, and SDK model access to connection metadata was verified without a network call. Editor diagnostics report no errors. Notebook outputs are stripped with the existing pre-commit hook.

Reference: [Entra-authenticated hosted agent trace ingestion](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/trace-ingestion-entra-authentication).

### Telemetry propagation check

**Check Telemetry Access** runs after **Ask the Hosted Agent** and polls the connected Application Insights resource for `execute_tool tide_times` with `gen_ai.tool.call.id` matching a tool call in that exact response. It uses the existing Azure Monitor Query dependency and signed-in credential, requires log-query access, and makes no additional model call. Polling stops on a match or after five minutes without a match; query errors fail immediately. A match confirms ingestion for that invocation; a timeout leaves RBAC/export/ingestion unverified. If a span was discarded before RBAC propagated, rerun **Ask the Hosted Agent** before checking again. The user-run check succeeded on 2026-11-25; cleanup verification remains pending.

Offline checks passed: all eight code cells parse; executing the check with mocked query/time inputs covers immediate success, empty results followed by success, timeout, partial query errors, permission errors, and a response without a tool call. The generated query filters the exact response's tide tool-call IDs, excluding unrelated calls. No Azure or model calls were made during these checks.

### Application Insights query-schema correction

The user's live check failed with `SEM0100`: `AppDependencies` was not available in the Application Insights resource query context. The check now uses `dependencies`, `name`, `customDimensions`, `timestamp`, `operation_Id`, and `id`; no schema fallback or exception wrapper was added. The exact tool-call-ID filter and polling behavior are unchanged.

Azure MCP queried this Application Insights resource successfully on 2026-11-25 and found `execute_tool tide_times` at 12:59:40 and 13:12:37 UTC, with tool-call IDs populated. This verifies that container tool spans now reach Application Insights; the original observation of missing spans is retained above as historical evidence. The corrected notebook check subsequently passed; version/role cleanup remains unverified.

The user subsequently ran the corrected notebook check successfully: it matched the 13:12:37 UTC tool span (trace `038c191f95d2f41bcc8afbd1833339b2`). The output-only follow-up replaces the raw Python row representation with a labelled success summary (span, recorded time, trace ID and span ID) and one updating elapsed-time line while waiting. Query matching, authentication, timeout and query-error behavior remain unchanged. The only outstanding live verification is version/role cleanup.
