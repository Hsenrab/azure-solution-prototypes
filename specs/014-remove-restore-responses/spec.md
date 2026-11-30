# Feature Specification: Remove and Restore Responses

**Feature directory**: `specs/014-remove-restore-responses`
**Created**: 2026-11-30
**Status**: Approved
**Input**: Create `X_remove_responses.ipynb` with removal and restoration code.

## Problem and hypothesis

An engineer needs to temporarily unexpose Responses through the existing BYOM
APIM without dismantling its configuration. Removing only its operation and
recreating that operation from the Bicep-defined contract should preserve the
gateway, API policy, connected model and embeddings routes.

## User journey

Load generated settings, execute **Remove Responses**, then execute
**Restore Responses** when finished. Running all sections removes then restores.

### Observable acceptance

- [ ] Removal completes and the `responses` operation is absent from
  `byom01-responses`; unrelated routes remain.
- [ ] Restoration recreates `POST /responses` with display name
  `Invoke GPT-5.4` on the same API.

## Scope and constraints

### In scope

- One notebook with settings, removal and restoration sections; one README entry.
- Existing Python management SDK, explicit subscription and Entra credentials.

### Out of scope

- Chat Completions variants, API/service deletion, model changes and live execution.
- New dependencies, orchestration, confirmation flags or recovery wrappers.

### Compatibility boundaries

- Keep canonical setup/destroy notebooks and generated environment unchanged.
- This is an explicitly temporary runtime action, not a deployment default.
  Bicep remains authoritative; rerunning configuration restores the operation.
- Running an action cell is confirmation. Missing prerequisites and Azure errors
  propagate; restoration requires only the settings section, not prior removal.

## Existing context

- `demos/byom01-capability-testing/infra/gateway.bicep` declares the exact API
  and operation; its API-level policy remains in place during removal.
- `demos/byom01-capability-testing/notebooks/02_configure.ipynb` consumes
  generated subscription/resource settings and configures the shared gateway.

## Assumptions

- The existing BYOM gateway is configured and the user has operation-write access.
- Only the configured Responses operation is in scope, not every route on APIM.
