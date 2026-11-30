# Tasks: Tool and Toolbox Agents

- [X] T001 Create ten Brackenford-on-Wye documents in `data/brackenford/`.
- [X] T002 Create `07_toolbox_agent.ipynb` with the tool agent, toolbox, toolbox
  agent, questions, and cleanup.
- [X] T003 Add the Application Insights tracing connection and role assignment to
  `gateway.bicep`; deploy through `02_configure.ipynb`.
- [X] T004 Compare failure rates for no tools, the tool agent and the toolbox
  agent (0, 0 and 7 of 20).
- [X] T005 Update README and metadata.
- [ ] T006 Restore the APIM logger and diagnostics once the platform identity
  error is fixed.
- [ ] T007 Open a support request for the toolbox 500s.

## Approved upstream selection extension

- [X] T008 Add **Select Upstream API** to `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb`, default False, display the selected reference/expected route, and use it in both agent definitions without changing tools, invocation, cleanup or historical results.
- [X] T009 After T008, update `demos/byom01-capability-testing/README.md`, `demos/byom01-capability-testing/metadata.json` and the existing feature spec/plan with the flag values, agent recreation and live-unverified status.
- [X] T010 After T008/T009, run built-in notebook/editor checks and inspect both mappings/agent consumers and preserved behavior. No terminal commands, output stripping or live calls.

Extension validation: the built-in notebook summary parsed all existing sections
plus the new selection section; editor diagnostics reported no errors in the
notebook or metadata JSON. Source inspection confirms False selects
`chatModelReference` and `/chat/completions`, True selects `modelReference` and
`/responses`, and both agent definitions use `model_reference`. Tools,
authentication, document upload, outer Responses calls, cleanup and historical
results are unchanged. No Bicep changes, fallback or catch-and-explain wrapper.
No notebook execution, terminal validation, hygiene hook or live Azure call was
performed; Chat Completions tool/toolbox routing remains live-unverified.
