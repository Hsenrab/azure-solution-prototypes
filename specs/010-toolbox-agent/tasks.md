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

## Explicit question loops

- [X] T011 Replace selection/helper-based questions in `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` with one question list, separate conversations and explicit named-agent loops; adapt cleanup and the related README.
- [X] T012 After T011, compile notebook code and mock both loop orders, verifying all questions, explicit target output, conversation isolation, failure propagation and cleanup; preserve setup/comparison sources and check whitespace.

Validation: all 16 code cells compiled and all ten original questions were
preserved. Mocked runs covered both loop orders and either loop alone with stale
selector/conversation variables present; exact agent names, question order and
separate conversation IDs were correct. Cleanup removed both conversations and
the existing test resources. Errors propagated without fallback. Setup and
comparison sources matched the checkpoint; whitespace passed. Saved outputs
remain historical. No live Azure calls; the existing hygiene-hook blocker remains.

- [X] T013 Make the initial examples in `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` ask one question each; move the remaining nine into optional explicit loops and update the related README/spec/plan.
- [X] T014 After T013, verify exactly one request per initial example, nine per optional loop, unchanged first-question selection after optional runs, preserved questions/targets/conversations and notebook syntax/whitespace.

Single-question validation: 19 code cells compiled. Mocked runs in both initial
example orders made exactly one request per example and nine per optional loop,
with the expected targets/conversations and all ten original questions preserved.
Rerunning initial examples after optional loops still used the first question.
Whitespace passed; no live calls.
