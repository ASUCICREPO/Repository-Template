---
inclusion: manual
---

# Bedrock Patterns

Reference this file (`#bedrock-patterns`) when a project uses Amazon Bedrock. It captures the durable patterns; specific model names, IDs, and availability change constantly, so **always verify current details against live docs** rather than this file or your training data.

## Validate Availability First

Model availability, IDs, and invocation methods differ by region and change often. Before writing any Bedrock code, check what is actually available in the target region:

```bash
aws bedrock list-foundation-models --region <region>
aws bedrock list-inference-profiles --region <region>
```

Confirm current model IDs, capabilities, and pricing via `aws-knowledge-mcp-server` before committing to a model.

## Invocation Patterns (the durable parts)

- **Foundation model IDs vs inference profiles**: some models are invoked by a direct foundation-model ID; others (typically newer ones) require an inference profile. Cross-region profiles route to multiple regions — check which applies to the model you select.
- **Unified invocation API**: prefer Bedrock's unified invocation API (Converse-style) for a consistent interface across models, with a separate streaming variant for token streaming. Verify the current API surface in the docs.
- **Model-agnostic code**: never hardcode a model ID in handler logic — pass it via an environment variable so the model can change without a code edit.

## IAM for Cross-Region Inference Profiles

A cross-region inference profile can route to any region in its group, so the IAM policy must grant `bedrock:InvokeModel` on the model ARN in **every** region the profile can reach — not just the primary one. Enumerate the regions and models explicitly; never wildcard. Verify the current region set for the profile before writing the policy.

## Model Selection (decision criteria, not a fixed list)

Choose a model from current project needs and current availability, not from a static ranking. Weigh:

- Capability fit for the task (reasoning, long context, multimodal, latency)
- Availability in the target region and whether a marketplace subscription is required
- Cost per token and expected volume
- Whether the model is current (not deprecated or superseded)

Confirm the shortlist against live docs, and prefer models that need no extra subscription when they meet the requirement.

## Common Pitfalls

1. Using a direct foundation-model ID when the model requires an inference profile (or vice versa) — check which the model needs.
2. Scoping IAM to one region when a cross-region profile needs several.
3. Skipping the availability check and coding against a model that isn't enabled in the region.
4. Hardcoding model IDs instead of passing them via environment variables.

## References

Use `aws-knowledge-mcp-server` for the current Converse/invocation API, inference-profile behavior, and model catalog.
