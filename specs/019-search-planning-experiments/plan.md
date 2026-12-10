# Implementation Plan: Search planning experiments

**Date**: 2026-12-04 | **Spec**: [spec.md](./spec.md)

## Summary

**Approved minimal-retrieval comparison:** Reuse the existing direct and
Premium v2 knowledge bases and Search SDK request pattern. Add identical cells
before their model-planned calls, overriding the request to `minimal` with a
semantic intent and extractive output. Verify the source reference and absence
of model planning; do not modify the stored model, infrastructure, existing
outputs or cleanup. Update demo docs/metadata; validate both cells offline.
The [reasoning-effort contract](https://learn.microsoft.com/en-us/azure/search/agentic-retrieval-how-to-set-retrieval-reasoning-effort)
rejects messages for ordinary minimal retrieval and bypasses model planning.
No live Azure operations are authorized for implementation.

**Approved direct-model comparison:** Copy the source, retrieval and owned
cleanup cells from `experiment_search_premium_v2.ipynb` into
`experiment_search_without_apim.ipynb`. Adapt the model binding to native
`azureOpenAI` with the generated backend endpoint and deployment; use a distinct
ownership journal. Reuse `infra/search-foundation.bicep` and
`infra/backend-access.bicep` unchanged: they define Search's managed-identity
backend inference grant. The existing grant must have been deployed. Preserve
the index, legacy cleanup, generated settings, identity/network constraints,
and existing results. Update README and metadata; validate copied notebook
cells offline. Live retrieval and cleanup require separate approval.

The [native model contract](https://learn.microsoft.com/en-us/rest/api/searchservice/knowledge-bases/create-or-update?view=rest-searchservice-2026-11-01-preview)
uses `resourceUri`, `deploymentId` and `modelName`; omit the API key for managed
identity. No shared or new Bicep is needed because the required grant is already
defined. This preserves the constitution's infrastructure-first approach.

**Approved inline change:** Adapt all three experiment notebooks: put Premium
v2 knowledge-source, knowledge-base, retrieval and cleanup requests directly
in cells; inline application-ID validation and each notebook's legacy cleanup.
Reuse journal formats and ownership/ETag protections. Remove the obsolete
planning helper after its call sites are replaced. Keep Bicep, existing
resources, saved outputs and canonical setup/destroy flows unchanged. Validate
syntax and mocked request/cleanup behavior offline; no live Azure operations.

**Approved knowledge-base extension:** Reuse `app/search_planning.py` and the
Premium v2 gateway outputs; adapt the helper so failures propagate and a
retrieval requires model planning plus source references. Add create, retrieve
and targeted cleanup sections to the Premium v2 notebook using a separate
ignored ownership journal. Reuse notebook 13's index and semantic
configuration, and leave the direct and classic notebooks unchanged. Update
demo documentation and validate offline; no live Azure operations are
authorized.

**Approved APIM change:** Adapt `infra/search-embedding-gateway.bicep`,
`search-planning-api.bicep` and its policy for the supplied application ID;
adapt the standalone identity template to request v2 tokens. Both Premium
notebooks pass the ID and preserve ownership/cleanup; the existing embedding
module, shared gateway and backend managed identity are unchanged. Update the
environment contract and README. Compile both Bicep entry points and validate
notebook syntax and policy wiring offline; live deployment and inference remain
unverified.

**Approved identity addition:** Add a standalone Graph Bicep template and local
extension configuration under `demos/byom01-capability-testing/infra/knowledge-base-identity/`.
Reuse the existing endpoint and notebook flows unchanged; document tenant
permissions and separate identity cleanup. Validate compilation offline and do
not create Azure or Entra resources. The prior plan below remains historical.

**Approved replacement scope (2026-12-08):** Adapt the three existing notebooks:
display direct endpoint URLs without APIM, and deploy separate Premium classic
and Premium v2 gateways with embedding and chat routes. Reuse the existing
embedding module and adapt the experiment-owned chat module to the existing
enrichment audience and Search principal. Retain the existing backend managed
identity grant, ownership manifests and cleanup, including optional legacy
knowledge-object cleanup. Do not rerun or overwrite historical experiment data.
The user explicitly chose enrichment authentication; it is not the documented
compatible knowledge-base authentication.

Validate the gateway Bicep, notebook structure and Python syntax, module
dependencies, authentication and both output URL shapes offline. No live Azure
deployment, inference or cleanup is authorized. Canonical setup/destroy and the
generated environment handoff remain unchanged.

Compare one native planning connection with two isolated compatible connections,
using the same enriched index and question. Keep embedding results independent.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision (reuse unchanged, adapt, do not reuse, or new) | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/experiment_search_*.ipynb` | Existing isolated embedding journeys and owned cleanup | adapt | Insert optional planning sections before Review Results and cleanup before gateway deletion |
| `demos/byom01-capability-testing/infra/search-embedding-api.bicep` | OID validation, backend MI and sanitized diagnostics | adapt | New planning module/policy only on owned experiment gateways; existing embedding API unchanged |
| `demos/byom01-capability-testing/app/search_experiments.py` | Failure and timestamp helpers | reuse unchanged | Use the same evidence conventions |
| `demos/byom01-capability-testing/infra/main.bicep`, `infra/search-foundation.bicep` | Shared Search and model access | adapt | Free semantic ranker and Search MI backend inference grant |
| `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` | Original chunk text and semantic configuration | reuse unchanged | Do not reindex, modify or delete its index |
| `demos/byom01-capability-testing/app/search_planning.py` | Repeated new three-route behavior | new | Small demo-local helper for preview requests, evidence and owned cleanup |

Reuse [the authoring workflow](../../.github/skills/azure-demo-authoring/references/workflow.md).
No app scaffold, new dependencies or separate supporting artifacts.

## Technical decisions and constraints

- **Demo location**: `demos/byom01-capability-testing/`.
- **Infrastructure first**: new `infra/search-planning-api.bicep` and policy
  consume an existing experiment-owned gateway; notebook validates saved/live
  ownership before deployment. Model injection and auth belong in the policy.
- **Identity/network**: Entra only, same tenant and Search OID, custom bare
  application GUID audience, backend APIM MI, existing public authenticated
  endpoints. Tenant application/service principal is an external prerequisite;
  no Graph operations or key enablement.
- **Deployment**: explicit subscription/group from settings; shared native
  inference grant remains part of foundation, not Premium cleanup.
- **Environment**: existing generated settings; external nonsecret
  SEARCH_PLANNING_APP_ID can be supplied in the process environment or .env.
  Keep the canonical notebooks unchanged. Shared service semanticSearch is free;
  quota exhaustion is an explicit failure, not an automatic paid upgrade.
- **SDK**: installed Search SDK has no OpenAI-compatible model class.
  Use its authenticated send_request with azure.core REST request objects for
  the documented 2026-11-01-preview contract. No package upgrade required.
- **Lifecycle**: persist route-specific random object names and owner markers
  before creation; refuse to overwrite/delete differently owned objects and
  verify absence. Never delete the shared enriched index or tenant application.
- **Constitution check**: minimal self-contained extension, Bicep-first,
  preserved notebook outputs/quality gates, no live operations, no fallback
  authentication and no catch-only remediation.

## Changed files and validation

| Path | Necessary change | Observable hypothesis check / existing gate |
|---|---|---|
| `demos/byom01-capability-testing/infra/search-planning-api.bicep`, `search-planning-policy.xml` | Owned planning endpoint and diagnostics | Bicep compile, XML parse and policy placeholder/auth/model checks |
| `demos/byom01-capability-testing/infra/main.bicep`, `search-foundation.bicep` | Ranker/RBAC prerequisites | Bicep compile |
| `demos/byom01-capability-testing/app/search_planning.py` | Preview configure/retrieve/evidence/cleanup | Focused mocked request/failure/ownership checks and syntax |
| `demos/byom01-capability-testing/notebooks/experiment_search_*.ipynb` | Runnable probes and cleanup | Notebook structure/syntax and stage-order checks |
| `demos/byom01-capability-testing/README.md`, `metadata.json`, `env/.env.example` | Prerequisites, scope, limits and unverified status | JSON and diff whitespace checks |

Live journey, only with separate approval: update foundation, run 13, supply the
tenant-app prerequisite, deploy each Premium gateway through its existing notebook,
then run planning configure/retrieve/evidence sections. Require planning activity,
source references and Premium operation/backend logs. Run knowledge-object
cleanup, then gateway delete/purge/verification. Preserve baseline evidence.
Offline mocks do not establish token issuance, tier compatibility or live cleanup.

Sources: [compatible model contract](https://learn.microsoft.com/en-us/azure/search/agentic-retrieval-how-to-create-knowledge-base#connect-through-azure-api-management-preview),
[APIM support boundary](https://learn.microsoft.com/en-us/azure/search/search-how-to-configure-azure-openai-api-management),
[retrieval verification](https://learn.microsoft.com/en-us/azure/search/agentic-retrieval-how-to-create-knowledge-base#verify-the-retrieval-model-connection).

## Deferred artifacts

None.
