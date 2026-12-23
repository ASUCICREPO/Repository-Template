# Backend Standards

Engineering standards for the backend: AWS CDK infrastructure (TypeScript) and Lambda handlers (Python). These are the CIC defaults; see [`../AGENTS.md`](../AGENTS.md) for the firmness tiers and the rule that AWS is the only hard requirement. Adapt to the project and record deviations as one-line ADRs.

Related: [`security.md`](./security.md) · [`api-gateway.md`](./api-gateway.md) · [`architecture-diagrams.md`](./architecture-diagrams.md) · opt-in patterns [`bedrock.md`](./bedrock.md), [`rag.md`](./rag.md).

## Stack

- **IaC**: AWS CDK in TypeScript (firmest default).
- **Lambda handlers**: Python (firmest default).
- **Compute**: serverless-first; serverful (EC2, ECS, etc.) only as a documented exception.
- **Structure**: single stack unless complexity warrants splitting; cost-effective and resilient; optimize for fewer resources while keeping the design clear.

**Stay current**: verify the latest supported runtimes, service capabilities, and versions against live docs before writing them — do not rely on training data. Consider newer services when they fit better.

## Naming

- Lambda directories: kebab-case (`resume-parser`)
- Python files: snake_case
- CDK constructs: PascalCase (`UserTable`)
- Handler entry point: always `lambda_handler(event, context)`

## Dependency versions

Check the latest versions before writing dependency files:
- npm: `npm view <package-name> version`
- Python: check PyPI (via a docs tool or web search)
- AWS runtimes: verify the current supported runtime before pinning (runtimes are deprecated on a schedule)

Pinning: Python exact (`boto3==x.y.z`); npm production exact (`"next": "x.y.z"`); npm dev caret (`"typescript": "^x.y.z"`).

## Lambda functions

**Function boundaries** — decompose by **separation of concerns** and **least privilege**, not a fixed count. A function does one well-defined job with the narrowest IAM role that job needs. Keep operations together when they share a responsibility, data access, and permission set; split them when they differ in responsibility/bounded context, IAM permissions, execution requirements (memory, timeout, runtime, architecture), scaling pattern, or deployment lifecycle. Favor the smallest number of functions that keeps these boundaries clean — never widen a role or blur a responsibility just to reduce the count.

**Handler pattern** — AWS clients at module level; `os.environ.get()` (never `[]`); validate env vars at startup; consistent response shape; structured JSON logging via the `logging` module (never `print()`); keep handlers thin.

**CDK definition** — use a current, supported Python runtime (verify the latest before writing it); detect host architecture dynamically; set an explicit timeout; pass resource names via environment variables (not ARNs).

```typescript
const hostArch = os.arch();
const lambdaArch = hostArch === "arm64" ? lambda.Architecture.ARM_64 : lambda.Architecture.X86_64;
```

## DynamoDB

`PAY_PER_REQUEST` billing; point-in-time recovery and encryption enabled; `RETAIN` removal policy for user data; use CDK grant methods.

## S3

Always `enforceSSL: true`; add CORS only when the frontend needs direct bucket access; use CDK grant methods.

## Frontend hosting

**Default: CloudFront + S3.** Serve the frontend as static assets from a private S3 bucket (Block Public Access on) behind a CloudFront distribution using Origin Access Control, with `enforceSSL` and a cache policy suited to the build output.

**Deviation (documented):** if the project needs server-side rendering or SSR middleware at the edge, that's a valid documented exception — choose a host that supports it (e.g. Amplify Hosting, or Lambda@Edge/SSR on CloudFront) and record an ADR. Verify current framework-version support for the chosen host before committing.

## CORS

Allow specific origins only — never wildcard `*`. Use the deployed frontend origin (the CloudFront distribution domain by default) plus `http://localhost:3000` for local development. Make allowed origins configurable (CDK context or environment). Every Lambda response must include CORS headers, including error responses. Handle `OPTIONS` for preflight.

## IAM

Use CDK grant methods first; least privilege always. Where a service has no grant helper (e.g. Bedrock), write explicit policy statements scoped to specific resource ARNs — never wildcard actions or resources. One role per function. See [`security.md`](./security.md).

## Secrets & encryption

Store credentials/keys/tokens in Secrets Manager or SSM; reference via environment variables set by CDK; never hardcode. Encrypt at rest (DynamoDB, S3, EFS) and enforce TLS in transit. Never log secrets or PII.

## CDK context variables

Use `tryGetContext` for deployment-specific config. Validate required variables at the top of the stack; throw if missing.

## CfnOutput

Export every resource the frontend or other stacks consume: API URLs, Function URLs, S3 bucket names, DynamoDB table names, the CloudFront distribution domain.

## Build & test

- Build: `cd backend && npm run build`
- Synth (runs cdk-nag): `cd backend && cdk synth`
- Test: `cd backend && npm test`
- Deploy: `cd backend && cdk deploy`

Use Jest for CDK assertions and pytest (with moto) for Lambda handlers.
