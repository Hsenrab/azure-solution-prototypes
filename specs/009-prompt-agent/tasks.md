# Tasks: Connected Model Prompt Agent

## Implementation

- [X] T006 Add the dedicated upstream selection section to `demos/byom01-capability-testing/notebooks/06_prompt_agent.ipynb`: False selects `chatModelReference`, True selects `modelReference`; display the selected reference/expected route and use it in agent creation. Preserve invocation, authentication, cleanup and saved outputs.
- [X] T007 After T006, align `demos/byom01-capability-testing/README.md`, `metadata.json` and the existing feature artifacts with the approved flag-only scope.
- [X] T008 After T006/T007, run built-in notebook/editor checks and inspect branch mappings, unchanged invocation/cleanup and preserved user evidence. No terminal validation scripts, live calls or output stripping.

Extension validation: built-in notebook summary parsed the notebook with the
added selection section; editor diagnostics reported no errors in the notebook
or demo metadata JSON. Source inspection confirms False maps to
`chatModelReference` and `/chat/completions`, True maps to `modelReference` and
`/responses`, and agent creation uses the selected reference. The invocation,
instructions, authentication, cleanup, existing execution counts and saved
outputs were not changed. No Bicep/Configure/05b changes, fallback or
catch-and-explain wrapper were added for this extension. No terminal validation,
notebook execution, hygiene hook or Azure operation was run; live Chat
Completions agent routing is unverified.

- [X] T001 Create `06_prompt_agent.ipynb` by adapting the existing connected-model
  agent flow with generated settings, no tools, pirate system instructions, and
  the Azure AI Foundry user query.
- [X] T002 Add targeted cleanup for only the new notebook's test conversation and
  agent version; retain the connected model and gateway.
- [X] T003 Update the BYOM README and metadata with the new notebook journey.

## Validation

- [X] T004 Run notebook parsing/source checks and the existing notebook hygiene
  check on the new notebook.
- [X] T005 Report live inference as unrun unless explicitly authorized; do not
  claim pirate-style output without a live run.
