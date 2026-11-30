# Tasks: Remove and Restore Responses

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

- [X] T001 Create `demos/byom01-capability-testing/notebooks/X_remove_responses.ipynb` using the Bicep-defined operation and existing SDK/settings patterns; keep removal and restoration separate and preserve all other resources.
- [X] T002 After T001, add the utility and immediate-action/Run All warning to `demos/byom01-capability-testing/README.md`.
- [X] T003 After T001-T002, validate the notebook with built-in summary/diagnostics and the existing nbstripout hook; check the diff. Do not execute Azure operations.

## Validation

Azure-dependent removal/restoration acceptance is unrun and requires separate
authorization. No resources are created for offline validation.

Built-in notebook summary confirmed seven cells with no executions. Editor
diagnostics reported no errors. The targeted existing pre-commit/nbstripout hook
and `git diff --check` passed. SDK delete/create-or-update signatures were checked
against the published APIM SDK reference; restoration method, path and display
name match `infra/gateway.bicep`. No catch-and-explain wrappers or fallback paths
were added. The deliberate temporary override ends with restoration or the
original Bicep configuration deployment.
