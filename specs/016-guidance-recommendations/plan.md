# Implementation Plan: Guidance recommendations

**Date**: 2026-12-02 | **Spec**: [spec.md](./spec.md)

## Summary

Append a short RECOMMEND section to the existing Tools walkthrough. Supply the
complete extracted guidance and masked translated enquiry to the configured
Foundry model through the existing APIM Chat Completions route. Display a Markdown
answer about general English-language support with one quote. Keep the request inline as requested.

## Existing sources and reuse decisions

| Source path | Existing behavior / constraint | Decision | Rationale / delta |
|---|---|---|---|
| `demos/byom01-capability-testing/notebooks/demo-foundry-tools.ipynb` | guidance_md, letter_en, existing result caching | adapt | Append model setup and inline recommendation/cache cells; preserve service steps and edits already present. |
| `demos/byom01-capability-testing/notebooks/05b_direct_api.ipynb` | APIM settings/authentication and Chat Completions SDK sections | adapt | Reuse OpenAI, omit, key/header or bearer-provider pattern; replace poem with system instructions and user evidence. |
| `demos/byom01-capability-testing/infra/main.bicep` | Existing Foundry account/project | reuse unchanged | No platform behavior changes or new deployment. |
| `demos/byom01-capability-testing/requirements.txt` | OpenAI and Azure Identity | reuse unchanged | No new dependency; SDK choice preserves the existing working APIM Chat Completions route. |
| `specs/008-byom-foundry-tools/spec.md` | Non-LLM standalone service examples | reuse unchanged | Preserve original notebook 04 scope; extend only the separate walkthrough. |
| `demos/byom01-capability-testing/README.md`, `metadata.json`, `docs/demo-foundry-tools-portal-guide.md` | Demo journey and claims | adapt | Describe final LLM step and human-review/evidence boundaries. |

## Technical decisions and constraints

- **Demo location**: existing BYOM folder; no new runtime module or framework.
- **Infrastructure and platform behavior**: unchanged. The missing behavior is notebook synthesis, not infrastructure drift.
- **Identity, authentication, and network**: reuse APIM_BASE_URL/MODEL_NAME/TOKEN_SCOPE/API_KEY/API_KEY_HEADER. Key takes precedence; otherwise DefaultAzureCredential. Announce method; no retry with alternate auth.
- **Deployment, subscription, and live resources**: no Azure queries or calls during implementation. Existing configured route/model are prerequisites, not authorization for live use.
- **Environment handoff and notebooks**: keep generated settings and canonical setup/destroy unchanged. Read model settings only for live Step 5; cached replay must not require them.
- **Dependencies and architecture**: reuse the existing OpenAI Chat Completions SDK, system/user messages, and choices[0].message.content output. Do not define a recommendation helper function.
- **Route decision**: user selected the existing APIM Chat Completions route after a Foundry Responses gateway 404. Direct Foundry-project Chat Completions is ruled out because it also has recorded 404s; no fallback or infrastructure change is introduced.
- **Prompt**: keep a two-sentence SYSTEM_PROMPT in its own code cell directly under Step 5. Ask for a brief report-based answer to the parent's language-support question with one supporting quote. Send letter_en, not LETTER_FR. Add the same French description/question to the notebook, portal guide and sample letter; refresh caches with USE_CACHED=False.

## Constitution Check

Azure Demo Authoring and its workflow/Foundry references applied. Approved scope
uses minimal existing notebook patterns, no platform changes, no model selection,
no live operations, and no new wrappers/fallbacks. Keep pre-commit notebook cleanup.
Rechecked after design: no exception required.

## Changed files and validation

| Path | Necessary change | Observable check |
|---|---|---|
| `demos/byom01-capability-testing/notebooks/demo-foundry-tools.ipynb` | Intro, French question, short prompt, setup/auth cell, inline cached Chat Completions cell | JSON/Python syntax; offline mocked input/output and cache replay; targeted nbstripout only after editing is finished |
| `demos/byom01-capability-testing/data/demo-foundry-tools/letter_fr.txt` | Same French description and question | Letter matches notebook and portal guide |
| `demos/byom01-capability-testing/README.md` | Walkthrough entry | Explain Step 5 prerequisites and limitations |
| `demos/byom01-capability-testing/docs/demo-foundry-tools-portal-guide.md` | Final talking point | Distinguish non-LLM tools from final LLM synthesis |
| `demos/byom01-capability-testing/metadata.json` | Scope/data description | JSON validity |

With explicit live approval, run the notebook through ANSWER. Inspect the brief
language-support answer and quote against guidance_md, then replay using USE_CACHED.
The earlier broader prompt ran successfully through APIM in a user-run notebook;
the simplified prompt and revised letter remain live-unverified.

## Deferred artifacts

None.
