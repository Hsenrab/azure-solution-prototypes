# Tasks: Search planning experiments

**Inputs**: [spec.md](./spec.md), [plan.md](./plan.md)

## Tasks

**Approved minimal-retrieval comparison:** Run without model planning using
the existing direct and Premium v2 knowledge bases.

- [X] T021 Add identical minimal semantic-intent retrieval cells to
  `demos/byom01-capability-testing/notebooks/experiment_search_without_apim.ipynb`
  and `experiment_search_premium_v2.ipynb`, preserving existing cells and outputs.
- [X] T022 Update `demos/byom01-capability-testing/README.md` and `metadata.json`
  to describe the comparison and live-unverified status.
- [X] T023 Check notebook syntax, cell parity and mocked minimal request/results
  offline. Live retrieval remains separately gated.

**Approved direct-model comparison:** Reuse the Premium v2 knowledge-base
journey with the existing backend model, without APIM or live operations.

- [X] T018 Copy the source/base/retrieval/cleanup cells from
  `demos/byom01-capability-testing/notebooks/experiment_search_premium_v2.ipynb`
  to `demos/byom01-capability-testing/notebooks/experiment_search_without_apim.ipynb`,
  adapting only native model parameters, settings and the ownership journal.
- [X] T019 Update `demos/byom01-capability-testing/README.md` and `metadata.json`
  for the direct comparison and its prerequisites.
- [X] T020 Check notebook syntax, copied retrieval parity, native model payload
  and ownership cleanup offline. Live retrieval and cleanup remain unverified
  until separately authorized.

**Approved replacement scope (2026-12-08):** T001-T006 below record the previous
planning experiment, not the current implementation requirements.

- [X] T007 Simplify the three experiment notebooks to direct endpoint display or
  owned Premium gateway deployment; preserve existing manifests and targeted
  cleanup without overwriting prior results.
- [X] T008 Deploy embeddings and Chat Completions routes together through the
  existing gateway Bicep using the enrichment identity/audience; update docs and
  metadata.
- [X] T009 Validate Bicep, notebook syntax, endpoint shapes and authentication
  offline. Do not run deployment, inference or cleanup against Azure.

**Approved identity addition:** Standalone application registration only; no
gateway or knowledge-base changes and no live Azure operations.

- [X] T010 Add Graph Bicep for a tenant application and its service principal,
  output the application ID and document deployment permissions and cleanup.
- [X] T011 Compile the identity template offline. Live deployment, token
  issuance and cleanup remain unverified.

**Approved APIM change:** Both Premium experiment chat endpoints accept the
registration's audience; embeddings and backend authentication stay unchanged.

- [X] T012 Wire the application ID through the shared gateway and chat policy,
  request v2 tokens, and update both notebooks and documentation.
- [X] T013 Compile and check the Bicep and notebook changes offline. Do not
  deploy or test a live knowledge-base connection.

**Approved knowledge-base extension:** Premium v2 only; reuse the existing
enriched index and test retrieval without live operations during authoring.

- [X] T014 Add knowledge source/base creation, retrieval and targeted cleanup;
  adapt the shared helper to propagate failures and update documentation.
- [X] T015 Check request bodies, error propagation, notebook syntax and
  ownership cleanup offline. Live creation and retrieval remain unverified.

**Approved inline change:** Make the knowledge-base journey visible in notebook
cells and preserve legacy cleanup.

- [X] T016 Inline the three notebooks' planning-helper calls and remove the
  unused helper; preserve ownership journals and related documentation.
- [X] T017 Validate notebook syntax and mocked creation, retrieval and
  ownership-protected cleanup offline. Do not execute live Azure operations.

- [ ] T001 Adapt `demos/byom01-capability-testing/infra/main.bicep` and `search-foundation.bicep` for free semantic ranker and shared native planning RBAC; add `search-planning-api.bicep` and `search-planning-policy.xml` from the existing embedding API/policy patterns without changing the shared gateway.
- [ ] T002 Add `demos/byom01-capability-testing/app/search_planning.py` with authenticated preview requests, route-isolated owned objects, separate configuration/retrieval/evidence outcomes and restart-safe targeted cleanup.
- [ ] T003 Extend `demos/byom01-capability-testing/notebooks/experiment_search_without_apim.ipynb`, `experiment_search_premium_classic.ipynb` and `experiment_search_premium_v2.ipynb` with independent planning sections and cleanup before gateway deletion, reusing current settings/deployment patterns.
- [ ] T004 Update `demos/byom01-capability-testing/README.md`, `metadata.json` and `env/.env.example` with the tenant-app prerequisite, costs, native/shared prerequisites, unsupported classic boundary and unverified live status.

T001 and T002 are independent. T003 requires both; T004 follows T003.

## Validation

- [ ] T005 Compile changed Bicep, validate notebook/helper syntax and metadata, exercise actual preview payloads/failure recording/ownership/cleanup with mocked requests, and run `git diff --check`. No live operations or output stripping.
- [ ] T006 With separate live-Azure approval, run the three planning probes and verify planning activity, retrieved references, Premium operation/backend logs and targeted cleanup, then existing Premium delete/purge/verification. Preserve shared resources and report anything remaining.
