# Feature Specification: Hosted multi-agent planning review (notebook 09)

**Feature directory**: `specs/012-hosted-agent-review`

**Created**: 2026-11-25

**Status**: Draft (blocked until spec 011 passes)

**Input**: "a second more complex example" of a MAF agent hosted in Foundry, split from 011.

## Problem and hypothesis

A prompt agent cannot run a coordinated multi-agent workflow with custom calculation code.

**Hypothesis**: a MAF workflow of three agents (fact-finder, sceptic, chair) with custom pupil-yield and surplus-places tools over the Brackenford documents can run as one hosted agent and produce a reviewed planning recommendation, using only the connected model.

## User journey

In notebook 09, the engineer deploys the workflow as a hosted agent (same method as 08), asks it to review a Brackenford planning question, reads the final chair recommendation, and checks the trace shows all three agents and the tool calls.

### Observable acceptance

- [ ] The answer cites figures computed by the custom tools, not model guesses.
- [ ] The trace shows fact-finder, sceptic and chair steps in order.
- [ ] All model calls use the connected model.

## Scope and constraints

### In scope

- Hosted agent source (multi-agent workflow and two calculation tools) and notebook `09_hosted_agent_review.ipynb`.
- README and `metadata.json` rows.

### Out of scope

- Bicep changes, persistence, hardening, fallback models, a Docker path.

### Compatibility boundaries

- Reuse the deployment method and identity model proven in spec 011.
- Live Azure use needs explicit approval; delete the agent afterwards.

## Existing context

- `specs/011-hosted-agent-hello/` — deployment method and findings; this feature starts only if it passes.
- `demos/byom01-capability-testing/data/` — Brackenford documents.

## Assumptions

- Spec 011 confirms the connected model works from a hosted agent.
