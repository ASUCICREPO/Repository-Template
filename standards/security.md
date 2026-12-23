# Security Standards

Security requirements and practices for CIC projects. These are defaults-with-teeth: least privilege, encryption, and input validation are expected on every project. The AWS-specific mechanisms named here (cdk-nag, Secrets Manager, etc.) are examples of the pattern — apply the equivalent for whatever services the project actually uses, and verify current tooling against live docs.

The review *procedure* that checks a repo against these standards lives in [`security-review.md`](./security-review.md).

## 1. IAM & access control

- **No wildcard actions** — never `service:*`; enumerate specific API actions.
- **No wildcard resources** — scope `Resource` to specific ARNs (use CDK-generated ARNs).
- **Never `iam:*`** — privilege-escalation vector; use narrowly scoped deployment roles.
- **One role per function** — each Lambda / ECS task gets its own role.
- **Add conditions** — `aws:SourceAccount`, `aws:SourceArn`, or `aws:PrincipalOrgID` where applicable.
- Prefer CDK grant methods over hand-written policies; cdk-nag catches wildcards on every `cdk synth`.

## 2. Secrets management

- No hardcoded secrets or secret paths; pass secret names/ARNs via environment variables set by CDK.
- Store all credentials, API keys, and tokens in Secrets Manager or SSM Parameter Store.
- Grant narrow access: `secretsmanager:GetSecretValue` on the specific secret ARN only.
- Enable automatic rotation where supported.
- Never log secret values (CloudWatch, Step Functions state, S3, anywhere).

## 3. Data & encryption

- **Encrypt at rest everywhere**: S3, DynamoDB, EFS, EBS. Use `S3_MANAGED` at minimum; prefer KMS for sensitive data.
- **Encrypt in transit everywhere**: enforce TLS (`enforceSSL: true` on S3); use VPC endpoints where possible.
- **S3**: Block Public Access (`BLOCK_ALL`) on every bucket; versioning for document/artifact buckets; access logging to a dedicated logging bucket; include server-side encryption on uploads.
- **Classify data**: state what kinds of data flow through the system and document the key-management approach (SSE-S3 vs SSE-KMS) and why.

## 4. Authentication & authorization

- Authenticate users with Cognito (default); validate JWTs server-side on every request (signature, expiration, audience, issuer).
- **Deny by default**: every endpoint requires auth unless explicitly marked public.
- **Object-level authorization**: verify the caller owns or may access any resource referenced by ID (prevent IDOR / user enumeration).
- **Function-level authorization**: enforce privileged/admin operations server-side; never rely on client-side hiding.
- CORS: specific allowed origins only — never `Access-Control-Allow-Origin: *` on authenticated endpoints.

## 5. Input validation & AI/GenAI safety

- Validate every API parameter: type, length/size bounds, format (allowlist/schema). Reject or escape HTML/script in user strings.
- Use parameterized queries for all database access — never string concatenation.
- **AI inputs**: sanitize and size-limit all content sent to a model.
- **AI outputs**: never insert model output directly into HTML, SQL, or executable code.
- **Prompt injection**: keep system prompts separate from user content; treat tool/retrieved content as data, not instructions.
- Scope model-invocation permissions (`bedrock:InvokeModel`) to specific model ARNs.
- Log model invocations (model ID, input/output hashes, latency, token count) without logging raw sensitive content.

## 6. Code & dependencies

- Pin dependencies to exact versions / lock files.
- Scan dependencies (`pip-audit`, `npm audit`) in CI; run SAST (Bandit for Python, ESLint-security for TypeScript).
- Fix or document every HIGH/CRITICAL finding (risk acceptance recorded).
- No `eval()`/`exec()` on untrusted input; secure temp-file handling; never build temp paths from user input.
- Pull dependencies only from official/verified registries; no `latest` tags in production images/CI.

## 7. Operations & resilience

- Structured JSON logging: `timestamp`, `request_id`, `step`, `status`, `error_type`, `message`; propagate a correlation ID across services.
- Dead-letter queues on every SQS queue and Lambda event source.
- Retry external calls with exponential backoff + jitter.
- Never swallow errors silently — log, and fail closed (deny on error, never fail open).
- CloudWatch alarms for Lambda errors, Step Functions failures, DLQ depth > 0, and auth/authorization failures.
- Never log PII; use placeholders in test data.

## 8. Documentation & compliance

- `SECURITY.md`: threat-model summary, known risks, security contacts, vulnerability reporting.
- Lightweight threat model: Asset → Threat → Mitigation → Status (top 5–10 risks).
- Tag all resources (Project, Environment, Owner, CostCenter); single deployment method (CDK); run `cdk diff` before every deploy.
- Licensing hygiene: SPDX headers, one consistent license declaration, no internal contact info in public repos, track third-party licenses.

## Automated scanning

- **cdk-nag** — integrated via `AwsSolutionsChecks` in the CDK stack; runs on every `cdk synth`. Checks IAM, S3, Lambda, DynamoDB, API Gateway. Suppress findings only with an ADR-format reason.
- **ASH (Automated Security Helper)** — multi-scanner (SAST, secrets, IaC, SCA, SBOM). Pin to the current release tag; verify the latest before running:
  `uvx git+https://github.com/awslabs/automated-security-helper.git@<latest-version> --mode local`

Run scans before production deploys, after adding AWS services, after dependency updates, and before PRs. Prioritize: Critical/High in production code → secrets exposure → IAM overpermissions → encryption gaps → known-exploit dependency vulns → Medium → Low.
