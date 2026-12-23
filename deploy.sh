#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# [INSERT_PROJECT_NAME] — one-shot deploy into an AWS account.
#
# CIC deploy pattern: this script provisions a CodeBuild project in the TARGET account and
# runs the real build there (CDK bootstrap + deploy, and any post-deploy steps), from a zip
# of this checkout. That means an operator needs only bash + AWS CLI v2 locally (ideal from
# AWS CloudShell) — no Node, CDK, or Docker on their machine. `--local` runs the same steps
# on this machine instead, for developers who have the toolchain.
#
# The actual build steps live in buildspec.yml (CodeBuild) and should delegate to a single
# script (e.g. backend/scripts/deploy_steps.sh) that `--local` also runs, so the two paths
# cannot drift. Fill in the [INSERT] points and the deploy steps for this project.
#
#   ./deploy.sh [--region REGION] [--local] [--dry-run] [--yes]
#
# Re-running should be idempotent: `cdk deploy` makes no changes when nothing changed, and
# any seeding/post-deploy steps should be no-ops on a second run. Everything is logged to
# deploy-<UTC>.log in the repo root.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

# --- project-specific identifiers (edit per project) ---------------------------------------
STACK_NAME="[INSERT_STACK_NAME]"
PROJECT_NAME="[INSERT_PROJECT_SLUG]-deploy"       # CodeBuild project name
ROLE_NAME="[INSERT_PROJECT_SLUG]-codebuild-deploy"
LOG_GROUP="/[INSERT_PROJECT_SLUG]/deploy"
CODEBUILD_IMAGE="${CODEBUILD_IMAGE:-aws/codebuild/amazonlinux-x86_64-standard:5.0}"

# --- flags ---------------------------------------------------------------------------------
REGION="" LOCAL=false DRY_RUN=false YES=false
usage() {
  cat <<'USAGE'
[INSERT_PROJECT_NAME] deploy — bash + AWS CLI v2 only.

Usage: ./deploy.sh [options]
  --region REGION   target region (default: AWS_REGION / profile region / us-east-1)
  --local           run the build steps on this machine instead of CodeBuild
                    (needs the full toolchain: Node, CDK, Python, Docker as applicable)
  --dry-run         read-only preflight + print the plan, then stop (changes nothing)
  --yes, -y         non-interactive: accept defaults, auto-confirm
  --help            this text

  [INSERT project parameters here — e.g. --admin-email, --alarm-email. The CIC pattern
   remembers them in SSM (/[slug]/deploy/params) so re-runs don't re-prompt, and passes
   them to CodeBuild as environment variables consumed by the deploy steps. Never inherit
   these from the operator's shell — set them only from flags/saved params.]
USAGE
}
while [ $# -gt 0 ]; do
  case "$1" in
    --region) REGION="${2:?--region needs a value}"; shift 2 ;;
    --local)  LOCAL=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    --yes|-y) YES=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown argument: $1 (see --help)" >&2; exit 2 ;;
  esac
done

# Minimal logging helpers (replace with a shared common.sh if the project grows one).
info() { printf '\033[36m•\033[0m %s\n' "$*"; }
ok()   { printf '\033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }

# Transcript (skipped on --dry-run so a dry run leaves no trace).
if [ "$DRY_RUN" != "true" ]; then
  LOG_FILE="$ROOT/deploy-$(date -u +%Y%m%dT%H%M%SZ).log"
  exec > >(tee -a "$LOG_FILE") 2>&1
  info "Transcript: $LOG_FILE"
fi

# ===========================================================================
# 1. Preflight — CLI, identity, region
# ===========================================================================
command -v aws >/dev/null 2>&1 || die "AWS CLI not found. Install v2: https://aws.amazon.com/cli/"
[[ "$(aws --version 2>&1)" == aws-cli/2.* ]] || die "AWS CLI v2 is required."
IDENT=$(aws sts get-caller-identity --query '[Account,Arn]' --output text) \
  || die "AWS credentials not configured or expired (aws configure / aws sso login)."
ACCOUNT=$(echo "$IDENT" | cut -f1)
REGION="${REGION:-${AWS_REGION:-$(aws configure get region 2>/dev/null || echo us-east-1)}}"
ok "Account $ACCOUNT, region $REGION"
[ "$YES" = "true" ] || { read -rp "Deploy [INSERT_PROJECT_NAME] to account $ACCOUNT ($REGION)? [y/N] " a; [[ "$a" =~ ^[Yy]$ ]] || die "aborted"; }

# ===========================================================================
# 2. Parameters — flag > saved (SSM) > prompt/default
# ===========================================================================
# [INSERT] Resolve each project parameter in this precedence, prompting when interactive and
# falling back to a default otherwise. Save the resolved set to SSM (/[slug]/deploy/params)
# so re-runs are non-interactive and reproducible. Required params must fail closed if unset.

# ===========================================================================
# 3. Preflight — project resources (optional)
# ===========================================================================
# [INSERT] Read-only checks for anything the deploy depends on (e.g. a Bedrock model is
# enabled in the region, an SES sender is verified, a referenced ACM cert exists). Fail
# early with a clear message rather than midway through the build.

if [ "$DRY_RUN" = "true" ]; then info "dry-run: would deploy $STACK_NAME to $ACCOUNT/$REGION"; exit 0; fi

# ===========================================================================
# 4. Build + deploy
# ===========================================================================
if [ "$LOCAL" = "true" ]; then
  info "Running build steps locally"
  # [INSERT] bash backend/scripts/deploy_steps.sh   # the SAME script buildspec.yml runs
  die "local build steps not yet wired — point this at your deploy_steps.sh"
else
  DEPLOY_BUCKET="[INSERT_PROJECT_SLUG]-deploy-${ACCOUNT}-${REGION}"

  # Source bucket for the build zip — private, encrypted, with a short lifecycle.
  if ! aws s3api head-bucket --bucket "$DEPLOY_BUCKET" 2>/dev/null; then
    info "creating source bucket $DEPLOY_BUCKET"
    if [ "$REGION" = "us-east-1" ]; then
      aws s3api create-bucket --bucket "$DEPLOY_BUCKET" >/dev/null
    else
      aws s3api create-bucket --bucket "$DEPLOY_BUCKET" \
        --create-bucket-configuration "LocationConstraint=$REGION" >/dev/null
    fi
  fi
  aws s3api put-public-access-block --bucket "$DEPLOY_BUCKET" \
    --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
  aws s3api put-bucket-encryption --bucket "$DEPLOY_BUCKET" \
    --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
  aws s3api put-bucket-lifecycle-configuration --bucket "$DEPLOY_BUCKET" \
    --lifecycle-configuration '{"Rules":[{"ID":"expire-source-zips-7d","Status":"Enabled","Filter":{"Prefix":""},"Expiration":{"Days":7},"AbortIncompleteMultipartUpload":{"DaysAfterInitiation":1}}]}'

  # CodeBuild service role.
  # [SECURITY] This attaches AdministratorAccess because `cdk bootstrap`/`cdk deploy` create
  # IAM, and broad resource types. That is the pragmatic default for a one-shot deploy, but it
  # violates least privilege (see standards/security.md). Scope it to the specific actions the
  # deploy needs before any production use, and document the decision as an ADR.
  if ! ROLE_ARN=$(aws iam get-role --role-name "$ROLE_NAME" --query 'Role.Arn' --output text 2>/dev/null); then
    info "creating role $ROLE_NAME"
    ROLE_ARN=$(aws iam create-role --role-name "$ROLE_NAME" \
      --assume-role-policy-document '{"Version":"2012-10-17","Statement":[{"Effect":"Allow","Principal":{"Service":"codebuild.amazonaws.com"},"Action":"sts:AssumeRole"}]}' \
      --query 'Role.Arn' --output text)
    info "waiting 10s for IAM propagation"; sleep 10
  fi
  aws iam attach-role-policy --role-name "$ROLE_NAME" --policy-arn arn:aws:iam::aws:policy/AdministratorAccess

  aws logs create-log-group --log-group-name "$LOG_GROUP" 2>/dev/null || true
  aws logs put-retention-policy --log-group-name "$LOG_GROUP" --retention-in-days 30

  # Package the checkout. Prefer `git archive` so .gitignore is respected (node_modules,
  # cdk.out, .next, .venv, .env never ship). Falls back to a filtered copy if not a git tree.
  TMP_DIR=$(mktemp -d); trap 'rm -rf "$TMP_DIR"' EXIT
  ZIP="$TMP_DIR/source.zip"
  if git -C "$ROOT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    SHA=$(git -C "$ROOT" rev-parse --short HEAD)
    [ -z "$(git -C "$ROOT" status --porcelain)" ] || warn "working tree is dirty — commit first for a reproducible deploy"
    git -C "$ROOT" archive --format=zip -o "$ZIP" HEAD
  else
    die "not a git checkout — clone with git so .gitignore is respected during packaging"
  fi
  SOURCE_KEY="source/$(date -u +%Y%m%dT%H%M%SZ)-${SHA:-nogit}.zip"
  aws s3 cp "$ZIP" "s3://$DEPLOY_BUCKET/$SOURCE_KEY" --no-progress >/dev/null
  ok "uploaded s3://$DEPLOY_BUCKET/$SOURCE_KEY"

  # Create/update the CodeBuild project and run the build.
  # [INSERT] Pass project parameters to the build as environmentVariables (names the buildspec
  # and deploy_steps.sh read). Never put secrets in plaintext here — use SSM/Secrets Manager
  # parameter-store references in the environmentVariables, or have the build fetch them.
  ENVIRONMENT="{\"type\":\"LINUX_CONTAINER\",\"image\":\"$CODEBUILD_IMAGE\",\"computeType\":\"BUILD_GENERAL1_MEDIUM\",\"privilegedMode\":false,\"environmentVariables\":[{\"name\":\"STACK_NAME\",\"value\":\"$STACK_NAME\"},{\"name\":\"AWS_REGION\",\"value\":\"$REGION\"}]}"
  SOURCE="{\"type\":\"S3\",\"location\":\"$DEPLOY_BUCKET/$SOURCE_KEY\",\"buildspec\":\"buildspec.yml\"}"
  LOGS_CONFIG="{\"cloudWatchLogs\":{\"status\":\"ENABLED\",\"groupName\":\"$LOG_GROUP\",\"streamName\":\"build\"}}"
  if aws codebuild batch-get-projects --names "$PROJECT_NAME" --query 'projects[0].name' --output text 2>/dev/null | grep -q "$PROJECT_NAME"; then
    aws codebuild update-project --name "$PROJECT_NAME" --service-role "$ROLE_ARN" \
      --environment "$ENVIRONMENT" --source "$SOURCE" --logs-config "$LOGS_CONFIG" >/dev/null
  else
    aws codebuild create-project --name "$PROJECT_NAME" --service-role "$ROLE_ARN" \
      --artifacts '{"type":"NO_ARTIFACTS"}' \
      --environment "$ENVIRONMENT" --source "$SOURCE" --logs-config "$LOGS_CONFIG" >/dev/null
  fi
  BUILD_ID=$(aws codebuild start-build --project-name "$PROJECT_NAME" --query 'build.id' --output text)
  info "CodeBuild started: $BUILD_ID — streaming logs in CloudWatch group $LOG_GROUP"
  # [INSERT] Poll aws codebuild batch-get-builds until the build completes, stream/tail the
  # CloudWatch logs, and fail this script if the build fails.
fi

# ===========================================================================
# 5. Post-deploy (local operator steps, optional)
# ===========================================================================
# [INSERT] Steps that must run from the operator's machine after the stack is up — e.g. a
# first-admin bootstrap, a media/content upload, or a smoke test against the deployed URL.
# Keep each idempotent.

# ===========================================================================
# 6. Summary
# ===========================================================================
# [INSERT] Print the stack outputs the customer needs (API URL, auth IDs, frontend URL) via
# `aws cloudformation describe-stacks --stack-name "$STACK_NAME" --query 'Stacks[0].Outputs'`.
ok "Done. Stack outputs:"
aws cloudformation describe-stacks --stack-name "$STACK_NAME" \
  --query 'Stacks[0].Outputs[].{Key:OutputKey,Value:OutputValue}' --output table 2>/dev/null \
  || warn "no outputs yet (stack may still be deploying via CodeBuild)"
