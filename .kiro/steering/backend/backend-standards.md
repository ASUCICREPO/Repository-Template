---
inclusion: fileMatch
fileMatchPattern: "backend/**/*"
---

# Backend Standards (Kiro pointer)

Follow the canonical backend engineering standards in **`standards/backend.md`** — stack defaults (CDK/TypeScript, Python Lambda, serverless-first), naming, Lambda function boundaries (separation of concerns + least privilege, no fixed count), DynamoDB/S3/IAM/CORS/secrets rules, frontend hosting (CloudFront + S3), and build/test commands.

Security requirements: **`standards/security.md`**. Related patterns (opt-in): `standards/api-gateway.md`, `standards/architecture-diagrams.md`, `standards/bedrock.md`, `standards/rag.md`.

See the root `AGENTS.md` for the firmness tiers and the rule that AWS is the only hard requirement; verify current service details against live docs before building.
