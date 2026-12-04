# Feature Specification: Configure an independent MCP Function

**Feature directory**: `specs/018-configure-function`

**Created**: 2026-12-03

**Status**: Approved

**Input**: Add a configuration notebook and Function App Bicep before the future
knowledge-base walkthrough. Deploy this Bicep only from the configuration
notebook, never from the original infrastructure deployment.

## Problem and hypothesis

Demo consumers cannot assume control of the third-party model gateway. They need
an independently deployable, small API-backed knowledge source.

Hypothesis: a configuration notebook can provision and publish a Python MCP
Function App with identity-based storage, then call a read-only synthetic
support-directory tool without APIM or an additional model/database.

## User journey

Run setup, select an explicit subscription/resource group, then run
`14_configure_function.ipynb` to deploy the standalone Bicep, publish the service,
save endpoint settings and verify its tool. An equivalent existing MCP service
can be supplied instead, skipping provisioning. A subsequent knowledge-base
notebook is a separate change.

### Observable acceptance

- [X] Original deployment notebooks and main Bicep have no Function dependency.
- [X] New Bicep compiles and defines Flex Consumption, key-disabled storage,
  managed identity/RBAC, and identity-authenticated telemetry.
- [ ] The notebook publishes the app and saves non-secret endpoint settings in
  `env/.env`, with process environment overrides on read.
- [ ] A live MCP tool call returns the expected synthetic service contact/hours.
  This acceptance needs separate live-Azure approval; offline checks are not a pass.

## Scope and constraints

### In scope

- Standalone Function infrastructure, minimal Python MCP source and one
  configuration notebook, with related environment contract/docs/metadata.
- Managed identity for host/deployment storage and telemetry. A separately
  managed MCP endpoint key authenticates tool callers.
- One bundled synthetic directory and a read-only lookup tool.

### Out of scope

- Knowledge-base/source creation, retrieval-model configuration, additional
  OpenAI/vector resources, APIM changes, real customer data or external APIs.
- Changes to original deployment/setup/destroy flows or live Azure operations
  without explicit approval.

### Compatibility boundaries

- Keep all runtime files in `demos/byom01-capability-testing/`.
- Bicep owns platform behavior; do not enable shared storage keys or publishing
  passwords to work around deployment.
- Use explicit subscription targeting and Azure SDKs where supported.
- Do not print or commit endpoint keys; keep them out of notebook outputs.
- Use portable resource names, not the manually created portal resources.
- Keep new resources in the selected demo group so the standard destroy flow
  remains applicable; do not delete pre-existing resources.

## Existing context

- `demos/byom01-capability-testing/notebooks/11_configure_search.ipynb`:
  configuration-time Bicep compilation/deployment and environment handoff.
- `demos/byom01-capability-testing/infra/search-foundation.bicep`:
  key-disabled storage and scoped data-plane permissions.
- `demos/byom01-capability-testing/infra/main.bicep`: existing foundation,
  deliberately unchanged.
- `demos/speech01-foundry-speech/infra/main.bicep`: identity-based Function
  storage example, but legacy Consumption packaging is not the approved Flex plan.
- `demos/byom01-capability-testing/README.md`, `metadata.json`, `requirements.txt`,
  and `env/.env.example`: existing journey and configuration contracts.

## Assumptions

- Selected region supports Python Flex Consumption and policy permits a public,
  authenticated MCP endpoint.
- The deployer can provision resources and assign the necessary scoped roles.
- An existing-service consumer supplies an already compatible MCP tool endpoint
  and credential; provisioning is optional, not silently attempted.

## Approved authentication revision

On 2026-12-03, the user requested main's notebook 06/07/08 browser-login option
in notebook 14, then approved matching that pattern while retaining CLI publishing.
Use `USE_BROWSER_AUTH = True` by default, select browser or CLI explicitly with
no fallback, and provide a separate ARM sign-in step. Infrastructure deployment
and MCP-key retrieval must share that credential. A supplied MCP endpoint key
still takes precedence. Document that publishing continues to need its own CLI
login. Preserve existing notebook outputs and Bicep settings; validate both
credential selections offline without signing in or changing live resources.

## Approved unified publishing revision

The user subsequently approved including publishing in the selected login:
browser mode must not require a separate CLI login. Supersede only the earlier
CLI-publishing exception. Upload the ZIP through the Flex HTTPS deployment API,
wait for that deployment's successful result, and surface failure/cancellation/
partial success or timeout explicitly. Keep local CLI Bicep compilation, existing
outputs, identity-only storage and all Bicep settings unchanged. Validate offline
with simulated HTTP responses; live Azure operations remain unapproved.

## Approved current MCP client revision

Replace notebook 14's deprecated `streamablehttp_client` with the supported
`streamable_http_client`, supplying endpoint-key headers through an explicitly
managed `httpx.AsyncClient`. Preserve verification behavior and saved outputs.
Require the verified MCP 1.30 API in the dependency contract. No unrelated
upgrades, infrastructure changes or live operations.
