# Implementation Plan: Prompt agent with MCP and OpenAPI

**Date**: 2026-12-10 | **Spec**: [spec.md](./spec.md)

## Summary

Use notebook 06's prompt-agent pattern with notebook 14's keyed MCP Function and
the public GOV.UK bank-holidays API, exposing the latter through a small inline
OpenAPI specification. Verify separate tool calls and clean up owned resources.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/06_prompt_agent.ipynb` | Existing project, model, invocation and cleanup | adapt | Keep the established prompt-agent flow |
| `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb` | Deployed keyed MCP Function and settings | reuse | Keep its endpoint and key authentication |
| `demos/byom01-capability-testing/infra/function.bicep` | Identity-backed storage and system-key MCP | reuse unchanged | No infrastructure or auth drift |
| `demos/byom01-capability-testing/infra/agent-tool-connections.bicep` | No current connection template | new | Define scoped project connections in Bicep |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Demo journey and evidence | adapt | Describe prerequisites, tools and validation |

## Technical decisions and constraints

- Keep files under `demos/byom01-capability-testing/`; preserve setup/destroy.
- Create a uniquely named MCP project connection with the system key in a
  secure Bicep parameter, and a uniquely named anonymous OpenAPI connection.
- Reuse generated environment values and the selected Entra credential. Do not
  modify the Function, network, project, model or other people's resources.
- Run paid live validation using the approved existing subscription and project.
  Remove and verify only resources created for validation.
- Use existing dependencies; no new framework or default fallbacks.

## Changed files and validation

Build the Bicep and validate notebook JSON and Python syntax offline. Run the
notebook's tool calls live when prerequisites permit, verify tool evidence and
clean up owned resources. Report any blocked checks or remaining resources.

## Deferred artifacts

None.
