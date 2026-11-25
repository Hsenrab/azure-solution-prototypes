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
- **Happy path:** questions go to the tool agent by default; the toolbox agent is
  selected by setting `active_agent`. No retry wrappers.
- **Validation:** the notebook is run by the user. Failure rates and Application
  Insights spans (`AppDependencies`, `AppRoleName == 'responsesapi'`) were used to
  isolate the cause.

## Follow-ups

- Restore the APIM logger and diagnostics in `gateway.bicep` when the platform
  regression is fixed.
- Open a support request for the toolbox 500s.
