# BYOM capability testing

Test a Foundry connected model through an APIM gateway, explore non-LLM Foundry
Tools, compare direct model API calls, and experiment with Search integrated
vectorization. Use the deployment notebooks to build
the demo or run the Tools/Direct API examples against independently deployed resources.

## Problem and hypothesis

Provisioning resources does not make a gateway-managed model usable from Foundry.
An engineer should be able to configure a connected model using managed identities,
invoke GPT-5.4 through APIM from Foundry, and correlate the response with successful
gateway backend evidence.

The Search extension tests whether the same Blob ingestion/query pipeline can
establish a direct-Foundry baseline and distinguish compatible embedding routes
from rejected configurations. Registration or deployment alone is not success.

## Resource foundation and model backend

| Resource | SKU | Capacity |
|---|---|---|
| Azure API Management | Standard | 1 unit |
| Consumer Microsoft Foundry (`AIServices`) | S0 | One account with one project |
| Foundry IQ (Azure AI Search) | Standard (S1) | 1 replica, 1 partition |
| Backend Microsoft Foundry (`AIServices`) | S0 | Separate account with one project, hosting GPT-5.4 |
| Backend `gpt-5.4` deployment | GlobalStandard | 100 units (100,000 TPM) |
| Consumer and backend `text-embedding-3-small` | GlobalStandard | Matching catalog version and default capacity; 1,536 dimensions |
| Experiment Blob Storage | Standard_LRS | Key-disabled StorageV2, ten synthetic Markdown source blobs |
| Experiment-only APIM gateways | Premium classic and Premium v2 | Separate services, one unit each; deployed only in their experiment notebooks |
| Application Insights + Log Analytics | Workspace-based / PerGB2018 | One demo-owned telemetry destination, 30-day workspace retention |

Consumer region: **UK South**. Backend region: **Sweden Central**,
in a second resource group in the same selected subscription. GlobalStandard
inference for GPT-5.4 and embeddings may process outside their resource regions;
this is not a regional residency guarantee.
The deployment notebook sets the `Billing=X` tag on both resource groups and
may replace other group tags on rerun. Resource tags are not inherited automatically.
All service endpoints are public and authenticated.
Infrastructure is defined in [main.bicep](./infra/main.bicep).
The separate account/model are defined in [backend.bicep](./infra/backend.bicep).
The accounts, both projects, and APIM have system-assigned identities. The
[gateway template](./infra/gateway.bicep) defines the route, project connection,
Entra caller validation, and the Foundry tracing connection. The APIM
Application Insights logger and diagnostic are temporarily removed (see
[Known issues](#known-issues)). The
[backend access module](./infra/backend-access.bicep) grants APIM inference access
only on the backend account. Backend local
key authentication is disabled in Bicep, matching the current tenant-enforced
consumer behavior. The backend includes `byom01-backend-project` (with the default
demo ID) for Foundry portal navigation. GPT-5.4 remains an account-level deployment;
the backend project does not change the gateway route or host another model.

**Out of scope**: RAG answer generation, Foundry IQ connections,
Foundry IQ agent tools, streaming tests, failover, and load testing.
Notebook 12 adds Blob ingestion and vector retrieval, not an answering LLM.
Notebook 10 includes a one-off connected-model evaluation (preview).

**Costs**: APIM Standard and Search S1 have ongoing capacity charges even when
idle. Foundry uses S0; the backend deploys a pay-per-token model, but the
deployment/configuration notebooks make no inference calls. The Test notebook
makes one paid Foundry Responses request, and telemetry ingestion has usage charges.
Each direct-model example in the API notebook makes one additional paid request.
Foundry Tools examples incur Speech, translation, Language, document analysis,
Content Safety, or Content Understanding usage charges when run.
Check current
[APIM pricing](https://azure.microsoft.com/pricing/details/api-management/) and
[search pricing](https://azure.microsoft.com/pricing/details/search/), plus
[model pricing](https://azure.microsoft.com/pricing/details/cognitive-services/openai-service/), before
deploying. This is a prototype, not a production availability configuration.

## Prerequisites

- **Local setup:** Python >=3.10, VS Code with Jupyter support, and Azure CLI for
  the shared Azure sign-in step.
- **Notebook deployment:** an up-to-date Bicep compiler
  (`az bicep upgrade` if already installed), and an explicitly selected Azure
  subscription with permission to create/delete the
  resources and purge Foundry and APIM soft-deleted services. Configuration also
  requires connection-write permissions and role-assignment permissions on the
  backend account and telemetry component.
- **Deployment capacity:** available standard-tier capacity in UK South, or another region you choose
  for the consumer before deploying, and GPT-5.4 GlobalStandard quota in
  Sweden Central for the backend, plus `text-embedding-3-small` GlobalStandard
  quota in both regions. The notebook resolves the current generally
  available default model version from the regional catalog. No automatic model,
  region, subscription, or SKU fallback is used.
- **Deployment policy:** subscription policy must permit the public-access design. Do not bypass policy
  with tags or change tenant networking from a notebook.
- **Connected-model gateway:** **[PREVIEW]** upstream Responses routing must be available in the consuming
  project. Creating a connection does not enable the feature flight. See the
  [Foundry gateway guide](https://learn.microsoft.com/en-us/azure/foundry/agents/how-to/ai-gateway).
- **Connected-model test:** the signed-in identity needs **Foundry User** on the project and
  **Log Analytics Reader** or equivalent existing access on the generated workspace.
  Configuration does not automatically grant broader user permissions.
- **Self-deployed resources:** an existing Foundry account and/or a
  Responses-capable gateway/model for the examples you choose. Supply their
  settings and authorize your credentials as described in the Tools/Direct API
  notebooks. Provisioning permissions and backend model quota are not required
  just to call existing services.

## Notebook journey

| Notebook | Purpose |
|---|---|
| [00_setup.ipynb](./notebooks/00_setup.ipynb) | Create the venv/kernel, authenticate/select subscription, install dependencies |
| [01_deploy_infra.ipynb](./notebooks/01_deploy_infra.ipynb) | Deploy the consumer/backend resources and generate settings, or follow the skip guidance for self-deployed resources |
| [02_configure.ipynb](./notebooks/02_configure.ipynb) | Configure the managed-identity route, scoped RBAC, connected model, and telemetry; generate gateway settings |
| [03_test.ipynb](./notebooks/03_test.ipynb) | Invoke the connected model through Foundry, save correlated gateway evidence, and clean up the test version/conversation |
| [04_foundry_tools.ipynb](./notebooks/04_foundry_tools.ipynb) | Six non-LLM service SDK examples using the existing Foundry account; Document Intelligence is key-only |
| [demo-foundry-tools.ipynb](./notebooks/demo-foundry-tools.ipynb) | Read a public report, mask/translate an enquiry, enrich both, then use an existing Foundry LLM to answer the parent's language-support question |
| [05_direct_api.ipynb](./notebooks/05_direct_api.ipynb) | Pure Responses calls through APIM/Foundry via OpenAI SDK or HTTPS, plus an Azure AI Projects SDK example |
| [05b_direct_api.ipynb](./notebooks/05b_direct_api.ipynb) | Direct APIM Chat Completions via SDK/HTTPS with a complete base URL and optional API version; Foundry placeholders retain notebook 05's layout |
| [06_prompt_agent.ipynb](./notebooks/06_prompt_agent.ipynb) | Create a no-tool prompt agent on the connected model with pirate-style instructions |
| [07_toolbox_agent.ipynb](./notebooks/07_toolbox_agent.ipynb) | Give the pirate agent file search (town documents in `data/brackenford/`) and code interpreter, directly (tool agent) and through a toolbox (toolbox agent, which fails intermittently in preview) |
| [08_hosted_agent_hello.ipynb](./notebooks/08_hosted_agent_hello.ipynb) | Deploy a Microsoft Agent Framework agent with a custom Python tool (source in `hosted_agent_hello/`) as a Foundry hosted agent from a zip, using the connected model |
| [10_foundry_evaluation.ipynb](./notebooks/10_foundry_evaluation.ipynb) | Preview: test a built-in coherence evaluator with the Chat Completions connected model as judge |
| [11_configure_search.ipynb](./notebooks/11_configure_search.ipynb) | Configure Search's gateway access and related billing permissions only; save non-secret gateway settings |
| [12_search_integrated_vectorization.ipynb](./notebooks/12_search_integrated_vectorization.ipynb) | Configure, index and query the baseline pipeline through the configured shared APIM |
| [13_search_enrichment.ipynb](./notebooks/13_search_enrichment.ipynb) | Configure, index and query with native NER and indexing-time LLM summaries through existing APIM Chat Completions |
| [14_configure_function.ipynb](./notebooks/14_configure_function.ipynb) | Independently deploy and publish a small MCP Function and verify its synthetic contact-directory tool; no APIM dependency |
| [14b_create_support_index.ipynb](./notebooks/14b_create_support_index.ipynb) | Create a small text-only fictional support-directory index for notebook 15 |
| [15_search_mcp_knowledge.ipynb](./notebooks/15_search_mcp_knowledge.ipynb) | Query the indexes from notebooks 13 and 14b with minimal reasoning [PREVIEW] |
| [17_prompt_agent_tools.ipynb](./notebooks/17_prompt_agent_tools.ipynb) | Attach notebook 14's MCP Function and the GOV.UK bank-holidays API to a prompt agent |
| [experiment_search_without_apim.ipynb](./notebooks/experiment_search_without_apim.ipynb) | Display direct endpoints and test a knowledge base with the backend Foundry model [PREVIEW] |
| [experiment_search_premium_classic.ipynb](./notebooks/experiment_search_premium_classic.ipynb) | Create embeddings and Chat Completions endpoints on Premium classic APIM |
| [experiment_search_premium_v2.ipynb](./notebooks/experiment_search_premium_v2.ipynb) | Create Premium v2 endpoints, a knowledge base, and test retrieval [PREVIEW] |
| [X_remove_responses.ipynb](./notebooks/X_remove_responses.ipynb) | Temporarily remove or restore only the existing APIM Responses operation |
| [X_destroy_backend.ipynb](./notebooks/X_destroy_backend.ipynb) | Separately review and explicitly delete the backend resource group, then purge and verify its exact Foundry account |
| [X_destroy.ipynb](./notebooks/X_destroy.ipynb) | Standard resource deletion and Cognitive Services purge |

### Prompt agent with MCP and OpenAPI

[Notebook 17](./notebooks/17_prompt_agent_tools.ipynb) reuses the project and
model from notebook 06 and the deployed Function from notebook 14. It creates a
prompt agent with the fictional contact-directory MCP tool and an OpenAPI tool
for the public [GOV.UK bank-holidays API](https://www.api.gov.uk/gds/bank-holidays/).
Bank holidays are not school-term dates. The public API receives no private data
in this example.

The user needs Foundry agent and project-connection permissions and access to
the Function's MCP system key. The key is passed through a secure Bicep
parameter to a Foundry project connection, not printed or saved locally. People
with access to project connections may access shared credentials. The example
uses the read-only MCP tool without approval prompts. Model inference and
Function execution can incur charges.

Two live runs on 10 December 2026 returned the synthetic transport contact and
a bank holiday through their respective tools. The second run verified deletion
of its conversation, agent version, connections and deployment record. Other
models, projects and network configurations remain unverified. Keep the local
ownership journal until the notebook's cleanup succeeds.

### Optional knowledge-base application registration

[Knowledge-base identity Bicep](./infra/knowledge-base-identity/main.bicep)
creates a single-tenant Entra application and its service principal. Its
`applicationId` output is the bare application ID intended for a Search
`managedIdentityAudience`; it is not Search's managed identity. The template
requests v2 access tokens, creates no credentials or role assignments, and does
not itself change APIM or create a knowledge base. The Premium experiment
gateway templates use this ID for their chat audience. Token issuance and the
complete connection remain unverified.

Run this optional deployment only when authorized, from the repository root.
It requires Bicep 0.36.1 or later, access to the Microsoft Graph Bicep extension,
Azure deployment permissions, and the required Graph and Entra permissions to
create applications and service principals. The documented least-privileged
delegated Graph permission for both resources is `Application.ReadWrite.All`;
tenant consent and user permissions also apply. See the [Graph Bicep
quickstart](https://learn.microsoft.com/graph/templates/bicep/quickstart-create-bicep-interactive-mode)
and [application permissions reference](https://learn.microsoft.com/graph/templates/bicep/reference/applications?view=graph-bicep-1.0).
Use a unique name not already owned by another application; reuse it for
redeployments. Explicitly select a subscription in the intended tenant:

```powershell
az deployment group create --subscription "<subscription-id>" --resource-group "<demo-resource-group>" --template-file ".\demos\byom01-capability-testing\infra\knowledge-base-identity\main.bicep" --parameters applicationUniqueName="<tenant-unique-name>"
```

Save the nonsecret `applicationId` and `applicationObjectId` outputs. Set
`SEARCH_PLANNING_APP_ID` to `applicationId` in the notebook kernel's environment
or in `env/.env` before deploying either Premium gateway; a process environment
value takes precedence. Rerun the identity deployment if it was created before
the template requested v2 access tokens. The application is a tenant resource,
not part of the resource group: deleting the
group or running the destroy notebook does not remove it. When it is no longer
needed, verify its object ID and ownership, then explicitly delete that
application registration using the Entra admin center or
`az ad app delete --id "<application-object-id>"`. Deletion is separate from
this demo's Azure resource cleanup and can leave the application soft-deleted.

### Independent MCP Function configuration

[Notebook 14](./notebooks/14_configure_function.ipynb) prepares an API-backed
source for a later knowledge-base walkthrough. **Only this notebook** deploys
[function.bicep](./infra/function.bicep); the original infrastructure deployment,
main Bicep and third-party gateway remain unchanged. No knowledge source or
knowledge base is created yet, and no new OpenAI resource or vector database is
needed. **User-run verified 2026-12-04:** MCP initialization, tool discovery and
the directory call succeeded. This verifies endpoint/tool access, not
infrastructure deployment, publishing, storage/telemetry authentication, cleanup
or knowledge-base integration end to end.

The notebook provisions a Python 3.12 Flex Consumption Function App, dedicated
key-disabled storage/deployment container, a user-assigned identity, workspace and
Application Insights. Storage and telemetry use managed identity, with scoped
permissions in [function-access.bicep](./infra/function-access.bicep). Basic
publishing credentials and local Application Insights authentication stay disabled.
Flex has no always-ready instances configured; cold starts can add latency.
Function execution/build, storage and telemetry incur usage charges.

After updating dependencies through setup, supply the explicitly selected
`AZURE_SUBSCRIPTION_ID`, existing intended demo `AZURE_RESOURCE_GROUP`, and a
supported `AZURE_LOCATION` through environment settings. The deployer needs
resource creation, role-assignment, app publishing and host-key-read permissions.
Use Azure CLI with Bicep support for local template compilation only; this step
doesn't need an Azure login. The notebook uses the Resource Management SDK to
deploy infrastructure and HTTPS to upload the in-memory ZIP to the deployed app's
actual SCM `/api/publish` endpoint with remote Linux build. The management SDK's
deployment operation accepts a package URL, not a local ZIP stream.
Do not enable shared keys or change networking to work around local restrictions.
Role grants can take a few minutes to propagate before publishing.

In **Load Configuration**, `USE_BROWSER_AUTH = False` (current default) reuses
`AzureCliCredential`; set it to `True` to select `InteractiveBrowserCredential`.
Notebooks 06/07/08 default to browser authentication, independently of this flag.
**Sign In to Azure** explicitly acquires an ARM token without displaying it;
in browser mode, check for a browser window behind VS Code. Infrastructure
deployment, publishing/status polling and MCP-key retrieval reuse this selected
credential without automatic fallback. Publishing requests an App Service token
(`https://appservice.azure.com/.default`) from the same credential.
**Browser mode does not require a separate `az login`.**

After **Publish MCP Service** accepts the upload, run **Wait for Publishing**.
It polls the SCM status once per second for up to 15 minutes and requires
success for the returned deployment ID, not an earlier successful deployment.
Failed, cancelled, conflicting or partially successful deployments and HTTP
errors stop the notebook. A timeout or disappearing SCM status endpoint leaves
completion unverified; inspect deployment logs before publishing again. Tokens
aren't printed or persisted, and basic publishing authentication stays disabled.

[function_mcp/](./function_mcp/) contains just one read-only tool,
`get_support_contacts`, returning three fictional records for transport,
attendance and family-language support. The bundled snapshot is returned live by
the API, but isn't a real-time feed from an external service. **Verify MCP Tool**
initializes an MCP session, lists tools and checks the returned transport
contact/hours. It does not prove Search knowledge-base integration.
Verification uses the current MCP `streamable_http_client` API with a scoped
`httpx.AsyncClient` supplying the endpoint-key header; MCP 1.30 or later is required.

The notebook writes `MCP_FUNCTION_APP_NAME`, `MCP_FUNCTION_RESOURCE_ID` and
`MCP_SERVER_URL` to `env/.env`; process variables override file values on read.
The MCP extension requires its **`mcp_extension` system key**, sent as
`x-functions-key`, not an ordinary function key or storage key. Notebook 14 obtains
it in memory through the Web management SDK and the selected browser/CLI credential, checks
the app hostname matches, and never saves or prints it. In a fresh kernel rerun
**Load Configuration**, **Sign In to Azure** and **Load MCP Credential** before verification. An
explicit `MCP_SERVER_KEY` takes precedence without an automatic authentication
retry. Never commit a key or paste it into notebook source/output.

**Existing resources:** if an equivalent HTTPS MCP service already exposes this
tool/response, skip sign-in, prepare, infrastructure deployment, publishing/wait and settings
writer sections. Supply `MCP_SERVER_URL` and `MCP_SERVER_KEY` and run the credential
and verification sections. An empty Function App is not an equivalent service.
No APIM ownership or gateway configuration is required for this notebook.

All newly provisioned resources live in the selected demo group and are removed
by the standard destroy journey when that group is intentionally deleted. Never
use group deletion to remove a Function hosted with unrelated pre-existing
resources. Live deployment/publishing and cleanup acceptance have not been
independently verified; the successful user-run MCP check does not establish them.

### Knowledge base with Search index [PREVIEW]

[Notebook 14b](./notebooks/14b_create_support_index.ipynb) creates a text-only
index with fictional transport-desk contact details. It uses no chat model,
embeddings or APIM. It creates the fixed `byom01-support-directory` index once;
an existing index with that name is not overwritten. Index creation requires
Search Service Contributor, and uploading records requires Search Index Data
Contributor.

[Notebook 15](./notebooks/15_search_mcp_knowledge.ipynb) uses the populated
indexes from notebooks 13 and 14b in a model-free knowledge base with minimal
reasoning. The result is extractive, not a synthesized answer. The user needs
Search Service Contributor and Search Index Data Reader; semantic ranker must
be enabled. The notebook requires a reference from each index and no model
planning activity. Cleanup removes only its owned knowledge objects, retaining
both indexes; a separate optional cleanup handles the previous MCP version.

Semantic ranking and embeddings can incur charges. The index's configured
vectorizer may call shared APIM for query embeddings. The new index and two-source retrieval are live-unverified.

The [Foundry Tools walkthrough](./notebooks/demo-foundry-tools.ipynb) keeps steps
1–4 non-LLM. **Step 5 — ANSWER** uses the existing APIM Chat Completions route:
`APIM_BASE_URL`, `APIM_MODEL_NAME` and `APIM_TOKEN_SCOPE` from notebook 05b, with a
configured `APIM_API_KEY` taking precedence and optional
`APIM_API_KEY_HEADER`. It calls the Foundry model through APIM, not the Foundry
project endpoint. No new resources or dependencies are needed. It sends
the extracted public report and masked English enquiry, asks what language
support a child at the described stage generally needs, and requests a brief
answer with one supporting quote. The answer is general information, not an
individual assessment or admissions/dyslexia advice. Model usage is charged.
After changing the letter or prompt, run with `USE_CACHED = False` to refresh
the results before replaying them.

Notebook 08 exports container/tool traces with Entra authentication; local authentication stays disabled. It reads `FOUNDRY_TRACING_CONNECTION_NAME` from `env/.env`, generated from Bicep's connection-name output by Configure's **Write Gateway Settings**. Rerun Configure's gateway deployment/readback/writer to generate the new setting; for an existing project, supply its tracing connection name. The Foundry connection identifies the Application Insights resource; its connection string is read through Azure Resource Manager. After the version becomes active, **Grant Telemetry Access** uses the Python SDK with the credential selected by `USE_BROWSER_AUTH` to assign Monitoring Metrics Publisher to the agent identity on that resource. This works with demo-deployed or pre-existing resources without a CLI subprocess or Bicep compilation. The role, scope and deterministic assignment name match [hosted-agent-telemetry.bicep](./infra/hosted-agent-telemetry.bicep). The deployer needs read and role-assignment permissions on Application Insights in addition to Foundry Project Manager, but no ARM template-deployment permission. Allow 2-5 minutes for RBAC propagation before invoking the agent. **Check Telemetry Access** then polls for that response's tool-call span for five minutes without another model call; the signed-in user needs log-query access. A timeout leaves ingestion unverified, rather than proving RBAC failed. **Verified 2026-11-25:** the current response's `execute_tool tide_times` span was found in Application Insights, confirming Entra-authenticated container telemetry works. The final cleanup removes the version and its telemetry role assignment.

Notebook 08 reads the project endpoint, subscription and tracing connection name
from `env/.env`, without loading gateway configuration. **Select Foundry Model**
uses `FOUNDRY_MODEL_NAME` and passes it into the new hosted version's
`FOUNDRY_MODEL_DEPLOYMENT_NAME` environment variable. Hosted serving and
container-to-Foundry calls remain Responses-based. Changing the model requires
cleanup, a new hosted-agent version and its telemetry setup. Model compatibility
must be verified for the selected project; earlier results do not validate other
models or connections.

Notebook 09 remains reserved for the deferred hosted MAF workflow.

Notebook 10 submits one inline question and answer to Foundry's built-in coherence
evaluator, using the existing Chat Completions connected model as its judge. It
requires the configured project, [evaluation permissions](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/evaluation-permissions),
and the updated setup dependencies. The preview feature may not be available in
every region. Running it incurs model inference charges; inspect the score and
delete the test evaluation in the notebook. The connected-model evaluation
scenario has not yet been live-verified.

[05b_direct_api.ipynb](./notebooks/05b_direct_api.ipynb) keeps notebook 05's
19-cell layout and section order, but only its two direct APIM Chat Completions
examples are runnable. Run **Load Endpoint Settings** and **Configure
Authentication**, then choose **APIM via SDK** or **APIM via HTTPS**. Earlier
manual Entra successes are recorded in [spec 007](../../specs/007-byom-direct-api/spec.md).
A user-run HTTPS request also returned a poem and completion ID with API-key
authentication, a deployment-specific base URL and an explicit API version.
This verifies the tested combination, not all gateways or the SDK path for it.
The Foundry settings/authentication and three request positions are Markdown
placeholders linking back to those APIM examples. No Foundry settings are needed
by 05b, and no failing Foundry request or automatic fallback is executed.

05b also accepts deployment-specific Chat Completions base URLs and an
optional `api-version` query. It keeps the same
OpenAI client, key-or-Entra authentication and response checks.
Set `APIM_BASE_URL` in `env/.env` to the
complete prefix before `/chat/completions`, such as
`https://<gateway>/<prefix>/openai/deployments/<deployment>/`, and
`APIM_MODEL_NAME` to the accepted deployment/model. Set optional
`APIM_API_VERSION` to the version required by the gateway; empty sends no version
query. The SDK uses `default_query` and HTTPS uses `params`, not a query string
inside the base URL. All routing values come from the file, with no customer
defaults or automatic route fallback. These settings are shared: a
deployment-specific base URL is not the v1 URL expected by notebook 05.
Load settings/authentication and choose one request example; each execution is
one paid call. Leave the version empty to preserve the original no-query v1
flow. 05b requires an
existing matching gateway route, not a change to this demo's v1 Bicep deployment.

The direct Foundry project Chat Completions experiments returned HTTP 404,
including with `byom01-gateway-chat/gpt-5.4`; that observed result is retained in
[spec 007](../../specs/007-byom-direct-api/spec.md). This is not a universal
Foundry Chat Completions limitation and does not change notebook 05's Responses
examples or the connected-model agent examples.

The APIM route must already expose `POST /chat/completions`.
[gateway.bicep](./infra/gateway.bicep) defines Responses and Chat Completions on
the same API/base URL with the same model validation, caller restrictions and
managed-identity backend access. If needed, run
[02_configure.ipynb](./notebooks/02_configure.ipynb) through **Write Gateway
Settings** to deploy the operation and generate APIM settings. Configure still
creates both connections and writes `FOUNDRY_CHAT_MODEL_NAME`; 05b no longer
consumes that setting. The separate Chat connection remains available to the
agent examples, and the original Responses connection/settings are unchanged.
Rerunning Configure also recreates Responses if it was temporarily removed.

In [X_remove_responses.ipynb](./notebooks/X_remove_responses.ipynb), **Remove
Responses** and **Restore Responses** execute immediately when run. Run All
removes then restores the operation; stop after removal to leave it unavailable.
The utility preserves APIM, policies, connected models and embeddings, and does
not add Chat Completions. This is a temporary runtime override: the original
configuration notebook also restores the Bicep-defined Responses operation.

## Search vectorization experiments

Run [11_configure_search.ipynb](./notebooks/11_configure_search.ipynb) once after
the shared foundation and [02_configure.ipynb](./notebooks/02_configure.ipynb).
It configures Search's access to the existing gateway and keyless NER billing
permissions only. It does not create Search indexes, skillsets or indexers, upload
documents, or call a model. It writes non-secret Search gateway settings to
`env/.env` after successful deployment. Notebook 02 writes the workspace settings.
Notebooks 11-13 read `.env` with process environment variables taking precedence;
neither `gateway.json` nor a Search configuration JSON file is required.

**Existing resources:** reuse them; no new Search or APIM service is needed.
Skip gateway setup when equivalent routes/permissions and matching environment
settings already exist. Supply the variables directly for existing resources;
see [the environment contract](./env/.env.example). Existing services alone do not guarantee that Search can
call the gateway or use keyless NER billing. Shared chat authorization/policy stays
in notebook 02. Rerun gateway setup only when that configuration needs updating.

For notebooks 12/13, an existing storage account that permits Shared Key access
can use `SEARCH_STORAGE_ACCOUNT_KEY` from the local `env/.env` or process environment.
A nonempty key is used for both document uploads and the Search indexer's Blob
connection; empty or absent keeps Entra (your identity for uploads, Search's
managed identity for indexing). The notebook announces the method without writing
the key to output or result files. Search stores the key in its data source
credentials. Keep it out of notebook source and version control, and rerun
**Configure Baseline Search** after rotating it. This does not change Search or
APIM authentication. Bicep-created storage remains keyless; do not enable Shared
Key on it to use this option.

Notebooks 12/13 also accept an optional `AZURE_SEARCH_API_KEY` from the local
environment. Use a Search **admin key**, not a query key, with API-key
authentication enabled on the existing service. A nonempty key authenticates all
Search configuration, indexing and query operations; empty or absent uses
DefaultAzureCredential. The selected method is announced without exposing the
key in output or result files. This is separate from the Blob account key and
does not change Search-to-APIM authentication or bypass network restrictions.
The existing Search Bicep already permits Entra or API keys; no platform change
is needed. Restart the kernel and rerun from configuration after changing keys.

For Search-to-gateway embedding calls in notebooks 12/13, optionally set
`EMBEDDING_API_KEY` to a key accepted by that gateway in the `api-key` header.
It is supplied to both the indexing embedding skill and the query vectorizer;
empty or absent retains Search's managed identity. This is not the Search admin
key or Blob key. The method is announced without exposing the key in notebook
output or result JSON; Azure Search stores it in the skill/vectorizer
configuration. Restart the kernel, rerun configuration and **Initialize Results**,
then **Configure Baseline Search** to apply or rotate it before indexing/querying.
In notebook 13, use **Define Enrichment Skills** and **Configure Enriched Search**
instead to rebuild and apply both embedding definitions.
Gateways requiring only another key header need gateway-side configuration;
the native embedding integration does not offer a custom header setting.
No gateway policy, identity, network or deployment settings are changed.

Notebook 13's summary skill separately uses `APIM_API_KEY` when nonempty, sent as
`api-key`; empty retains Search's managed identity. Its definition preview shows
only non-secret index/skill metadata, not full definitions containing keys.
Native NER billing uses `FOUNDRY_API_KEY` when nonempty, with the subdomain at
`SEARCH_BILLING_ENDPOINT`. It must be a native key for that AIServices account,
not an APIM/model-only key, and the account must permit key authentication.
Azure Search stores it in the skillset's billing configuration; notebook output
and result JSON exclude it. Empty or absent retains Search's managed identity
and its billing permissions. Rebuild **Define Enrichment Skills**, then run
**Configure Enriched Search** after changing or rotating it. No infrastructure
or account authentication settings are changed.
Notebook 13's gateway checks are opt-in: **Load Configuration** defaults to
`RUN_GATEWAY_CHECKS = False`. **Check Gateway Evidence** then records `not-run`
without loading telemetry settings or accessing logs, so **Run All** does not
require them. This is not routing verification. To collect evidence, set the
flag to `True`, rerun **Load Configuration**, then **Check Gateway Evidence**.
No new indexing or inference request is needed.
Enabled gateway evidence still uses DefaultAzureCredential and Log Analytics
access. **Check Gateway Evidence** separately reloads and validates
`FOUNDRY_BACKEND_OPENAI_ENDPOINT`, `AZURE_APIM_RESOURCE_ID`,
`LOG_ANALYTICS_WORKSPACE_ID`, `SEARCH_EMBEDDING_API_ID`,
`SEARCH_EMBEDDING_OPERATION_ID`, `SEARCH_SUMMARY_API_ID` and
`SEARCH_SUMMARY_OPERATION_ID`. These log-only settings do not block
**Load Configuration**, **Initialize Results** or the pipeline. Supply the actual
native backend root for the backend endpoint, not the APIM URL. Missing enabled
check settings fail before querying logs; disabled checks do not verify routing.
You can add these settings and rerun the evidence step without another inference
request. The optional keys do not replace the log-reader identity requirement.

Notebook 13 does not require `AZURE_SUBSCRIPTION_ID`: it uses the configured
data-plane endpoints, not subscription-level management operations.
`EMBEDDING_MODEL_VERSION` is optional metadata in its saved results; absent or
empty records `not recorded`. It is not sent to Search and does not change the
embedding skill or vectorizer. Other notebooks' requirements are unchanged.

[Notebook 12](./notebooks/12_search_integrated_vectorization.ipynb) consumes those
environment settings, uploads the ten sources, configures its own Search pipeline, indexes,
queries and collects gateway evidence. It uses Search's managed identity or the
optional embedding key as gateway caller; the Bicep-managed APIM uses its identity
for backend embeddings, not a connected embedding model. Its Search objects remain
`byom01-embedding-existing-apim`; fresh runtime results save to
`outputs/search-experiment-existing-apim.json`. No gateway deployment is repeated
in the run notebook. Shared resources/configuration
remain retained. Compatibility must be measured for the deployed gateway tier;
successful Premium runs do not establish compatibility for other tiers.

The shared environment values include `APIM_ENDPOINT` (gateway root),
`AZURE_APIM_RESOURCE_ID` and `LOG_ANALYTICS_WORKSPACE_ID` (workspace customer GUID).
Notebook 12 additionally requires `SEARCH_EMBEDDING_API_ID` and
`SEARCH_EMBEDDING_OPERATION_ID`. Notebook 13 requires `SEARCH_SUMMARY_URI` and
`SEARCH_BILLING_ENDPOINT` for its pipeline; its API/operation IDs are required
only when gateway checks are enabled, as listed above. The summary model uses
the existing `APIM_MODEL_NAME`: the gateway's chat deployment name or alias,
matching notebooks 05/05b. Notebook 13 does not require
`FOUNDRY_BACKEND_DEPLOYMENT_NAME`. Notebook 11 needs
`LOG_ANALYTICS_WORKSPACE_RESOURCE_ID` to configure diagnostics. Other Storage,
Search and embedding settings remain unchanged. JSON files under `outputs/` are
experiment evidence only.

**Not live-verified.** Run the shared deployment's **Select Matching Embeddings and
Check Quota** and **Deploy Search Foundation**, then **Write env/.env**.
The [foundation template](./infra/search-foundation.bicep) adds matching embeddings
in the existing UK South/Sweden Central accounts and authenticated Blob Storage;
it also grants the deploying user Search Index Data Contributor on the Search
service for document uploads. This grants access to data across all its indexes.
[main.bicep](./infra/main.bicep) defines Search identity/Entra access.
No Premium service is provisioned in the shared deployment notebook.
Rerun setup's dependency-installation step after updating the repository.

If that user already has a separately created Search Index Data Contributor
assignment at the same Search service scope, the foundation deployment can fail
with `RoleAssignmentExists`: Azure assigns role assignments unique names, and
the template uses a deterministic name. After confirming the exact existing
assignment, remove only that assignment before redeploying the foundation so
Bicep can recreate it. This temporarily removes that assignment's permissions;
do not remove unrelated or inherited assignments.

### Indexing-time entities and summaries

[Notebook 13](./notebooks/13_search_enrichment.ipynb) follows notebook 12's journey,
using the same ten sources, chunks, original-text embeddings and three queries.
It adds native NER for people, organizations and locations, plus a short English
summary per chunk using the native GenAI Prompt skill. The index stores these
alongside the original passages; summaries do not replace the embedded text.
The predominantly English corpus uses English NER defaults.

For GPT-5 summaries, notebook 13 omits explicit `commonModelParameters.maxTokens`
and supplies `extraParameters.max_completion_tokens = 1024` with `passThrough`,
keeping temperature at 1.0. This uses the native skill's documented model-specific
parameter extension without changing the gateway, endpoint or authentication.
The installed SDK serializes this shape correctly, but native indexing still
needs to verify whether Search avoids adding the legacy default downstream.
After updating, rerun **Define Enrichment Skills**, **Configure Enriched Search**
and the indexer step; changing the definition alone does not update Azure Search.

The enriched index also defines `education-semantic` as its default semantic
configuration, using `title` for the title and original `chunk` text for content.
This prepares the index for a knowledge source without changing existing queries
or embeddings. For an existing index, rerun **Define Enrichment Skills** and
**Configure Enriched Search** after loading configuration; no document upload or
indexer run is needed just to add this setting. Semantic queries separately
require service-level semantic ranker enablement and can incur charges; notebook
13 does not enable the service feature or issue semantic queries.

**Rerun [02_configure.ipynb](./notebooks/02_configure.ipynb) after updating.**
[gateway.bicep](./infra/gateway.bicep) adds Search's managed identity to the existing
API-wide caller allowlist alongside the project and optional user. Search uses
only the existing **Chat Completions** operation for summaries; the allowlist also
permits Responses. No new chat route, model deployment or API key is needed.
The existing gateway policy translates native skill generation parameters for the
GPT-5.4 backend only on Search's Chat Completions calls; other callers are unchanged.

[search-enrichment.bicep](./infra/search-enrichment.bicep), deployed from notebook 11,
reuses the existing embeddings module, enables no-payload gateway diagnostics on
the existing chat API, and grants Search **Cognitive Services User** on the
consuming Foundry account for keyless NER billing. NER is Search-managed Foundry
Tools processing, not an APIM request. Deploying requires role-assignment rights
on that Foundry account in addition to the baseline prerequisites.
Its billing endpoint uses the account's configured custom subdomain, which need
not match the Azure resource name.

Search objects use `byom01-embedding-existing-apim-enrichment`; evidence saves to
`outputs/search-experiment-existing-apim-enrichment.json`. Baseline Search objects
and results remain separate. Both run notebooks read gateway environment settings
and configure their own Search objects from fresh kernels. Skill definitions live
in the enriched notebook, not notebook 11. Inspect the stored entities/summaries,
check summary fidelity against the original text, and confirm the three expected
sources appear in the top three. Gateway evidence separates indexing-time
Chat Completions from embedding calls.

**Live-unverified.** NER, model inference, reindexing and telemetry can incur charges.
The native summary skill has a fixed 30-second timeout; successful offline checks
do not establish model latency, grounding, or compatibility with a given APIM tier.
Shared resources, added permissions/diagnostics and Search objects remain retained.
Use stable Search API `2026-10-01` for this new skillset; earlier experiments retain
their existing API and behavior.

#### NER billing role-assignment migration

The NER billing assignment name now includes Search's current managed-identity
principal ID so recreating Search does not try to update an immutable principal
on the old assignment. Fresh deployments require no migration.

If the earlier template already created this grant, a new assignment name for
the same role/principal/scope can cause `RoleAssignmentExists`. Before redeploying
notebook 11, locate the **previous** deployment's `nerBillingRoleAssignmentId`
output. Verify that exact assignment grants **Cognitive Services User** on the
intended consuming Foundry account to the intended Search identity (or its deleted
predecessor). Remove only that previous demo-owned assignment, then deploy
notebook 11 to recreate the grant with the new name. NER billing access can be
interrupted during this replacement; do not remove unrelated grants. The
notebooks do not perform this migration automatically.

The standalone `experiment_search_*` notebooks display direct Foundry endpoints
or deploy experiment-owned APIM gateways with embeddings and Chat Completions
endpoints. The direct and Premium v2 experiments also create separate knowledge
bases and test retrieval [PREVIEW]; Premium classic remains endpoint-only. None
uploads documents or creates an index. Existing saved results are not overwritten.
Notebook 13 remains the separate enrichment and indexing journey.

| Test | Route | Interpretation |
|---|---|---|
| Without APIM | Search -> backend Foundry directly | Displays endpoints and tests knowledge-base retrieval; live-unverified |
| Premium classic | Search -> Premium classic APIM -> backend Foundry | Explicitly outside the documented Search/APIM tier boundary |
| Premium v2 | Search -> Premium v2 APIM -> backend Foundry | Documented gateway tier; knowledge-base retrieval is live-unverified |

See [Search/APIM support](https://learn.microsoft.com/en-us/azure/search/search-how-to-configure-azure-openai-api-management)
for the gateway support boundary. The Premium gateway endpoints check Search's
managed identity. Embeddings accepts the Cognitive Services audience; Chat
Completions accepts the configured application ID as the knowledge-base
audience and no longer accepts the enrichment audience. Endpoint deployment is
not evidence that inference or knowledge-base retrieval works.

For the Premium v2 knowledge base, first run notebook 13 to populate the
`byom01-embedding-existing-apim-enrichment` index and its
`education-semantic` configuration. The Search service must have semantic
ranker enabled. Deploy the application registration and updated Premium v2
gateway, and supply `SEARCH_PLANNING_APP_ID` as described above. The signed-in
user needs Search Service Contributor to create the knowledge source and base,
and Search Index Data Reader to retrieve. The [preview compatible-model
connection](https://learn.microsoft.com/azure/search/agentic-retrieval-how-to-create-knowledge-base#use-an-openai-compatible-model-preview)
uses the Search system-assigned identity, the app ID as audience and the
gateway's Chat Completions URL.

The **Create Knowledge Source** and **Create Knowledge Base** sections create
the owned source and knowledge base. In both notebooks, **Use Knowledge Base
Without Model Planning** sends the same question as a semantic intent with
minimal reasoning, returning extractive content without calling the configured
chat model. This comparison is live-unverified and semantic ranking can incur
charges. **Use Knowledge Base** asks the question with low reasoning and requires
model-planning activity and a reference from that source. It returns extractive
content rather than a synthesized answer. Check sanitized APIM telemetry to
confirm the gateway operation and backend: retrieval activity alone is not
gateway evidence. Model usage and semantic ranking can incur charges.

The separate ignored `outputs/search-knowledge-premium-v2.json` journal records
the exact owned objects for retries and **Clean Up Knowledge Base**. Keep it
until cleanup succeeds. Cleanup leaves the existing index and application
registration untouched. The earlier optional cleanup section remains for
objects recorded by previous versions. Live creation, retrieval and cleanup
have not been validated.

The direct experiment copies the same source, question, retrieval and cleanup
flow but connects Search directly to the existing backend model, without the
gateway or application registration. It requires the Search managed identity's
**Cognitive Services OpenAI User** role on the backend account, defined by the
shared foundation Bicep; deploy the updated foundation if that grant is not
already present. It records separate objects in
`outputs/search-knowledge-without-apim.json`. Keep that journal until its
**Clean Up Knowledge Base** step succeeds. Retrieval incurs model and semantic
ranking charges; live creation, retrieval and cleanup are unverified.

The user needs appropriate ARM deployment, backend role-assignment and APIM
delete/purge rights. APIM validates the Search managed identity and uses its own
identity for backend access. No shared keys are enabled. Keep the generated
subscription and regions; quota, policy or capacity failures do not trigger
fallback.

Running the deployment step in a Premium notebook creates a chargeable gateway.
**Each gateway has ongoing capacity charges even when idle. Closing the notebook
is not cleanup.** Gateway creation can take a long time. Other existing demo
resources can also incur charges.

Each Premium notebook records ownership and its exact target in a separate
ignored `env/search-experiment-premium-classic.json` or
`env/search-experiment-premium-v2.json`, including partial-failure targets.
Do not remove the manifest while its resources remain. Reruns resume only
matching ownership-tagged services; they never adopt a pre-existing service
just because its name matches.

If an earlier version of an experiment created a knowledge base, its optional
**Clean Up Previously Created Knowledge Objects** section uses the existing
ownership journal to remove only that knowledge base and source. Run it before
gateway cleanup when needed.

At the end of each Premium notebook, run **Delete Gateway**, **Purge Deleted
Gateway**, then **Verify Gateway Cleanup**. Each reloads its persisted target
independently after a kernel restart or failed experiment. Running delete or purge
executes it immediately, including when using Run All; verification reports
remaining or unverified targets as failures.
Only that experiment-owned Premium service and its new backend assignments are
removed. Recreating it is an explicit deployment step.

Retained for later runs: Standard APIM, GPT-5.4 and its original connection,
Search/indexes, Blob Storage, embeddings and telemetry. Any previously created
embedding API/connection from the removed experiment is also left untouched.
Shared resources can still incur charges; use the existing full
demo destroy journey when finished. Assistant-only validation must additionally
remove resources created solely for that validation, never pre-existing groups.
After testing, rerun [the original connected-model test](./notebooks/03_test.ipynb)
with its normal test-version cleanup to confirm GPT-5.4 remains unaffected.

1. Open setup and run **Step 1**. Switch to **Python (byom01-capability-testing)**
   before running **Step 2** and **Step 3**.
2. Open deployment using that kernel and follow **Deployment Route**.
   For self-deployed resources, skip deployment/configuration/testing and go
   directly to Tools or Direct APIs with their required environment variables.
   Steps 3-6 below apply only to the notebook-deployment route.
   Notebook working directory must be `notebooks/`.
3. Review **Configuration**, then run the remaining steps in order. Deployment
   uses `AZURE_SUBSCRIPTION_ID` if supplied; otherwise it uses the CLI subscription
   selected during setup. The selected subscription's tenant is used for SDK auth.
4. Run **Select Backend Model and Check Quota**, then compile both templates.
   Await **Deploy Bicep** and **Deploy Backend Bicep** completion before running
   **Write env/.env**. Do not run the write step after either deployment fails.
5. Run Configure with the same generated settings. Wait for deployment and
   **Read Registered Connection** to succeed before **Write Gateway Settings**.
6. Run Test once, including **Clean Up Test Resources** and **Check Gateway Evidence**.
   A completed response and matching successful gateway trace are both required.

Default groups are `rg-byom01-uks` (consumer) and `rg-byom01-backend-swc`
(backend). Keep them distinct. Repeating deployment targets the same names;
changing a group name creates another set of resources.

## Generated configuration and verification

[.env.example](./env/.env.example) lists the configuration fields. Notebook
deployment generates `env/.env`; self-deployed users supply the variables listed
in their chosen Tools/Direct API notebook. Real `.env` files remain ignored.

After deployment, check the consumer SKUs, public network settings, and Foundry
child project. In the backend group, verify the second account is in Sweden
Central and its GPT-5.4 deployment has the selected version, GlobalStandard SKU,
and capacity 100. The `FOUNDRY_BACKEND_*` settings identify the provider; the original
Foundry/project settings still identify the consumer. These resources alone do
not route requests through APIM until Configure completes.
Only write environment settings after both deployments succeed.

Local validation and optional live acceptance are described in the
[validation guide](../../specs/005-byom-capability-testing/quickstart.md).

### Connected-model evidence

Configure generates ignored `env/gateway.json` containing both connections'
identifiers/model references, gateway/workspace ID and project context. Do not
edit it manually. Original `connectionId`/`modelReference` remain Responses-based;
`chatConnectionId`/`chatModelReference` identify the separate Chat Completions
connection. Both use the same OpenAI v1 base URL, with no deployment path.
APIM accepts the consuming project's Entra identity and, when explicitly configured,
one additional Entra user, for the configured deployment. It authenticates to the
fixed backend using its own identity and traces the actual validated caller.
No subscription key or backend key is used.

Test creates a unique no-tool prompt agent referencing
`byom01-gateway/<backend-deployment-name>`. The latest ignored
`env/test-evidence.json` records the harmless test output, test marker, Foundry
response ID, APIM request/routing records, verification state, and cleanup state.
APIM reads only the UUID marker for correlation; diagnostics log zero body bytes
and no authorization headers. The outer Foundry response ID is not assumed to
equal a backend response ID. The Test notebook queries Application Insights
`AppTraces`. While its APIM Application Insights logger is removed (see
[Known issues](#known-issues)), that evidence remains pending/unverified.
Search configuration separately enables Azure Monitor `ApiManagementGatewayLogs`;
those logs do not restore the Test notebook's marker-based trace evidence.

For a telemetry delay, reopen Test and run **Load Gateway Settings** and
**Check Gateway Evidence** only. This queries the original marker without paid
inference. Missing or incomplete evidence is pending/unverified, not success.
The agent/conversation remain available for inspection after invocation. Run
**Clean Up Test Resources** when finished, including after a failed or interrupted
invocation, and before creating another test.

### Prompt agent example

Notebooks 06-08 start with `USE_BROWSER_AUTH = True` in **Load Foundry Settings**.
Keep `True` for browser sign-in without Azure CLI; use `False` to reuse `az login`
with the configured subscription. Both use Entra ID and require the appropriate
project permissions; neither falls back automatically. After switching, rerun
the settings cell, then **Sign In to Foundry**, before continuing. That separate
cell requests a token without displaying it, so authentication happens before
agent creation. Browser sign-in must be allowed by the customer's tenant policies;
an existing session may authenticate silently.

[06_prompt_agent.ipynb](./notebooks/06_prompt_agent.ipynb) is a focused prompt-agent
example using `FOUNDRY_PROJECT_ENDPOINT`, `AZURE_SUBSCRIPTION_ID` and
`FOUNDRY_MODEL_NAME` from `env/.env`, without loading gateway configuration.
**Select Foundry Model** accepts the project's deployment name or registered
connected-model reference; Foundry owns any connection and routing. Configure
currently writes the Responses connection reference to `FOUNDRY_MODEL_NAME`;
set it to the desired Foundry model before running notebooks 06-08. Changing the
model requires a new agent version; clean up the previous test first.
It creates no tools or web-search capability, instructs the agent to speak like a
pirate, and asks it to explain Azure AI Foundry. The application still makes one
paid Foundry Responses request. Compatibility with the selected model requires
validation in that project.
Cleanup deletes only this notebook's test conversation and agent version. The
notebook does not create another connection or modify the gateway.

### Environment names after merging main

This demo uses `FOUNDRY_ACCOUNT_NAME`, `FOUNDRY_RESOURCE_ID`, `FOUNDRY_ENDPOINT`
and `FOUNDRY_PROJECT_*` for the consuming account/project, and
`FOUNDRY_BACKEND_*` for the backend. Settings copied from an older checkout must
rename `AZURE_ACCOUNT_NAME` to `FOUNDRY_ACCOUNT_NAME`, `AZURE_AI_RESOURCE_ID` to
`FOUNDRY_RESOURCE_ID`, `AZURE_AI_ENDPOINT` to `FOUNDRY_ENDPOINT`,
`AZURE_AI_PROJECT_*` to `FOUNDRY_PROJECT_*`, and `AZURE_BACKEND_*` to
`FOUNDRY_BACKEND_*`. These are replacements, not fallback aliases. Do not change
values or copy credentials into notebooks. This merge does not edit your private
`env/.env`; see [the current contract](./env/.env.example).

Notebooks 06-08 now select the model using `FOUNDRY_MODEL_NAME`, not
`USE_RESPONSES_UPSTREAM`. For the configured Chat Completions connection, copy
the reference from `FOUNDRY_CHAT_MODEL_NAME` into `FOUNDRY_MODEL_NAME` before
loading settings. Configure's writer resets `FOUNDRY_MODEL_NAME` to the Responses
connection reference, so reselect the model after rerunning it. Supply the new
`FOUNDRY_TRACING_CONNECTION_NAME` for notebook 08, or generate it by rerunning
Configure's deployment/readback/writer with the required permissions. Changing
settings requires reloading the notebook configuration and creating a new agent
version after cleaning up the previous test.

### Tool and toolbox agents

[07_toolbox_agent.ipynb](./notebooks/07_toolbox_agent.ipynb) uploads the ten dummy
town planning documents in `data/brackenford/` to a vector store and builds two
pirate agents on the selected Foundry model: a **tool agent** with file search and code
interpreter attached directly, and a **toolbox agent** with the same tools served
through a Foundry toolbox. Like notebook 06, it reads Foundry settings from
`env/.env` and uses `FOUNDRY_MODEL_NAME` for both agents, without gateway
configuration. Foundry Responses calls stay unchanged. When switching models,
clean up the previous test and rerun from **Load Foundry Settings** through both
agent creation sections before asking questions. Historical results below do
not validate other models or connections.
After defining **First Question** and running **Create Conversations**,
separate **Ask the Tool Agent** and **Ask the Toolbox Agent** cells explicitly
ask that one question, printing their target and using independent conversation
histories. Either example can run first; there is no agent-selection flag.
The later **Optional: More Questions** section holds the other nine questions in
one list, with separate tool-agent and toolbox-agent loops. Skip it for the first
test; each optional loop makes nine additional paid requests.
The separate failure-rate comparison still runs each agent 20 times. Run results: the tool
agent and a no-tool agent failed 0 of 20; the toolbox agent failed 7 of 20 with
intermittent `InternalServerError` (HTTP 500), so the toolbox preview is the
suspected cause, not the gateway or model. The notebook makes paid Responses
requests and deletes its agents, toolbox, vector store and both conversations at the end.

`gateway.bicep` creates the `byom01-tracing` project connection to the demo
Application Insights (managed identity, because local auth is disabled), so agent
runs appear as `invoke_agent`, `execute_tool` and `chat` spans in Application
Insights. See [spec 010](../../specs/010-toolbox-agent/spec.md).

### Foundry Tools examples

[04_foundry_tools.ipynb](./notebooks/04_foundry_tools.ipynb) contains short
**Speech**, **Translator**, **Language**, **Document Intelligence**,
**Content Safety**, and **Content Understanding** examples. Expected outputs are
playable WAV audio, NMT-translated text, a detected ISO language code, extracted
document text, category/severity results, and asynchronous Read output.
Translator explicitly selects the `general` NMT system, and Content Understanding
uses extraction-only `prebuilt-read`, without language/embedding models.
Search, Vision, agents, and LLM calls are not part of this notebook.

Reuse the existing generated account endpoint/name/resource ID/location and
subscription/resource-group settings. No redeployment, project connection
registration, new resources, or gateway route is required. Dedicated service
SDKs use the account's documented service endpoints, not the project API URL;
Translator's global endpoint is authenticated with the account's region and
resource ID. The notebook's opening sections list the setup/configuration needed
for notebook-deployed and self-deployed resources. Reuse the verified demo venv;
there is no further setup when the preceding notebooks and dependencies are complete.

Run **Load Account Settings**, then your chosen examples. Both Read examples
also need **Load the OCR Sample**, which fetches one public Azure sample PDF
into memory. Each service execution incurs usage charges. Speech writes only
`outputs/foundry-tools-speech.wav`; delete that exact file when finished.
No new Azure resources need cleanup.

The five dual-auth examples prefer `FOUNDRY_API_KEY` when configured, otherwise
DefaultAzureCredential, announcing the method without exposing credentials or
retrying another method. A configured key must be a native key for the same
consuming account identified by `FOUNDRY_ENDPOINT` and `FOUNDRY_BASE_URL`, not
an APIM key or a key for another account. Entra needs the applicable Cognitive
Services data-plane permissions on the account (for example **Cognitive Services
User**, and **Cognitive Services Speech User** for Speech); project access alone
does not grant these. The notebook does not grant roles.

**Document Intelligence is key-only on this multi-service route.** Configure
`FOUNDRY_API_KEY` with the account's native key to run `prebuilt-read`.
**If key authentication is disabled on your account, you cannot run this example,
even with a key configured.** This includes this demo's key-disabled deployment.
Run the other examples independently.
Keys are never printed or persisted by the example.

See the [tools verification record](../../specs/008-byom-foundry-tools/tasks.md)
for recorded checks and live acceptance status.

### Direct model API examples

[05_direct_api.ipynb](./notebooks/05_direct_api.ipynb) contains independent **APIM via
SDK**, **APIM via HTTPS**, **Foundry via OpenAI SDK**, **Foundry via HTTPS**, and
**Foundry via Azure AI Projects SDK** poem examples.
Each makes one pure Responses model request, with no agent or conversation lifecycle.
Run the chosen endpoint's settings/authentication cells, then its request example.
Each request is paid. No Azure resources are created, and Responses retention
follows the endpoint's existing policy.

**Settings and authentication**

The notebook lists required, optional, and example-specific variables.
Notebook deployment generates endpoint/model/scope settings; self-deployed users
supply equivalent values in `env/.env`. Use the complete OpenAI v1 base URL
ending in `/openai/v1/`, not `/responses`, and an accepted model reference.

Keep API keys empty for this demo's Entra-only deployment. External endpoints
can use a supported endpoint-specific key or DefaultAzureCredential with the
correct token scope. Foundry v1 uses `https://ai.azure.com/.default`; this demo's
APIM route uses `https://cognitiveservices.azure.com/.default`. Optional key-header
settings support endpoints requiring headers such as `api-key` or
`Ocp-Apim-Subscription-Key`. An APIM key does not bypass an independent JWT policy.
Each request announces the selected method without printing credentials and
does not retry another method on failure.

The Azure AI Projects SDK example additionally needs `FOUNDRY_PROJECT_ENDPOINT`
without `/openai/v1/` and Entra project access, even when inference uses a key.
All selected endpoints must support the notebook's protocol and authorize the
supplied identity/key and model. Configure writes `FOUNDRY_MODEL_NAME` for the
Responses notebook and retains `FOUNDRY_CHAT_MODEL_NAME` for the separate
Chat Completions connection, preserving shared endpoint/authentication settings.
Notebook 05b uses `APIM_BASE_URL`, `APIM_MODEL_NAME` and APIM authentication
settings only; it does not consume either Foundry model-reference variable.

**Direct APIM user access**

Before running Configure, set `APIM_ALLOWED_USER_OBJECT_ID` to your user object ID
in the deployment tenant. Obtain it with
`az ad signed-in-user show --query id -o tsv`, confirming the tenant first.
Configure applies the user allowlist while retaining the project identity's access.
An empty value permits project and Search managed-identity calls, not direct user calls.
DefaultAzureCredential must select the authorized identity; environment or
service-principal credentials may select a different caller.

Deployment's **Write env/.env** updates generated deployment values while
preserving unrelated settings, keys and comments, including
`APIM_ALLOWED_USER_OBJECT_ID`. Rerun Configure after deployment settings change.
Configure's **Write Gateway Settings** updates generated endpoint, model, scope,
workspace and tracing-connection fields while preserving keys and unrelated settings.

**Verification**

Recorded user-run outputs verify all five examples with Entra, including the
consuming Foundry project. API-key authentication and other endpoint/model
combinations are not established by those runs. The
[direct API verification record](../../specs/007-byom-direct-api/tasks.md)
retains the detailed evidence. Direct model responses do not replace the
connected-model test's gateway telemetry verification.

## Known issues

- **APIM Application Insights logger removed.** Creating the logger with
  `identityClientId: 'SystemAssigned'` currently fails with "System-Assigned Managed
  Identity is required" even though the identity is enabled (a platform issue also
  reported on Microsoft Q&A). The logger and API diagnostic are removed from
  [gateway.bicep](./infra/gateway.bicep) until this is resolved, so the Test
  notebook's `AppTraces`-based gateway evidence stays pending. This does not
  disable all APIM telemetry: notebook 11's Search configuration enables
  resource-specific `ApiManagementGatewayLogs` through a separate Azure Monitor
  logger/diagnostic path, including the existing chat API. Foundry agent tracing
  to Application Insights is also separate and remains configured.
- **Toolbox agent 500s.** The toolbox path in notebook 07 fails intermittently;
  use the tool agent for reliable results.

## Cleanup

The Test notebook's **Clean Up Test Resources** cell deletes only its own conversation
and agent version. Invocation does not automatically delete them; run cleanup even
on inference failure. It retains the connection and gateway. For assistant-run
validation against pre-existing resources, record which configuration resources
and assignments were newly created and remove only those; never delete existing
groups as validation cleanup.

**Destructive:** the standard destroy notebook ships with its confirmation flags
enabled. Review the resource group and listed resources before running deletion.
Do not run all cells blindly.

First, select the subscription recorded in the generated environment file in a
terminal:

```powershell
az account set --subscription "<saved-subscription-id>"
```

### Delete the backend

Use [X_destroy_backend.ipynb](./notebooks/X_destroy_backend.ipynb) to review the
exact subscription, group, account and group contents. Set its separate deletion
and purge confirmations only after reviewing the targets. Deletion removes the
whole backend group and everything in it; purge is permanent. The notebook can
also purge the exact backend account after the group was already deleted.
When deployment failed before settings were generated, enter the actual backend
subscription, group, location and account name in **Select Backend Targets**;
read those values from the deployment output or Azure portal, not guesses.
The consumer group remains separate. Neither deleting nor recreating the backend
guarantees that a concurrent deployment conflict is resolved.

### Delete the consumer

Restart the kernel and explicitly target the consumer before **Step 1**:

```python
import os
from dotenv import dotenv_values

settings = dotenv_values("../env/.env")
os.environ["AZURE_RESOURCE_GROUP"] = settings["AZURE_RESOURCE_GROUP"]
os.environ["FOUNDRY_ENDPOINT"] = settings["FOUNDRY_ENDPOINT"]
```

Its **Step 1** loads the generated
environment; ensure the loaded resource group and `FOUNDRY_ENDPOINT` belong to
this demo, not inherited values from another demo. Run its review, deletion,
Foundry purge, and resource-group removal steps.
The consumer group contains Application Insights and Log Analytics
resources; deleting that group also removes them and the project connection.
The backend inference assignment is scoped to the backend account and is removed
with that account. For validation-only cleanup without deleting the backend, target
the exact assignment ID recorded in the generated gateway settings.

The destroy notebook does **not** purge APIM. After it finishes, run this
separate command using `AZURE_SUBSCRIPTION_ID`, `AZURE_LOCATION`, and
`AZURE_APIM_NAME` saved in the environment file:

```powershell
az apim deletedservice purge --subscription "<saved-subscription-id>" --location "<saved-location>" --service-name "<saved-apim-name>"
```

APIM's name is reserved for 48 hours after soft deletion unless purged. Confirm
that this demo's resource group and Foundry/APIM soft-deleted records are gone;
the notebook's Cognitive Services verification alone does not verify APIM.

### Cleanup after a partial deployment

If backend deployment failed before settings were written, use
[X_destroy_backend.ipynb](./notebooks/X_destroy_backend.ipynb) with the actual
subscription, `BACKEND_RESOURCE_GROUP`, `BACKEND_LOCATION`, and backend account
name from the deployment configuration/output or Azure portal. Handle the
consumer group separately; never purge an account without identifying it.

If the resource group was not created, there is nothing to delete. Otherwise,
select the exact deployment subscription as above and list that group's
resources before deleting anything:

```powershell
az resource list --subscription "<deployment-subscription-id>" --resource-group "<deployment-resource-group>" --output table
```

Record the actual Foundry and APIM names and locations from that group. With no
generated environment file, explicitly set the following in the destroy
notebook's kernel before running **Step 1** (do not save them in the notebook):

```python
import os
os.environ["AZURE_RESOURCE_GROUP"] = "<deployment-resource-group>"
os.environ["FOUNDRY_ENDPOINT"] = "https://<actual-foundry-account-name>.services.ai.azure.com/"
```

Then use the normal cleanup flow and the targeted APIM purge command. If no
Foundry account was created, skip **Step 4 - Purge soft-deleted AI resources**;
never run it without a target endpoint. If no APIM service was created, there is
no APIM service to purge. These are manual recovery instructions, not fallback
branches in the deployment notebook.
