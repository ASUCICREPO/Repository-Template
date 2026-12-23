# [INSERT_PROJECT_NAME] — Cost Estimate

> **How to use this template.** Fill in the project's services, usage assumptions, and numbers. Keep the structure: the disclaimer, the **Assumptions** section, and the split between **in-use cost**, **idle/ongoing cost**, and **upfront cost** apply to almost every CIC project. Delete sections that don't apply (e.g. third-party add-ons), and verify every unit price against current provider pricing — use the AWS Pricing MCP server / live pricing pages, not memory. Dates matter: cloud pricing changes.

## Monthly Cost Summary

> All costs are estimates based on publicly available pricing from [AWS Pricing](https://aws.amazon.com/pricing/) [and INSERT_OTHER_PROVIDER_PRICING_LINKS] as of [INSERT_DATE] ([INSERT_REGION]). Actual costs will vary with usage patterns and are subject to change. These are estimates only — not contractual pricing guarantees.

### Assumptions

State the usage profile the estimate is based on. Be explicit — the numbers below are only meaningful relative to these assumptions.

- **[INSERT_N] monthly active users** ([INSERT_WHO / launch cohort])
- Each user performs **[INSERT_N] [key action]/month** ([INSERT_TOTAL] total)
- [INSERT additional per-user usage assumptions — one line each, for every cost-driving action]
- Model/service choices that drive cost: [INSERT_MODELS_AND_SERVICES, e.g. which Bedrock model for which task]
- Third-party plans/tiers assumed: [INSERT_THIRD_PARTY_PLANS, or "none"]

### Platform Cost (typical month at the assumed usage)

Group costs by feature or functional area so the customer can see what drives spend.

| Category | Resources | Monthly Cost |
|----------|-----------|-------------|
| [**INSERT_FEATURE_A**](#insert_feature_a-detail) | [INSERT_SERVICES] | **$[INSERT]** |
| [**INSERT_FEATURE_B**](#insert_feature_b-detail) | [INSERT_SERVICES] | **$[INSERT]** |
| [**Data Storage & Access**](#data-storage--access-detail) | DynamoDB, S3, Secrets Manager, [INSERT] | **$[INSERT]** |
| [**Platform & Networking**](#platform--networking-detail) | API Gateway, Cognito, CloudFront, Lambda, CloudWatch | **$[INSERT]** |
| | **PLATFORM TOTAL** | **~$[INSERT]/month** |

> If the project has an optional paid add-on (e.g. a third-party subscription not architecturally required), show it as a separate line and a combined total, and state clearly that the platform works without it.

---

## Upfront Costs (Initial Setup)

One-time costs to deploy the platform for the first time.

| Activity | Resources | Cost |
|----------|-----------|------|
| **Infrastructure Deployment** | CodeBuild (~[INSERT] min), CDK bootstrap | **$[INSERT]** |
| [INSERT any one-time data ingestion, index build, secrets population] | | **$[INSERT]** |
| | **UPFRONT TOTAL** | **~$[INSERT]** |

---

## Ongoing Costs (Idle / No Active Users)

What it costs to keep the AWS infrastructure running with **zero active usage** — just maintaining resources and serving the UI. Third-party subscriptions excluded.

| Category | Resources | Monthly Cost |
|----------|-----------|-------------|
| **Compute (idle)** | Lambda (scale-to-zero), [INSERT other scale-to-zero compute] | **$0.00** |
| **Storage** | DynamoDB (+ PITR), S3, Secrets Manager, [INSERT] | **$[INSERT]** |
| **Platform** | CloudFront + S3 hosting, Cognito (free tier), CloudWatch logs + alarms | **$[INSERT]** |
| | **IDLE AWS MONTHLY TOTAL** | **~$[INSERT]/month** |

> **Key insight (serverless default):** with a serverless-first architecture, idle cost is near-zero — compute scales to zero and only storage and a few fixed items (e.g. Secrets Manager, CloudWatch alarms) persist. State the idle figure explicitly; it is often a decisive point for customers weighing ongoing ownership cost.

---

## Scaling Analysis

Project costs across the realistic user range for this customer.

### How Costs Change with Usage

| Component | Scaling Pattern | Trigger |
|-----------|----------------|---------|
| [INSERT_COMPONENT] | Linear / sub-linear / step-function | [INSERT what drives the change] |

### Monthly Cost by User Level

| Users | [key action] | [key action] | [Third-party tier] | Monthly Cost |
|-------|-------------:|-------------:|-------------------|-------------:|
| **[INSERT]** | [INSERT] | [INSERT] | [INSERT] | **~$[INSERT]** |

### Scaling Breakpoints

Call out where a step-change happens — a third-party plan tier, a reserved-capacity threshold, or a service limit — so the customer can plan for it.

- **[INSERT_COMPONENT]:** [INSERT breakpoint — e.g. "plan X covers up to N; beyond that, upgrade to plan Y"]

---

## Category Detail Sections

For each feature/category in the summary table, give a per-unit and monthly breakdown so the numbers are auditable.

### [INSERT_FEATURE_A] Detail

**Services involved**: [INSERT].

#### Per-Unit Breakdown

| Component | Unit Price | Per-Unit Usage | Per-Unit Cost |
|-----------|-----------|----------------|---------------|
| [INSERT_SERVICE] | $[INSERT] | [INSERT] | **$[INSERT]** |
| | | **PER-UNIT TOTAL** | **~$[INSERT]** |

#### Monthly Projection

| Component | Monthly Cost | Notes |
|-----------|-------------|-------|
| [INSERT_SERVICE] | **$[INSERT]** | [INSERT math] |

### Data Storage & Access Detail

[INSERT breakdown — DynamoDB (billing mode, PITR), S3 (storage classes, lifecycle), Secrets Manager, any index/KB storage.]

### Platform & Networking Detail

[INSERT breakdown — API Gateway / Function URLs, Cognito, CloudFront + S3, Lambda, CloudWatch logs/alarms.]

---

## Cost Optimization Opportunities

List the levers available to reduce cost, with the trade-off for each.

- [INSERT — e.g. adjust usage caps, choose a cheaper model for a given task, move a third-party dependency to a customer-owned service post-handoff, tune log retention, right-size reserved capacity.]

---

## Pricing Reference

Unit prices used in this estimate, with sources and the date checked. **Re-verify before relying on these — pricing changes.**

| Service | Unit Price | Source | Checked |
|---------|-----------|--------|---------|
| [INSERT_SERVICE] | $[INSERT] | [INSERT_LINK] | [INSERT_DATE] |

---

## Key Takeaways

- [INSERT the 3–5 headline points: typical monthly cost at launch, idle cost, main cost drivers, scaling behavior, and any optimization the customer should know about.]
