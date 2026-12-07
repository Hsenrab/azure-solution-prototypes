# Tasks: Connected model evaluation

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

- [x] T001 Create `demos/byom01-capability-testing/notebooks/10_foundry_evaluation.ipynb`, reusing notebook 06's project setup and generated `chatModelReference`; run one inline question/answer through Foundry's built-in coherence judge, display results and clean up only the created evaluation.
- [x] T002 Update `demos/byom01-capability-testing/requirements.txt`, `README.md`, and `metadata.json` for the SDK minimum and preview evaluation journey.

## Validation

- [x] T003 Check `demos/byom01-capability-testing/notebooks/10_foundry_evaluation.ipynb` with notebook diagnostics and the existing notebook hygiene gate; validate the SDK request and output shape offline where possible.
- [ ] T004 With separate live-Azure approval, run `demos/byom01-capability-testing/notebooks/10_foundry_evaluation.ipynb`, confirm one coherence score and available gateway evidence, and clean up the test evaluation.

T003: VS Code notebook summary and diagnostics parsed the unexecuted notebook without errors. The existing nbstripout hook passed. The inline evaluation request was compared with the Microsoft SDK sample, and the result fields with the OpenAI Python 3.0.0 SDK type. No Azure run was performed.

User-run evidence: the one-off evaluation completed with a coherence score of
4/5 and the connected judge configured. APIM request evidence and cleanup
remain unconfirmed.

## Recurring extension

- [ ] T005 Extend notebook 10 with a separately managed weekly trace evaluation rule, result inspection, and cleanup, preserving existing outputs.
- [ ] T006 Update the SDK requirement, demo documentation, and metadata; add missing trace-evaluation permissions in Bicep only if confirmed necessary.
- [ ] T007 Validate notebook and SDK request shape, then create and inspect the rule against the authorized project. Report scheduled scoring as pending until a run supplies evidence.

## Teaching examples extension (2026-12-07)

- [x] T008 Add an optional comparison section before cleanup in `demos/byom01-capability-testing/notebooks/10_foundry_evaluation.ipynb`: 10 inline pairs, five likely passes and five deliberately incoherent likely failures, actual per-example results and summary. Preserve the existing judge, original run, authentication and cleanup.
- [x] T009 Validate Python syntax and the comparison request/result flow offline, including reordered results, missing scores and a failed run; preserve working notebook outputs.
- [ ] T010 With separate live approval, execute the comparison, inspect all 10 scores and whether intended failures occurred, and delete the test evaluation when finished.

T009: Notebook JSON and all Python cells parsed successfully. With the selected
demo interpreter and installed OpenAI SDK types, mocked execution submitted
exactly 10 query/response rows to the existing evaluation, matched reversed
results to teaching expectations, displayed actual scores/pass/fail and returned
explanations, and printed the summary and report link. Missing scores and failed
runs raised explicitly. No Azure operations or output-stripping checks were run;
actual judge scores and intended failures remain unverified.
