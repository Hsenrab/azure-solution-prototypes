# Tasks: Index and MCP knowledge base

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

- [X] T012 Grant the existing operator Search Index Data Contributor in
  `demos/byom01-capability-testing/infra/search-foundation.bicep` and document
  same-scope role assignment conflicts.
- [X] T013 Build the template offline and check the role scope, identity and
  deterministic assignment name; do not deploy or delete live assignments.

- [X] T008 Create `demos/byom01-capability-testing/notebooks/14b_create_support_index.ipynb`
  with a text-only semantic index and distinct fictional transport-desk data.
- [X] T009 Update `demos/byom01-capability-testing/notebooks/15_search_mcp_knowledge.ipynb`
  to attach both indexes, check both source references and clean up its sources
  without deleting either index; preserve outputs.
- [X] T010 Update `demos/byom01-capability-testing/README.md` and `metadata.json`.
- [X] T011 Validate notebook syntax and mocked index, minimal retrieval and owned
  cleanup offline; no Azure operations during authoring.

- [X] T005 Adapt `demos/byom01-capability-testing/notebooks/15_search_mcp_knowledge.ipynb`
  to an index-only model-free knowledge base with minimal retrieval; retain
  optional journaled cleanup for the old index/MCP resources.
- [X] T006 Update `demos/byom01-capability-testing/README.md` and `metadata.json`
  for index-only minimal retrieval.
- [X] T007 Validate notebook syntax, model-free request and both owned cleanup
  flows offline; do not run Azure operations.

The tasks below record the superseded combined-source scope.

- [X] T001 Adapt the credential and owned Search request cells from
  `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb` and
  `experiment_search_without_apim.ipynb` into
  `demos/byom01-capability-testing/notebooks/15_search_mcp_knowledge.ipynb`,
  adding the MCP source, low-reasoning query and targeted cleanup.
- [X] T002 Update `demos/byom01-capability-testing/README.md` and `metadata.json`
  with prerequisites, model and potential APIM use, and live-unverified status.

## Validation

- [X] T003 Validate notebook JSON, Python syntax, request/response behavior and
  ownership cleanup offline; check documentation metadata and diff whitespace.
- [ ] T004 (Superseded) Run the paid live notebook journey only with separate Azure approval;
  verify references from both sources and cleanup of owned objects.
