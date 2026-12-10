# Feature Specification: Prompt agent with MCP and OpenAPI

**Feature directory**: `specs/021-prompt-mcp-openapi`

**Created**: 2026-12-10

**Status**: Approved

**Input**: Create notebook 17 with notebook 14's MCP Function and a free OpenAPI
service attached to a prompt agent similar to notebook 06.

## Problem and hypothesis

An engineer can use one Foundry prompt agent to invoke both a Function-hosted
MCP tool and a public REST API described by OpenAPI.

## User journey

Use the existing project, model and deployed Function. Create project
connections and a prompt agent, ask separate questions requiring the synthetic
contact directory and the GOV.UK bank-holidays API, inspect tool activity and
responses, and clean up only resources created for this journey.

### Observable acceptance

- [ ] The agent invokes `get_support_contacts` and returns the synthetic
  transport contact from that tool.
- [ ] The agent invokes the GOV.UK OpenAPI operation and reports a bank holiday
  from its result. Bank holidays are not school-term dates.
- [ ] Notebook-owned conversation, agent version and connections are removed;
  existing resources remain untouched.

## Scope and constraints

### In scope

- Notebook 17, the project connections needed for its tools, and directly
  related documentation and validation.

### Out of scope

- Changes to the existing Function, its authentication, the model gateway or
  unrelated resources. No customer data is sent to the public API.

### Compatibility boundaries

- Reuse the generated `env/.env`, notebook 06's Foundry project and model, and
  notebook 14's key-protected MCP Function.
- Keep the system key out of source, logs and `.env`; store it only in the
  Foundry project connection and pass it in memory through a secure parameter.
- Preserve existing setup, destroy, notebook outputs and network settings.
- Live validation on the existing project and Function was explicitly approved.

## Existing context

- `demos/byom01-capability-testing/notebooks/06_prompt_agent.ipynb` creates and
  invokes a prompt agent and cleans up its own conversation and agent version.
- `demos/byom01-capability-testing/notebooks/14_configure_function.ipynb`
  publishes the Function and retrieves its `mcp_extension` system key.
- `demos/byom01-capability-testing/infra/function.bicep` requires the Function
  key and uses identity-authenticated storage and telemetry.
- The public GOV.UK bank-holidays endpoint supplies JSON without API credentials.

## Assumptions

- The existing model supports prompt agents and both tool types, the project
  can reach both endpoints, and the operator can create project connections.
