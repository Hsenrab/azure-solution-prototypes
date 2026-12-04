# Implementation Plan: Tool and Toolbox Agents

**Date**: 2026-11-25 | **Spec**: [spec.md](./spec.md)

## Summary

Extend the BYOM demo with notebook 07, which compares a tool agent and a toolbox
agent over ten town documents, and add Foundry tracing to Application Insights in
`gateway.bicep`. Reuses the notebook 06 prompt-agent pattern and the existing
Application Insights, APIM gateway and connected model.

## Changed files

| Path | Change |
|---|---|
| `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` | New: vector store, tool agent, toolbox, toolbox agent, questions, failure-rate comparison, cleanup. |
| `demos/byom01-capability-testing/data/brackenford/` | Ten dummy planning documents (`.docx`). |
| `demos/byom01-capability-testing/infra/gateway.bicep` | Tracing connection and Monitoring Metrics Publisher role; APIM logger and diagnostics removed. Deployed from `02_configure.ipynb`. |
| `demos/byom01-capability-testing/notebooks/06_prompt_agent.ipynb` | Intro points to notebook 07. |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Describe notebook 07. |

## Decisions

- **Infra first:** tracing is defined in Bicep. The connection uses
  `authType: ProjectManagedIdentity` and needs the
  `ApplicationInsightsConnectionString` metadata property; `AAD` is rejected.
- **Happy path:** define the first question, create two conversations, then use
  separate explicit single-request tool-agent and toolbox-agent examples. Keep
  the other nine questions in a later optional list with explicit loops. No
  selection flag or retry wrappers.
- **Validation:** the notebook is run by the user. Failure rates and Application
  Insights spans (`AppDependencies`, `AppRoleName == 'responsesapi'`) were used to
  isolate the cause.

## Follow-ups

For the approved explicit-invocation cleanup, adapt only notebook 07's question
sections/cleanup and related README. Reuse agent/tool definitions, authentication,
existing SDK request shape, saved outputs and comparison cells unchanged.
Verify both loop orders with mocked clients, exact agent/conversation routing,
question preservation and cleanup; no new dependencies or live calls.

- Restore the APIM logger and diagnostics in `gateway.bicep` when the platform
  regression is fixed.
- Open a support request for the toolbox 500s.

## Approved extension: upstream selection (2026-11-30)

| Source path | Decision | Necessary delta |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/06_prompt_agent.ipynb` | Reuse unchanged | Copy its selector pattern, not its no-tools agent definition. |
| `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` | Adapt | Add the default-False selector after settings and pass `model_reference` into both agents. Preserve all tools, calls, cleanup and historical evidence. |
| `demos/byom01-capability-testing/infra/gateway.bicep`, `demos/byom01-capability-testing/notebooks/02_configure.ipynb` | Reuse unchanged | Both protocol connections and generated references already exist; consume them without redefining platform behavior. |
| `demos/byom01-capability-testing/README.md`, `demos/byom01-capability-testing/metadata.json` | Adapt | Describe flag values, both-agent scope, recreation and live-unverified status. |
| `specs/010-toolbox-agent/spec.md`, `specs/010-toolbox-agent/tasks.md` | Adapt | Record the approved delta and proportional validation without changing past results or unrelated follow-ups. |

Preserve subscription-targeted credentials, managed identities, network settings,
generated environment handoff, setup/destroy flows and tracing. No deployment,
resource changes, paid calls, new dependencies or helpers. Use built-in tools
only; check notebook parsing/editor diagnostics and inspect both mappings and
agent consumers. Preserve outputs; the existing notebook hygiene gate remains
required before committing and is not claimed as run here.

For a separately authorized live test: load settings, select upstream, upload
documents, create the tool agent, toolbox and toolbox agent, then ask a file-search
and calculation question through the chosen agent. Inspect its response/tool
calls, then clean up this run's resources. The expected upstream URL is
configuration, not observed gateway evidence. Switching mode requires cleanup
and setup with new versions of both agents.
