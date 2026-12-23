# Frontend Direct-AWS Integration (opt-in)

Reference this when the frontend calls AWS services directly from the browser (rather than through a backend API). The services named here are examples of the pattern; verify current SDK packages and the right integration approach for the service you actually use.

Prefer routing through a backend endpoint when feasible — direct browser-to-AWS calls widen the frontend's trust surface. Use direct integration only when it genuinely simplifies the design (e.g. large direct-to-S3 uploads).

## Credentials

Use a Cognito Identity Pool to vend scoped, temporary AWS credentials to the browser. Scope the pool's IAM role tightly to the specific actions and resources the frontend needs — never broad access. Never embed long-lived AWS credentials in frontend code or config.

## Common integrations

- **S3 uploads**: Cognito Identity Pool credentials + the AWS SDK for S3 (`PutObjectCommand`). Scope the role to the specific bucket/prefix.
- Other services: use the matching AWS SDK client; confirm the current package name and the least-privilege action set.

## Input & config

- Sanitize user input before sending (trim, strip HTML, bound length).
- Keep non-secret config in environment variables; never expose credentials or secrets.
- Ensure any Lambda Function URL or endpoint the frontend calls has correct CORS (allowed origins, methods, headers, max-age) — see [`security.md`](./security.md).
