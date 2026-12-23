---
inclusion: manual
---

# Backend Integration: AWS Services

Reference this file (`#frontend-integration-aws`) when the frontend calls AWS services directly (e.g. S3 uploads via Cognito Identity Pool credentials). The services named here are examples of the pattern; verify current SDK packages and the right integration approach for the service you actually use.

## AWS Service Integration

**S3 uploads**: Use Cognito Identity Pool for credentials; `@aws-sdk/client-s3` with `PutObjectCommand`.

**Bedrock Agent Runtime**: Use `@aws-sdk/client-bedrock-agent-runtime` with `InvokeAgentCommand`.

## Security

**CORS**: Lambda Function URLs must have proper CORS config (allowOrigins, allowMethods, allowHeaders, maxAge).

**Input sanitization**: Trim, remove HTML tags, limit length before sending.

**Credential management**: Use Cognito Identity Pool for AWS SDK; use Lambda Function URLs for API access; store sensitive config in environment variables; never expose credentials in frontend.
