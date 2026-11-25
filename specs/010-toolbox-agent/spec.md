# Feature Specification: Tool and Toolbox Agents

**Feature directory**: `specs/010-toolbox-agent`

**Created**: 2026-11-25

**Status**: Implemented; live-run results recorded below

**Input**: Give the pirate prompt agent file search and code interpreter over a set
of town documents, using a Foundry toolbox, and trace the runs in Application
Insights.

## Problem and hypothesis

**Hypothesis**: A Foundry agent on the connected model can answer questions over
uploaded documents using file search and code interpreter, both attached directly
(tool agent) and bundled in a toolbox (toolbox agent).

## Result

Live testing (20 file-search calls per agent, same question, model, vector store
and tools):

| Agent | Failures |
|---|---|
| No tools | 0 of 20 |
| Tool agent (tools attached directly) | 0 of 20 |
| Toolbox agent (toolbox MCP endpoint) | 7 of 20 (`InternalServerError`, 500) |

The toolbox MCP layer is the likely source of the intermittent 500s. The
connected model and gateway are healthy. Failed runs end `server_error` on the
`invoke_agent` span with no `chat` span and no error message. This is a preview
feature; a support request with the failing request IDs is the follow-up.

## Scope

### In scope

- `notebooks/07_toolbox_agent.ipynb`: upload ten documents in `data/brackenford/`
  to a vector store; create the tool agent, a toolbox, and the toolbox agent;
  ask questions through `active_agent` (default tool agent); compare failure rates;
  clean up both agent versions, the toolbox, the vector store and the conversation.
- `infra/gateway.bicep`: a Foundry `AppInsights` project connection
  (`ProjectManagedIdentity`) to the existing Application Insights, plus Monitoring
  Metrics Publisher for the project identity, so agent runs are traced.
- README and metadata updates.

### Out of scope

- Retry or fallback handling for toolbox errors.
- APIM request/response body logging (see Known issues).

## Constraints

- Application Insights keeps `DisableLocalAuth: true`; tracing uses managed
  identity.
- A toolbox allows one unnamed tool, so each tool is named. `create_version` does
  not set the default, so the notebook calls `toolboxes.update(default_version=...)`.
- Re-uploading files duplicates them, so the notebook deletes and recreates the
  vector store.

## Known issues

- **APIM logger blocked:** creating the APIM Application Insights logger with
  `identityClientId: 'SystemAssigned'` fails with "System-Assigned Managed Identity
  is required… not enabled" although the identity is enabled. A public Microsoft
  Q&A thread reports the same error from 2026-11-21, so it looks like a platform
  regression. The logger and diagnostics were removed from `gateway.bicep`, and
  the old logger and diagnostic were deleted from APIM by hand. Restore them once
  fixed.
- **Toolbox 500s:** see Result.
