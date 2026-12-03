# Tasks: Guidance recommendations

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

- [x] T001 Adapt `demos/byom01-capability-testing/notebooks/demo-foundry-tools.ipynb`: add Step 5 setup/auth and inline cached Chat Completions using notebook 05b's APIM pattern, with a short report-based SYSTEM_PROMPT directly under Step 5. No helper function.
- [x] T002 Add the same French language-support question to the notebook, `demos/byom01-capability-testing/data/demo-foundry-tools/letter_fr.txt` and `docs/demo-foundry-tools-portal-guide.md`; align `README.md` and `metadata.json` with the simplified answer.

## Validation

- [x] T003 Validated Python/JSON, identical French letters and prompt placement; mocked the actual SDK's APIM Chat Completions/authentication paths and the final simplified request/cache paths offline. Targeted pre-commit cleanup on `demos/byom01-capability-testing/notebooks/demo-foundry-tools.ipynb` passed after all edits.
- [ ] T004 With explicit live approval, run `demos/byom01-capability-testing/notebooks/demo-foundry-tools.ipynb` through Step 5 with the revised letter; verify a brief language-support answer with one matching quote, then replay the cache. Earlier broad-prompt APIM success is user-run evidence, not validation of the revised question. Paid calls not authorized during implementation.

T001 and T002 are independent. T003 requires both; T004 requires T003 and live approval.
