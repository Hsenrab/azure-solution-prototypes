# Feature Specification: Search planning experiments

**Feature directory**: `specs/019-search-planning-experiments`
**Created**: 2026-12-04
**Status**: Approved
**Input**: Extend the existing experiment notebooks to try knowledge-base planning before notebook 15.

## Problem and hypothesis

**Approved minimal-retrieval comparison:** Add a model-free minimal retrieval
request to the existing direct and Premium v2 knowledge-base notebooks. Use
the same question and source without changing their model-planned calls or
cleanup. Require source references and no model-planning activity. Premium
classic remains unchanged; no live operations during authoring.

**Approved direct-model comparison:** Copy the Premium v2 knowledge-source,
knowledge-base, retrieval and cleanup journey into the direct Foundry notebook,
using the same index and question but the existing backend model directly.
Success requires model-planning activity and a reference from that source.
Keep its ownership journal separate, preserve existing resources and outputs,
and do not perform live Azure operations during authoring.

**Approved inline change:** Make the knowledge-base creation, retrieval and
cleanup steps visible in notebook cells. Remove the `search_planning.py`
dependency from all three experiments while preserving ownership journals,
legacy cleanup and existing data. No live operations during authoring.

**Approved knowledge-base extension:** In the Premium v2 notebook only, create
a knowledge source from notebook 13's populated index and a knowledge base
configured for the experiment's APIM chat endpoint. Run one low-effort
retrieval that checks for model-planning activity and source references.
Preserve the index, historical results and targeted cleanup. Do not execute live
Azure operations during authoring.

**Approved APIM change:** Both experiment-owned Premium chat routes validate
the knowledge-base application's ID as audience and continue restricting
callers to the Search identity. Embeddings and backend authentication are
unchanged. Set the application to v2 access tokens; no knowledge-base creation
or live operations are included. Previous scope statements below are historical.

**Approved identity addition:** Provide a standalone Bicep template for a
single-tenant Entra application registration and its service principal, with
the application ID as output for a future knowledge-base audience. Do not
modify APIM, create a knowledge base, or deploy live resources. The current
gateway audience still requires a separate change before it can accept this ID.

**Approved scope change (2026-12-08):** The standalone experiments now prepare
endpoints only: the direct notebook displays Foundry endpoints, while each
Premium notebook deploys its own APIM with embeddings and Chat Completions
routes. Remove document upload, indexing, search and knowledge-base tests.
Retain ownership-based gateway cleanup and optional cleanup for knowledge
objects created by the earlier experiment. Do not overwrite saved results or
delete live resources during authoring.

The APIM chat route uses Search managed identity with the Cognitive Services
audience, matching enrichment, not the custom-audience compatible knowledge-base
contract. It has not been live-validated for inference. Premium classic remains
outside the documented Search/APIM tier boundary.

**Hypothesis:** The two Premium templates can create separate embeddings and
Chat Completions routes using the existing Search and APIM identities.
Endpoint creation alone does not establish successful inference.

Embedding-route success does not establish that a knowledge base can call a
planning model through APIM. The same enriched index and question can distinguish
native model planning from compatible planning through Premium classic and
Premium v2, with configuration, retrieval and gateway evidence recorded separately.

## User journey

After notebook 13 populates its enriched index, run the planning sections of the
existing direct, Premium classic and Premium v2 experiments. Premium planning
uses only that experiment's owned gateway, a tenant application's GUID audience,
Search's managed identity and the existing backend GPT-5.4 deployment. Inspect
planning activity and retrieved references, then remove the experiment's knowledge
base/source before the existing gateway cleanup.

### Observable acceptance

- [ ] Each route has separate fresh configuration/retrieval/evidence outcomes.
- [ ] Success requires low-effort modelQueryPlanning activity and index references,
  not merely successful object creation. Premium success additionally requires
  sanitized logs for its exact planning operation/backend during retrieval.
- [ ] Failure details remain visible; failures do not imply another route failed.
- [ ] Existing embedding experiments and the shared gateway policy are unchanged.
- [ ] Cleanup removes and verifies only owned knowledge objects; the populated
  enriched index, shared infrastructure and tenant application remain.

## Scope and constraints

### In scope

- Native control and isolated Premium planning probes using index 13.
- Bicep-defined experiment Chat Completions endpoint, custom-audience validation,
  Search principal restriction, model injection and no-payload diagnostics.
- Shared Search ranker enablement on the free tier and native model RBAC in
  existing infrastructure sources.
- Existing SDK/credentials, explicit subscriptions, persisted nonsecret ownership,
  updated docs/metadata, offline validation and separately gated live acceptance.

### Out of scope

- Notebook 15, MCP integration, shared Standard gateway changes, new models,
  tenant application provisioning, key authentication or live Azure operations.

### Compatibility boundaries

Preserve key-disabled backend/storage, existing embedding routes/results,
canonical setup/destroy notebooks and unrelated uncommitted metadata. Premium
classic is unsupported for this flow; Premium v2 is supported but live-unverified.

## Existing context

- `demos/byom01-capability-testing/notebooks/experiment_search_*.ipynb`:
  independent routes with persisted gateway ownership and cleanup.
- `demos/byom01-capability-testing/infra/search-embedding-api.bicep`:
  Search-only identity validation and no-payload gateway diagnostics.
- `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb`:
  populated enriched index and education-semantic configuration.
- `demos/byom01-capability-testing/app/search_experiments.py`:
  shared stage outcomes and failure representation.

## Assumptions

A tenant administrator supplies an existing single-tenant application/service
principal configured to issue tokens to Search's identity. No tenant permissions
or application creation are assumed. All live acceptance remains unrun.
