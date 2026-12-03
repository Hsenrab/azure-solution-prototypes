# Feature Specification: Guidance-grounded enquiry recommendations

**Feature directory**: `specs/016-guidance-recommendations`
**Created**: 2026-12-02
**Status**: Approved in chat
**Input**: Add an LLM-based Step 5; revised in chat to answer a specific English-language support question simply, rather than recommend next steps.

## Problem and hypothesis

The Tools pipeline extracts and enriches documents but does not answer the enquiry.
An existing configured Foundry LLM can use the report and masked English enquiry
to briefly explain general language support for the child's described stage,
with one supporting quote.

## User journey

Run the existing notebook through ENRICH, then run ANSWER. Inspect the answer and
quote against the report. Replay the saved result with USE_CACHED.

### Observable acceptance

- [ ] Step 5 briefly answers the parent's language-support question and includes one supporting report quote.
- [ ] The prompt uses extracted guidance and masked translated text, not the original letter.
- [ ] The answer concerns general English-language support, not admissions or an individual dyslexia assessment.
- [ ] Existing configured Foundry model/auth settings and cached replay work without new resources.

## Scope and constraints

### In scope

- Add one short Step 5 to `demos/byom01-capability-testing/notebooks/demo-foundry-tools.ipynb`.
- Use the existing APIM Chat Completions route to the Foundry model and its authentication settings, with an inline request and cached result.
- Align the notebook introduction, README, portal guide, and metadata.
- Add the child's English-language description and support question in French to the notebook, portal guide and sample letter.

### Out of scope

- Search retrieval, agents, new models/resources/dependencies, policy changes, or live validation.
- Changes to the existing non-LLM service steps or historical experiment results.
- Broad next-step planning, evidence-gap lists, or follow-up-question generation.

### Compatibility boundaries

- Use generated `APIM_*` settings from `env/.env`; API key when configured, otherwise DefaultAzureCredential. Keep the Step 5 request visible inline, not inside a helper function.
- Preserve key-disabled infrastructure, networking, subscription selection, and canonical setup/destroy.
- Retain required Azure identifiers and service URLs. No fallback or catch-and-explain wrappers.
- Reuse existing deployed model references; no model/version selection or deployment.

## Existing context

- `demos/byom01-capability-testing/notebooks/demo-foundry-tools.ipynb`: extracted guidance_md, masked letter_en, run_step caching.
- `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb`: existing working APIM Chat Completions SDK, model, key/header, token-scope settings.
- `demos/byom01-capability-testing/infra/main.bicep`: existing consumer Foundry account and project.
- `demos/byom01-capability-testing/requirements.txt`: OpenAI SDK and Azure Identity already available.
- `specs/008-byom-foundry-tools/spec.md`: standalone non-LLM examples remain unchanged; this separate walkthrough gains a final LLM step.

## Assumptions

- Existing APIM_BASE_URL, APIM_MODEL_NAME, and APIM_TOKEN_SCOPE identify the previously working Chat Completions route. The user explicitly chose this route after the Foundry Responses attempt failed with a gateway 404; direct Foundry-project Chat Completions also has recorded 404 evidence.
- The public PDF is research on English proficiency, not authoritative admissions or dyslexia-support guidance.
- Live model execution requires separate explicit approval; offline checks do not prove grounding quality.
