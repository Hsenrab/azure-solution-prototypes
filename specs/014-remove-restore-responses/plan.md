# Implementation Plan: Remove and Restore Responses

**Date**: 2026-11-30 | **Spec**: [spec.md](./spec.md)

## Summary

Add a small management notebook targeting only the Bicep-defined Responses
operation. No infrastructure redesign or new resources.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/infra/gateway.bicep` | `byom01-responses`, `responses`, `POST /responses`, `Invoke GPT-5.4` | Reuse unchanged | Source of truth for restoration; keep deployed defaults. |
| `demos/byom01-capability-testing/notebooks/02_configure.ipynb` | Generated settings and subscription-scoped Azure CLI credential | Adapt | Load only subscription, group and APIM name. |
| `demos/byom01-capability-testing/notebooks/X_remove_responses.ipynb` | New maintenance utility | New | Separate SDK deletion and restoration actions. |
| `demos/byom01-capability-testing/README.md` | Notebook journey | Adapt | Add utility and Run All warning. |

## Technical decisions and constraints

- **Demo location**: keep the notebook in the existing BYOM notebooks folder.
- **Infrastructure and platform behavior**: Bicep remains unchanged and is the
  restoration source. SDK deletion is the explicitly requested temporary
  override; restore the operation or rerun configuration to end the override.
- **Identity, authentication and network**: preserve Entra management credentials,
  explicit generated subscription, existing policies and key-disabled resources.
- **Environment handoff and notebooks**: read generated `env/.env`; preserve
  canonical setup/destroy. No flags; Run All ends with Responses restored.
- **Dependencies**: use the already required APIM SDK and `OperationContract`.
- **Constitution check**: authoring references and local templates applied;
  no new architecture, live operations or error-only workaround.

## Changed files and validation

| Path | Necessary change | Check |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/X_remove_responses.ipynb` | Three settings/action sections | Built-in notebook summary, editor diagnostics, existing nbstripout hook. |
| `demos/byom01-capability-testing/README.md` | Entry and temporary-effect warning | Review against notebook behavior. |

Offline checks do not execute notebook code. Live acceptance, only under separate
authorization, is to load settings, remove and inspect the operation, then restore
and inspect the matching method/path/name while confirming unrelated routes remain.
No live checks are authorized for implementation.

## Deferred artifacts

None.
