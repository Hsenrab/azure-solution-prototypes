# Feature Specification: Index-only knowledge base

**Feature directory**: `specs/020-index-mcp-knowledge`

**Created**: 2026-12-09

**Status**: Approved

**Approved access fix:** Grant the existing notebook operator Search Index Data
Contributor on the Search service in the foundation template, retaining the
reader role. Document the one-time conflict with a separately created
same-scope assignment. Validate offline; do not deploy or remove roles.

**Approved two-index extension:** Notebook 14b creates a small, text-only index
of fictional transport-desk records related to Getting There. Notebook 15 adds
it as a second knowledge source and demonstrates minimal, extractive retrieval
from both. No chat model or embeddings are required for the new index; the
existing index may use its APIM-backed vectorizer. Preserve saved outputs and
do not perform live operations during implementation.

**Approved revision**: Use only notebook 13's index and minimal retrieval without
a chat model. Do not query the MCP tool. Preserve optional cleanup of objects
created by the previous version; no live Azure operations during authoring.

**Input**: Query notebook 13's index using minimal reasoning and no chat model.

## Problem and hypothesis

An engineer can retrieve indexed education-support content through a model-free
knowledge base using minimal reasoning and extractive output.

## User journey

After running notebook 13, create an index knowledge source and model-free
knowledge base, query for rural transport support, and inspect activity and
references. Clean up only objects created by this notebook.

### Observable acceptance

- [ ] Retrieval returns a reference linked to the index source and no model
  planning activity.
- [ ] Cleanup removes only notebook-owned knowledge objects and leaves the index.

## Scope and constraints

### In scope

- A self-contained notebook using the existing index and `minimal` retrieval.
- Related demo documentation, metadata and proportional offline checks.

### Out of scope

- MCP retrieval, live infrastructure deployment, reindexing, new models, unrelated resources and
  live Azure operations during authoring.

### Compatibility boundaries

- Preserve the generated environment handoff, existing network and identity
  settings, and optional cleanup for earlier owned MCP objects.
- The index's vectorizer can still use shared APIM for query embeddings.

## Existing context

- `demos/byom01-capability-testing/notebooks/13_search_enrichment.ipynb` creates
  the enriched index, its semantic configuration and APIM-backed vectorizer.
- `demos/byom01-capability-testing/notebooks/experiment_search_without_apim.ipynb`
  demonstrates minimal retrieval, Search requests and owned-object cleanup.

## Assumptions

- The existing index is populated and semantic ranker is enabled.
