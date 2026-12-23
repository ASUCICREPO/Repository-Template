# Deployment Guide

This guide provides step-by-step instructions for deploying [INSERT_PROJECT_NAME] into an AWS account you own.

---

## Table of Contents

- [Requirements](#requirements)
- [Deploy with deploy.sh (recommended)](#deploy-with-deploysh-recommended)
- [Post-Deployment Verification](#post-deployment-verification)
- [Manual Deployment (developers)](#manual-deployment-developers)
- [Troubleshooting](#troubleshooting)
- [Cleanup](#cleanup)
- [Next Steps](#next-steps)

---

## Requirements

### Accounts
- [ ] **AWS Account** - [Create an AWS Account](https://aws.amazon.com/)
- [ ] [INSERT_ADDITIONAL_ACCOUNT_REQUIREMENTS — e.g. a GitHub organization, third-party API accounts]

### Tools (for `deploy.sh`)
- [ ] **AWS CLI** (v2.x) - [Install AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html), or use **AWS CloudShell**, which has it preinstalled
- [ ] **Git**
- [ ] [INSERT_ADDITIONAL_TOOLS]

`deploy.sh` builds and deploys through AWS CodeBuild in your account, so you do **not** need Node.js, the CDK, or Docker locally.

### Access Permissions
- [ ] An AWS IAM user/role (or IAM Identity Center user) that can create the resources below. `deploy.sh` creates a CodeBuild project and service role, which runs `cdk bootstrap` and `cdk deploy`, so the deploying identity needs broad permissions (administrator access is simplest for a first deployment):
  - CloudFormation, IAM, CodeBuild, S3, CloudWatch Logs
  - Lambda, API Gateway, CloudFront, Cognito
  - [INSERT_ADDITIONAL_AWS_SERVICES]
- [ ] [INSERT_ADDITIONAL_PERMISSIONS]

> **Security note:** the CodeBuild role created by `deploy.sh` uses broad permissions because the CDK creates IAM resources. Scope it down for any production use (see `standards/security.md`).

---

## Deploy with deploy.sh (recommended)

1. **Get the code.** Fork or clone this repository into a GitHub organization you control.

2. **Open a shell with the AWS CLI** logged in to the target account and region (AWS CloudShell is ideal), then clone your fork:
   ```bash
   git clone [INSERT_REPOSITORY_URL]
   cd [INSERT_REPOSITORY_NAME]
   ```

3. **Review the parameters.**
   ```bash
   ./deploy.sh --help
   ```
   [INSERT_PARAMETER_TABLE — one row per `deploy.sh` flag this project defines]

   | Parameter | Description | Example |
   |-----------|-------------|---------|
   | `--region` | Target AWS region | `us-east-1` |
   | `[INSERT_FLAG]` | [INSERT_DESCRIPTION] | [INSERT_EXAMPLE] |

4. **Preview (optional).** A dry run does read-only checks and prints the plan without changing anything:
   ```bash
   ./deploy.sh --dry-run
   ```

5. **Deploy.**
   ```bash
   ./deploy.sh [INSERT_REQUIRED_FLAGS]
   ```
   The script checks your credentials, packages the repository, starts a CodeBuild build in your account, and prints the stack outputs when it finishes. Re-running is safe: unchanged resources are left alone. Everything is logged to `deploy-<timestamp>.log` in the repo root.

6. **Note the outputs.**
   - **API Endpoint**: `[INSERT_OUTPUT_NAME]`
   - **Frontend URL (CloudFront)**: `[INSERT_OUTPUT_NAME]`
   - **[INSERT_ADDITIONAL_OUTPUT]**: [INSERT_DESCRIPTION]

### Frontend hosting

By default the frontend is built to static assets and served from a private S3 bucket behind CloudFront, and the deploy provisions this for you. [INSERT_FRONTEND_HOSTING_NOTES — or, if this project has a documented exception such as server-side rendering on a different host, describe it here and link the ADR in the [Architecture Deep Dive](./architectureDeepDive.md).]

### Configuration

[INSERT_ENV_CONFIGURATION_INSTRUCTIONS — secrets and API keys belong in AWS Secrets Manager / SSM, never in the repository.]

| Variable | Description | Example |
|----------|-------------|---------|
| `[INSERT_VAR_1]` | [INSERT_DESCRIPTION] | [INSERT_EXAMPLE] |
| `[INSERT_VAR_2]` | [INSERT_DESCRIPTION] | [INSERT_EXAMPLE] |

---

## Post-Deployment Verification

### Verify Backend Deployment

1. **Check the CloudFormation stack status**
   ```bash
   aws cloudformation describe-stacks --stack-name [INSERT_STACK_NAME]
   ```
   Expected status: `CREATE_COMPLETE` or `UPDATE_COMPLETE`

2. **Test the API endpoint**
   ```bash
   curl -X GET [INSERT_API_ENDPOINT]/[INSERT_TEST_PATH]
   ```
   Expected response: [INSERT_EXPECTED_RESPONSE]

3. **Check the Lambda functions**
   ```bash
   aws lambda list-functions --query "Functions[?contains(FunctionName, '[INSERT_FUNCTION_PREFIX]')]"
   ```

### Verify Frontend Deployment

1. **Open the application** at `[INSERT_FRONTEND_URL]`
2. **Test basic functionality**
   - [ ] [INSERT_TEST_CASE_1]
   - [ ] [INSERT_TEST_CASE_2]
   - [ ] [INSERT_TEST_CASE_3]

### Post-deploy steps

[INSERT_POST_DEPLOY_STEPS — e.g. creating the first admin user, uploading seed content, configuring optional integrations.]

---

## Manual Deployment (developers)

For development, or if you prefer to run the steps yourself, you need the full toolchain: **Node.js** (current LTS), **npm**, **AWS CDK v2** (`npm install -g aws-cdk`), and **Python** (matching the Lambda runtime). `./deploy.sh --local` runs the same build steps on your machine.

1. **Bootstrap CDK** (first time per account/region):
   ```bash
   cdk bootstrap aws://[ACCOUNT_ID]/[REGION]
   ```
2. **Install dependencies:**
   ```bash
   cd backend && npm install
   cd ../frontend && npm install
   ```
3. **Synthesize and deploy the backend** (`cdk synth` also runs cdk-nag security checks):
   ```bash
   cd backend
   cdk synth
   cdk deploy
   ```
   Review the IAM changes when prompted and confirm.
4. **Configure and build the frontend** with the backend outputs, then publish the static build to the S3 bucket behind CloudFront:
   ```bash
   cd frontend
   echo "NEXT_PUBLIC_API_URL=[YOUR_API_ENDPOINT]" >> .env.local
   npm run build
   ```
   [INSERT_FRONTEND_PUBLISH_COMMANDS]

---

## Troubleshooting

### Common Issues

#### Issue: "Unable to assume role" from CodeBuild
**Symptoms**: The build fails immediately with an assume-role error.

**Solution**: The IAM role may not have propagated yet. Wait about 30 seconds and re-run `./deploy.sh`.

#### Issue: CDK Bootstrap Error
**Symptoms**: Error message about CDK not being bootstrapped.

**Solution**:
```bash
cdk bootstrap aws://[ACCOUNT_ID]/[REGION]
```

#### Issue: Permission Denied
**Symptoms**: Access denied errors during deployment.

**Solution**:
- Verify your AWS credentials: `aws sts get-caller-identity`
- Ensure your IAM user/role has the required permissions
- Check that you're deploying to the intended account and region

#### Issue: [INSERT_COMMON_ISSUE]
**Symptoms**: [INSERT_SYMPTOMS]

**Solution**: [INSERT_SOLUTION_STEPS]

To debug a failed build, check the CodeBuild logs in the CloudWatch log group named in the `deploy.sh` output, and the CloudFormation **Events** tab for the stack.

---

## Cleanup

To remove everything this project deployed:

```bash
./destroy.sh
```

By default this deletes the stack and the deploy tooling but **keeps** resources marked `RETAIN` (user data such as DynamoDB tables, the Cognito user pool, and data buckets). To delete those too — **irreversibly, including all user data** — run:

```bash
./destroy.sh --purge-data
```

Use `./destroy.sh --dry-run` first to see exactly what will be deleted and what will be kept.

> **Warning**: `--purge-data` permanently deletes user data. Back up anything important first.

---

## Next Steps

After successful deployment:
1. Review the [User Guide](./userGuide.md) to learn how to use the application
2. Check the [API Documentation](./APIDoc.md) for integration details
3. See the [Modification Guide](./modificationGuide.md) for customization options
4. See the [Cost Estimate](./costEstimate.md) for expected running costs
