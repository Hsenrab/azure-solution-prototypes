# Feature Specification: Connected model evaluation

**Feature directory**: `specs/015-connected-model-evaluation`

**Created**: 2026-12-01

**Status**: Approved; one-off evaluation scored, recurring evaluation unverified

**Input**: Test the simplest built-in Foundry evaluation with the existing connected model, in a notebook like the agent examples.

## Problem and hypothesis

An engineer needs to know whether a Foundry built-in evaluator can use the existing APIM connected model as its judge.

**Hypothesis**: Foundry's built-in coherence evaluator can score one question and answer using the existing Chat Completions connected model as its judge.

## User journey

After setup and Configure, the engineer opens the evaluation notebook, submits one inline example to a Foundry cloud evaluation, retrieves its result, and cleans up the evaluation.

### Observable acceptance

- [ ] A completed evaluation returns one coherence score using `chatModelReference` as the configured judge. A failed run or a missing score does not prove the hypothesis.
- [ ] Gateway evidence, when available, separately confirms the model request reached APIM; a configured URL alone is not evidence.
- [ ] The evaluation is removed without deleting the project, connection, model, or gateway.

## Recurring trace evaluation extension

**Hypothesis**: A scheduled Foundry trace evaluation can use the same connected
Chat Completions model as its coherence judge.

Create a separate rule for `byom01-pirate-tool-agent`, scheduled weekly on Monday
at 09:00 UTC, with at most 10 recent traces per run. Inspect provisioning and
scheduled results, and provide separate cleanup for the rule and its evaluation.
The rule remains enabled until explicitly removed and can incur recurring charges.
Creating a rule alone does not establish that a scheduled evaluation scored a trace.

The one-off evaluation completed with a coherence score of 4/5 and the connected
model configured as judge. APIM request evidence and one-off cleanup have not
been confirmed. The recurring path and its connected-model judge remain unverified.

## Scope and constraints

### Approved teaching examples extension (2026-12-07)

Add an optional section before notebook cleanup that evaluates 10 additional
prewritten question/answer pairs: five clear answers and five intentionally
contradictory or disorganized answers. Reuse the existing evaluation and connected
judge. Display each input, its teaching expectation, the actual coherence score
and evaluator pass/fail, and returned evaluator details. Explain that coherence
is not factual accuracy and that intended failures are not guaranteed.

Acceptance: one additional run submits all 10 pairs and displays 10 scored
results plus a pass/fail summary and report link. Missing scores or failed runs
remain errors. Cleanup still deletes the notebook-owned evaluation. Only offline
validation is authorized for this extension; do not infer live acceptance.

### In scope

- A small notebook with one inline query/response and one built-in coherence evaluator.
- Reuse generated gateway settings and the project client; document prerequisites, paid use, results, and cleanup.
- Update demo README, metadata, and the Azure AI Projects minimum if needed.

### Out of scope

- Creating another agent, model, gateway, dataset service, custom evaluator, or fallback.
- Live Azure operations beyond the explicitly approved recurring evaluation and its prerequisites.

### Compatibility boundaries

- Use the existing subscription, identity, network, gateway and Chat Completions connection. Do not select Responses or change connection metadata.
- Connected-model cloud evaluation is preview and region-dependent. The project endpoint resolves the connected model; direct APIM credentials are not supplied to the evaluation.
- Use existing generated settings; preserve canonical setup and cleanup flows.

## Existing context

- `demos/byom01-capability-testing/notebooks/06_prompt_agent.ipynb` — project client, generated gateway settings, subscription-specific Azure CLI credential, and explicit cleanup style.
- `demos/byom01-capability-testing/notebooks/07_toolbox_agent.ipynb` and `08_hosted_agent_hello.ipynb` — stepwise experiment and results style.
- `demos/byom01-capability-testing/notebooks/02_configure.ipynb` — generates `chatModelReference`, project endpoint, and subscription ID.
- `demos/evalgw02-aoai-apim-eval/notebooks/04_evaluate.ipynb` — local evaluator and direct APIM key route; not the requested Foundry connected-model cloud evaluation.
- `demos/byom01-capability-testing/infra/main.bicep` — existing Foundry project; no infrastructure change proposed.
- Microsoft Learn: [connected-model cloud evaluations](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/evaluate-admin-connected-models) and [cloud evaluation datasets](https://learn.microsoft.com/en-us/azure/foundry/observability/how-to/cloud-evaluation-datasets).

## Assumptions

- The recurring evaluation supports the connected model in this region; actual compatibility remains unverified until a scheduled run scores a trace.
- The signed-in identity has the documented Foundry evaluation permissions.
