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

## Approved extension: upstream selection (2026-11-30)

Reuse notebook 06's dedicated **Select Upstream API** pattern in notebook 07.
`USE_RESPONSES_UPSTREAM = False` selects the existing `chatModelReference`
connection; `True` selects the original `modelReference`. Display the selected
reference and expected `/chat/completions` or `/responses` upstream URL. Both
agent definitions must consume the selected reference.

Keep tools, documents, identity/authentication, outer Foundry Responses calls,
agent selection, cleanup and historical results unchanged. No new connections,
Bicep edits, retries or fallback paths. Changing mode requires recreating both
agent versions; clean up the previous test and rerun setup first. Missing
generated settings fail normally, without a wrapper.

Acceptance for this edit is built-in notebook/editor checks and source inspection
of both mappings and both agent consumers. No terminal validation or live calls
are authorized by this extension. Chat Completions tool/toolbox routing remains
live-unverified; the following historical results do not validate that mode.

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
  ask one initial question per agent, then optionally run the other nine
  questions through explicit tool-agent and toolbox-agent loops;
  compare failure rates; clean up both agent versions, the toolbox, the vector
  store and both conversations.
- `infra/gateway.bicep`: a Foundry `AppInsights` project connection
  (`ProjectManagedIdentity`) to the existing Application Insights, plus Monitoring
  Metrics Publisher for the project identity, so agent runs are traced.
- README and metadata updates.

### Out of scope

- Retry or fallback handling for toolbox errors.
- APIM request/response body logging (see Known issues).

### Approved explicit invocation cleanup (2026-12-03)

Follow-up: the initial examples each make exactly one request. Move the other
nine questions into a later optional list and separate explicit loops. Keep
the initial question independent of loop variables so rerunning an initial
example still asks the first question.

Remove the mutable `active_agent` selector and shared `ask` helper. Each labelled
loop explicitly targets its named agent, prints the target/question, and uses an
independent conversation. Define the existing ten questions once. Either loop may
run first after conversation setup; cleanup removes both conversations even when
only one loop ran. Preserve agent/tool setup, authentication and the 20-run
comparison. Earlier saved outputs remain historical, not validation of this edit.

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
