#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# [INSERT_PROJECT_NAME] — tear down the deployment.
#
# By default this deletes the CloudFormation stack and the deploy tooling, but KEEPS
# resources marked RemovalPolicy.RETAIN (user data: DynamoDB tables, Cognito user pool,
# data buckets — see standards/backend.md). Pass --purge-data to also delete the retained
# resources. Retained resources are discovered BEFORE the stack is deleted (so they're known
# by physical id), with a name-prefix fallback for re-runs after the stack is already gone.
#
#   ./destroy.sh [--region REGION] [--purge-data] [--keep-tooling] [--dry-run]
#
# bash + AWS CLI v2 only.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

STACK_NAME="[INSERT_STACK_NAME]"
PROJECT_NAME="[INSERT_PROJECT_SLUG]-deploy"
ROLE_NAME="[INSERT_PROJECT_SLUG]-codebuild-deploy"
LOG_GROUP="/[INSERT_PROJECT_SLUG]/deploy"

PURGE=false KEEP_TOOLING=false DRY_RUN=false REGION=""
usage() {
  cat <<'USAGE'
[INSERT_PROJECT_NAME] teardown.

Usage: ./destroy.sh [options]
  --region REGION   target region (default: AWS_REGION / profile region / us-east-1)
  --purge-data      ALSO delete RETAINed resources (DynamoDB, Cognito, data buckets).
                    This is irreversible and destroys user data.
  --keep-tooling    leave the CodeBuild project, IAM role, source bucket, log group in place
  --dry-run         print the plan (DELETE vs KEEP), then stop
  --help            this text
USAGE
}
while [ $# -gt 0 ]; do
  case "$1" in
    --region) REGION="${2:?--region needs a value}"; shift 2 ;;
    --purge-data) PURGE=true; shift ;;
    --keep-tooling) KEEP_TOOLING=true; shift ;;
    --dry-run) DRY_RUN=true; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "unknown argument: $1 (see --help)" >&2; exit 2 ;;
  esac
done

info() { printf '\033[36m•\033[0m %s\n' "$*"; }
ok()   { printf '\033[32m✓\033[0m %s\n' "$*"; }
warn() { printf '\033[33m!\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[31m✗ %s\033[0m\n' "$*" >&2; exit 1; }
stack_status() { aws cloudformation describe-stacks --stack-name "$1" --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo ABSENT; }

# ===========================================================================
# 1. Identity
# ===========================================================================
IDENT=$(aws sts get-caller-identity --query '[Account,Arn]' --output text) || die "AWS credentials not configured."
ACCOUNT=$(echo "$IDENT" | cut -f1)
REGION="${REGION:-${AWS_REGION:-$(aws configure get region 2>/dev/null || echo us-east-1)}}"
DEPLOY_BUCKET="[INSERT_PROJECT_SLUG]-deploy-${ACCOUNT}-${REGION}"
info "Account $ACCOUNT, region $REGION"

# ===========================================================================
# 2. Discover RETAINed resources (read-only) — BEFORE the stack is deleted
# ===========================================================================
# [INSERT] From the stack outputs / resources, capture the physical ids of every RETAINed
# resource (DynamoDB tables, Cognito user pool, data buckets). On --purge-data, add a
# name-prefix fallback (e.g. tables starting with "$STACK_NAME-") so a re-run after the stack
# is gone can still find orphans. Collect them into arrays/vars for the plan and purge below.
STACK_STATUS=$(stack_status "$STACK_NAME")

# ===========================================================================
# 3. Plan + typed confirmation
# ===========================================================================
echo
echo "  Will DELETE:"
echo "    - CloudFormation stack $STACK_NAME (status $STACK_STATUS)"
[ "$KEEP_TOOLING" != "true" ] && echo "    - deploy tooling: CodeBuild $PROJECT_NAME, IAM role $ROLE_NAME, bucket $DEPLOY_BUCKET, log group $LOG_GROUP"
if [ "$PURGE" = "true" ]; then
  echo "    - RETAINed data resources (DynamoDB, Cognito user pool, data buckets) — IRREVERSIBLE"
else
  echo
  echo "  Will KEEP (RemovalPolicy.RETAIN — user data; delete with --purge-data):"
  echo "    - DynamoDB tables, Cognito user pool, data buckets"
fi
echo
echo "  Never touched: the CDKToolkit bootstrap stack, and anything not part of this project."
echo
[ "$DRY_RUN" = "true" ] && { ok "dry run complete — nothing deleted"; exit 0; }
if [ "$PURGE" = "true" ]; then
  read -rp "Type 'delete all data' to confirm (account $ACCOUNT): " C; [ "$C" = "delete all data" ] || { info "cancelled"; exit 0; }
else
  read -rp "Type 'destroy' to confirm (account $ACCOUNT): " C; [ "$C" = "destroy" ] || { info "cancelled"; exit 0; }
fi

# ===========================================================================
# 4. Delete the stack
# ===========================================================================
if [ "$STACK_STATUS" != "ABSENT" ]; then
  info "Deleting stack $STACK_NAME"
  aws cloudformation update-termination-protection --no-enable-termination-protection --stack-name "$STACK_NAME" >/dev/null 2>&1 || true
  [ "$STACK_STATUS" = "DELETE_IN_PROGRESS" ] || aws cloudformation delete-stack --stack-name "$STACK_NAME"
  info "waiting for stack deletion (CloudFront distributions can take 10-20 min)"
  aws cloudformation wait stack-delete-complete --stack-name "$STACK_NAME" 2>/dev/null || true
  # On DELETE_FAILED, retry retaining the failed resources so teardown completes; list them
  # for manual cleanup. [INSERT] handle per project if specific resources are known to stick.
  [ "$(stack_status "$STACK_NAME")" = "ABSENT" ] && ok "stack deleted" || warn "stack not fully deleted — see CloudFormation → Events"
fi

# ===========================================================================
# 5. Purge RETAINed resources (only with --purge-data)
# ===========================================================================
if [ "$PURGE" = "true" ]; then
  warn "purging retained data resources"
  # [INSERT] For each retained bucket: empty ALL object versions + delete markers (versioned
  # buckets need delete-objects over list-object-versions), then delete the bucket. For each
  # DynamoDB table: disable deletion protection, then delete. For the Cognito pool: delete.
  # Guard every deletion against a name allowlist so you can never delete an unrelated resource.
  :
fi

# ===========================================================================
# 6. Remove deploy tooling
# ===========================================================================
if [ "$KEEP_TOOLING" != "true" ]; then
  aws codebuild delete-project --name "$PROJECT_NAME" >/dev/null 2>&1 || true
  aws iam detach-role-policy --role-name "$ROLE_NAME" --policy-arn arn:aws:iam::aws:policy/AdministratorAccess >/dev/null 2>&1 || true
  aws iam delete-role --role-name "$ROLE_NAME" >/dev/null 2>&1 || true
  aws s3 rb "s3://$DEPLOY_BUCKET" --force >/dev/null 2>&1 || true
  aws logs delete-log-group --log-group-name "$LOG_GROUP" >/dev/null 2>&1 || true
  ok "deploy tooling removed"
fi

# ===========================================================================
# 7. Summary
# ===========================================================================
ok "Teardown complete for $STACK_NAME in $ACCOUNT/$REGION."
[ "$PURGE" = "true" ] || info "Retained data resources were kept. Re-run with --purge-data to delete them."
