---
inclusion: fileMatch
fileMatchPattern: "backend/**/*"
---

# CIC Backend Standards

**Architecture**: AWS is the required platform (non-negotiable). Everything else below is a default, not a mandate — adapt to what the project genuinely needs, and record any deviation as a one-line ADR (see `#architecture-diagrams`).

**Defaults (deviate only with a documented ADR):**
- **IaC**: AWS CDK in TypeScript. Firmest default — strong justification required to use anything else.
- **Lambda handlers**: Python. Firmest default — another runtime needs an ADR noting why (e.g. a library only available elsewhere).
- **Compute model**: serverless-first. Reach for serverful resources (EC2, ECS, etc.) only when a requirement can't be met serverlessly, and document why.
- **Structure**: single stack unless complexity warrants splitting; cost-effective and resilient; optimize for fewer resources while keeping the design clear.

**Stay current**: your training data may be stale. Before selecting or implementing any AWS service, verify its current capabilities, limits, and versions via `aws-knowledge-mcp-server`, and consider newer or unfamiliar services when they fit the project better. See `#cic-tool-use-standards`.
**Naming**: Lambda dirs (kebab-case: `resume-parser`), Python files (snake_case), CDK constructs (PascalCase: `UserTable`), Handler (always `lambda_handler(event, context)`).

## Dependency Versions

**Check latest versions BEFORE writing dependency files:**
- npm: `npm view <package-name> version`
- Python: Use Context7 or web search for PyPI versions
- AWS: Use AWS documentation tools for latest runtimes

**Version pinning:**
- Python: Exact versions (`boto3==x.y.z`)
- npm production: Exact versions (`"next": "x.y.z"`)
- npm dev: Caret for minor updates (`"typescript": "^x.y.z"`)

## Build & Test Commands

- Build: `cd backend && npm run build`
- Synth (runs cdk-nag): `cd backend && cdk synth`
- Deploy: `cd backend && cdk deploy`
- Test: `cd backend && npm test`

## Security Requirements (Non-Negotiable)

**IAM**: Never use wildcard actions/resources. Use CDK grant methods. One role per Lambda.
**Secrets**: Store in Secrets Manager or SSM. Reference via env vars. Never hardcode.
**Encryption**: Enable at rest (DynamoDB, S3, EFS). Enforce HTTPS/TLS. `enforceSSL: true` on S3.
**PII**: Redact from CloudWatch logs. Use placeholders in test data.
**Authentication**: Cognito for user auth. Validate JWT tokens.

## CDK Context Variables

Use `tryGetContext` for deployment-specific config. Validate required vars at stack top; throw if missing.

## CORS

Allow specific origins only — never wildcard `*`. Use the deployed frontend origin (the CloudFront distribution domain by default) plus `http://localhost:3000` for local development. Make the allowed origins configurable (CDK context or environment) so they aren't hardcoded. Every Lambda response must include CORS headers (including error responses). Handle `OPTIONS` for preflight.

## Lambda Functions

**Handler Pattern**: AWS clients at module level; `os.environ.get()` never `[]`; validate env vars at start; consistent response shape; structured JSON logging via `logging` module (never `print()`); keep handlers thin.

**CDK Definition**: Use a current, supported Python runtime (verify the latest supported version before writing it — runtimes are deprecated on a schedule); detect host architecture dynamically; explicit timeout; pass resource names via environment (not ARNs).

```typescript
const hostArch = os.arch();
const lambdaArch = hostArch === "arm64" ? lambda.Architecture.ARM_64 : lambda.Architecture.X86_64;
```

## DynamoDB

`PAY_PER_REQUEST` billing; point-in-time recovery and encryption enabled; `RETAIN` removal policy for user data; use CDK grant methods.

## S3

Always `enforceSSL: true`; add CORS only when frontend needs direct bucket access; use CDK grant methods.

## Frontend Hosting

**Default: CloudFront + S3.** Serve the frontend as static assets from a private S3 bucket (Block Public Access on) behind a CloudFront distribution using Origin Access Control, with `enforceSSL` and a cache policy suited to the build output. This is the default for CIC frontends.

**Deviation (documented):** if a project genuinely needs server-side rendering or SSR middleware at the edge, that's a valid documented exception — choose a host that supports it (e.g. Amplify Hosting, or Lambda@Edge/SSR on CloudFront) and record the decision as an ADR. Verify current framework-version support for the chosen host before committing (hosting support for Next.js versions changes over time — check via `aws-knowledge-mcp-server`).

## CfnOutput

Export every resource the frontend or other stacks consume: API URLs, Function URLs, S3 bucket names, DynamoDB table names, the CloudFront distribution domain.

## IAM

Use CDK grant methods first; least privilege always. Where a service has no grant helper (e.g. Bedrock), write explicit policy statements scoped to specific resource ARNs — never wildcard actions or resources.

## Cross-references

- API Gateway patterns: #[[file:.kiro/steering/backend/api-gateway-patterns.md]]
- Bedrock patterns (manual): #[[file:.kiro/steering/backend/bedrock-patterns.md]]
- RAG patterns (manual): #[[file:.kiro/steering/backend/rag-patterns.md]]
- Architecture diagrams: #[[file:.kiro/steering/architecture-diagrams.md]]
- Security: #[[file:.kiro/steering/security/security-iam-secrets.md]]
