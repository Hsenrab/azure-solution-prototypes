# Implementation Plan: Configure an independent MCP Function

**Date**: 2026-12-03 | **Spec**: [spec.md](./spec.md)

## Summary

Notebook 14 alone provisions standalone Flex Consumption infrastructure, publishes
a small Python Functions MCP-extension project, and checks its one read-only
contact-directory tool. Notebook 01, main Bicep, and APIM remain unchanged.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/11_configure_search.ipynb` | Load Configuration, Bicep compilation, SDK incremental deployment, dotenv output | Adapt | Copy the small-cell deployment pattern into 14 with Function-only parameters |
| `demos/byom01-capability-testing/app/notebook_helpers.py` | Azure CLI executable resolution | Reuse unchanged | Local Bicep compilation only; publishing uses the selected credential over HTTPS |
| `demos/byom01-capability-testing/infra/search-foundation.bicep` | Shared-key-disabled storage and scoped RBAC | Adapt | Dedicated Function storage, not a change to the Search account |
| `demos/byom01-capability-testing/infra/search-ner-billing-access.bicep` | Principal-sensitive role names via a module | Adapt | Function access module avoids runtime principal IDs in role resource names |
| `demos/speech01-foundry-speech/infra/main.bicep` | Legacy Linux Consumption package URL | Do not reuse | Flex uses managed deployment storage/OneDeploy, not WEBSITE_RUN_FROM_PACKAGE |
| `demos/byom01-capability-testing/infra/main.bicep`, notebooks 00/01/X_destroy | Existing foundation and canonical flows | Reuse unchanged | Only notebook 14 creates Function resources in the selected demo group |
| `demos/byom01-capability-testing/function_mcp/` | No MCP application exists | New | Bundled synthetic JSON plus one tool using the Functions MCP extension |
| Target README, metadata, requirements, environment example | Journey/configuration contracts | Adapt | Add only Function prerequisites, endpoint contract and live-unverified status |

## Technical decisions and constraints

- **Placement:** all runtime files under `demos/byom01-capability-testing/`.
- **Bicep first:** `infra/function.bicep` owns Flex FC1, Python 3.12, dedicated
  key-disabled storage/deployment container, a user-assigned identity, workspace,
  key-disabled Application Insights, and disabled basic publishing credentials.
  `infra/function-access.bicep` grants identity storage/telemetry permissions using
  the current principal in assignment names.
- **Authentication/network:** public HTTPS MCP Streamable HTTP endpoint,
  system-key protected by the Functions MCP extension. Host/deployment storage
  and Application Insights use Entra identity. No model or APIM changes.
- **Publishing:** compile Bicep with the existing CLI helper; deploy through
  `ResourceManagementClient`. Following the approved unified-publishing revision,
  discover the actual Repository/SCM hostname with the Web SDK and POST the four
  app files as an in-memory ZIP to `/api/publish?RemoteBuild=true`. The management
  SDK OneDeploy operation accepts a package URI, not a local ZIP stream, so use
  existing `httpx` for this direct HTTP upload. Request
  `https://appservice.azure.com/.default` from the selected credential, as the
  Azure CLI's Flex publisher does; never retrieve publishing credentials.
  Capture the returned deployment GUID, poll `/api/deployments/latest` once per
  second, and require matching ID and status 4. Earlier/different deployment
  success must not count. Status -1/3/5/6, unexpected status, HTTP errors or a
  900-second deadline fail explicitly; an accepted upload or disappearing status
  endpoint is not success. No retries/fallback to CLI/basic auth or storage keys.
  Use the same credential for all calls, refreshing cached tokens as needed.
  Keep upload and completion polling in separate small notebook cells.
- **Subscription/live boundary:** require explicit subscription and existing
  resource-group settings only at deployment. No subscription enumeration,
  automatic resource deletion or live operation during implementation.
- **Environment:** notebook reads dotenv plus process overrides and writes
  non-secret app name/resource ID/MCP URL. Endpoint keys remain in memory or a
  user-supplied environment variable, never displayed or persisted by the writer.
  Existing-service users skip deployment/publish and supply URL/key instead.
- **MCP credential:** retrieve only the `mcp_extension` system key through
  `WebSiteManagementClient` for the deployed app using the selected credential. Verify its actual hostname
  matches the configured endpoint before sending that credential.
- **Approved browser-login revision:** adapt fetched main `f386471` notebook 06's
  `USE_BROWSER_AUTH = True` selector and **Sign In to Foundry** pattern into
  notebook 14's **Load Configuration** and **Sign In to Azure**, substituting the
  ARM scope `https://management.azure.com/.default`. Reuse `credential` in
  `ResourceManagementClient` and `WebSiteManagementClient`; remove the implicit
  DefaultAzureCredential chain from MCP-key retrieval. The subsequently approved
  unified-publishing revision also uses this selected credential for source
  upload/status; the earlier separate CLI-publishing exception is superseded.
  No Bicep or dependency changes. Verify both selector branches without token
  acquisition and compile the changed notebook cells locally.
- **Dependencies:** add local `azure-mgmt-web` for SDK app/key access and `mcp`
  for protocol-correct verification. App requirements contain `azure-functions`
  only; no LLM package or database.

Implementation references:
[Flex Bicep and identities](https://learn.microsoft.com/en-us/azure/azure-functions/functions-create-first-function-bicep),
[MCP binding/authentication](https://learn.microsoft.com/en-us/azure/azure-functions/functions-bindings-mcp),
[Flex publishing](https://learn.microsoft.com/en-us/azure/azure-functions/flex-consumption-how-to),
[Entra publishing authentication](https://learn.microsoft.com/en-us/azure/app-service/deploy-authentication-types).
The direct Flex API, App Service token audience and status mapping are confirmed
in the [upstream CLI publisher](https://github.com/Azure/azure-cli/blob/dev/src/azure-cli/azure/cli/command_modules/appservice/custom.py)
and [cloud endpoint definitions](https://github.com/Azure/azure-cli/blob/dev/src/azure-cli-core/azure/cli/core/cloud.py).

Unified-publishing validation: execute the actual upload and wait cell sources
with a mocked Web SDK and `httpx.MockTransport`. Verify the ZIP contents, App
Service token scope, browser/CLI credential reuse, running-to-success, rejection
of a previous successful deployment, failure/partial success, HTTP rejection and
timeout. No additional test files, tooling, token requests or Azure operations.

## Constitution Check

Azure Demo Authoring and its bounded workflow were applied; spec approval received.
One self-contained extension, infrastructure-first settings, no local platform
workarounds, no additional model/storage-key enablement, and no new test framework.
Canonical setup/destroy notebooks remain unchanged. Notebook outputs are retained
during development; existing hygiene hooks apply at commit. Offline checks and
unrun Azure acceptance are reported separately.

## Changed files and validation

| Path under demo unless noted | Necessary change | Observable check |
|---|---|---|
| `infra/function.bicep`, `infra/function-access.bicep` | Independent infrastructure and scoped access | Built-in Bicep compilation, no diagnostics |
| `function_mcp/function_app.py`, `host.json`, `requirements.txt`, `contacts.json` | One read-only tool and bundled data | Python import/registration and expected synthetic JSON response locally |
| `notebooks/14_configure_function.ipynb` | Configure-only deployment, publish, endpoint writer, key loader and MCP check | Notebook structure/code checks; live MCP initialize/list/call only after approval |
| `requirements.txt`, `env/.env.example`, `README.md`, `metadata.json` | Dependencies, settings and instructions | Parse metadata/contract; preserve original infra and unrelated notebook |

Live journey: run notebook 14 through **Verify MCP Tool**. Expect
`get_support_contacts` in tools/list and a travel-assistance record containing the
synthetic transport email and opening hours. This proves hosting/protocol only,
not knowledge-base compatibility; that remains for the next feature. Deleting the
selected demo resource group with the existing destroy journey removes these new
resources too; never run it against an unrelated group.

## Deferred artifacts

None. Knowledge-base notebook and live Azure verification are deferred.

## Current MCP client revision

Adapt notebook 14's import and **Verify MCP Tool** context to the installed MCP
1.30 `streamable_http_client(url, http_client=...)` signature. Create/close an
`httpx.AsyncClient` in the same context, carrying `x-functions-key` and explicit
HTTP/read timeouts. Raise the demo MCP minimum to the verified 1.30 version and
document it. Preserve outputs and all assertions. Validate syntax and use a
mock HTTP transport with the real MCP client/session to exercise discovery and
the tool call, without Azure access.
