# Implementation Plan: Two-index knowledge base

**Date**: 2026-12-09 | **Spec**: [spec.md](./spec.md)

## Summary

**Approved access fix:** Adapt `infra/search-foundation.bicep` to add the Search
Index Data Contributor role for its existing operator at Search-service scope,
retaining the reader role and Entra authentication. Document that separately
created same-scope assignments can conflict with the deterministic Bicep name.
Build the template offline; do not deploy or delete any live role assignment.

**Approved extension:** Create `14b_create_support_index.ipynb` with an
SDK-created, fixed-name text index, semantic configuration and a few inline
fictional directory records. Fail if that index already exists, rather than
overwrite it. Adapt notebook 15's existing owned Search-source pattern to add
the second index, preserve its journals and saved outputs, and check references
from both sources using minimal retrieval. Update demo docs and metadata.
Validate offline only; an engineer can run the paid live journey separately.

Notebook 15 uses a semantic intent, minimal reasoning and extractive output,
without a configured model. It requires a reference from each index and no
model-planning activity, while retaining optional cleanup for the earlier
index/MCP objects.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` | Populated index and APIM-backed vectorizer | reuse unchanged | No indexing or index modification |
| `demos/byom01-capability-testing/notebooks/experiment_search_without_apim.ipynb` | Minimal retrieval and owned Search cleanup | adapt | Reuse semantic intent, source reference checks and ownership protections |
| `demos/byom01-capability-testing/notebooks/15_search_mcp_knowledge.ipynb` | Previous index/MCP knowledge-base journey | adapt | Remove MCP and model from the new journey; retain old-object cleanup |
| `demos/byom01-capability-testing/README.md`, `metadata.json` | Demo journey and evidence | adapt | Describe two-index minimal retrieval and unverified live status |

## Technical decisions and constraints

- **Infrastructure**: Search and notebook 13's index are prerequisites; the
  foundation template also assigns operator access for document uploads.
- **Identity/network**: preserve Entra authentication and existing settings.
- **Deployment**: no live Azure operation is authorized during implementation.
- **Environment**: reuse generated `.env`; canonical setup and destroy unchanged.
- **Costs**: semantic ranking and query embeddings can incur charges. The index's
  vectorizer may use shared APIM; no chat model is configured.
- **Constitution**: preserve existing notebook outputs and CI hygiene.

## Changed files and validation

Add notebook 14b and update notebook 15, README and metadata. Check notebook JSON
and Python syntax, index creation and upload, the model-free request and owned
cleanup offline. Live retrieval and cleanup require separate approval and remain
unverified.

## Deferred artifacts

None.
