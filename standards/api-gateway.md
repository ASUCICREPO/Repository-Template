# API Gateway Patterns (opt-in)

Reference this for projects exposing HTTP APIs via API Gateway or Lambda Function URLs. Pricing and feature availability change — verify current details against live docs before deciding.

## API Gateway vs Lambda Function URLs

- **API Gateway**: advanced features (request validation, API keys, caching), multiple auth methods, rate limiting.
- **Lambda Function URLs**: simple endpoints, internal APIs, rapid prototyping, cost-sensitive cases; built-in HTTPS and simplified CORS.

## API Gateway types

- **HTTP API (V2)**: simpler, native JWT authorizers, lower cost — the default choice for a straightforward JSON API.
- **REST API (V1)**: fuller feature set (request validation, API keys, caching, usage plans) when you need it.

Decision: need caching / API keys / usage plans / request validation? → REST V1. Simple JWT-authenticated API, cost-sensitive? → HTTP V2. Verify current feature parity and pricing before committing — the gap between V1 and V2 narrows over time.

## CORS

Use specific origins (the deployed frontend origin — CloudFront distribution domain by default — plus `http://localhost:3000`), never wildcard `*`. Lambda responses MUST include CORS headers even when API Gateway CORS is configured. See [`security.md`](./security.md).

## Authentication

- **HTTP API V2**: `HttpJwtAuthorizer` with Cognito; claims at `event.requestContext.authorizer.jwt.claims`.
- **REST API V1**: `CognitoUserPoolsAuthorizer`; claims at `event.requestContext.authorizer.claims`.

## Multi-endpoint Lambda

A single Lambda can serve multiple related endpoints via path routing — shared initialization, fewer cold starts, consistent error handling. Balance this against the separation-of-concerns / least-privilege boundaries in [`backend.md`](./backend.md): group endpoints that share a responsibility and permission set; split those that don't.

## Monitoring

Enable access logging (cdk-nag enforces APIG1). Watch CloudWatch metrics: Count, IntegrationLatency, Latency, 4XXError, 5XXError.
