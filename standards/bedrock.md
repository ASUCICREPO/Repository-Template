# Bedrock Patterns (opt-in)

Reference this when a project uses Amazon Bedrock. It captures durable patterns; specific model names, IDs, and availability change constantly, so **always verify current details against live docs** rather than this file or your training data.

## Validate availability first

Model availability, IDs, and invocation methods differ by region and change often. Before writing any Bedrock code, check what is actually available in the target region:

```bash
aws bedrock list-foundation-models --region <region>
aws bedrock list-inference-profiles --region <region>
```

Confirm current model IDs, capabilities, and pricing via an AWS docs/knowledge tool before committing to a model.

## Invocation patterns (the durable parts)

- **Foundation model IDs vs inference profiles**: some models are invoked by a direct foundation-model ID; others (typically newer ones) require an inference profile. Cross-region profiles route to multiple regions — check which applies to the model you select.
- **Unified invocation API**: prefer Bedrock's unified invocation API (Converse-style) for a consistent interface across models, with a separate streaming variant for token streaming. Verify the current API surface in the docs.
- **Model-agnostic code**: never hardcode a model ID in handler logic — pass it via an environment variable so the model can change without a code edit.

## IAM for cross-region inference profiles

A cross-region inference profile can route to any region in its group, so the IAM policy must grant `bedrock:InvokeModel` on the model ARN in **every** region the profile can reach — not just the primary one. Enumerate the regions and models explicitly; never wildcard. Verify the current region set for the profile before writing the policy.

## Model selection (decision criteria, not a fixed list)

Choose a model from current project needs and current availability, not a static ranking. Weigh capability fit (reasoning, long context, multimodal, latency), regional availability and whether a marketplace subscription is required, cost per token against expected volume, and whether the model is current (not deprecated). Confirm the shortlist against live docs; prefer models that need no extra subscription when they meet the requirement.

## Common pitfalls

1. Using a direct foundation-model ID when the model requires an inference profile (or vice versa).
2. Scoping IAM to one region when a cross-region profile needs several.
3. Skipping the availability check and coding against a model not enabled in the region.
4. Hardcoding model IDs instead of passing them via environment variables.
