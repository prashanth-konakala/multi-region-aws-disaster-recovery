#!/usr/bin/env bash
# Read-only check that recent AWS Backup recovery points exist.
# Usage: AWS_REGION=us-east-1 ./scripts/backup-verify.sh <backup-vault-name> [max-age-hours]
set -eu

VAULT="${1:?Usage: $0 <backup-vault-name> [max-age-hours]}"
MAX_AGE_HOURS="${2:-36}"
REGION="${AWS_REGION:-us-east-1}"

command -v aws >/dev/null || { echo "aws CLI not found" >&2; exit 2; }

echo "Listing recovery points in vault '$VAULT' ($REGION)..."
aws backup list-recovery-points-by-backup-vault \
  --region "$REGION" \
  --backup-vault-name "$VAULT" \
  --query "RecoveryPoints[?Status=='COMPLETED'].[RecoveryPointArn,CreationDate]" \
  --output table

echo "Verify the newest COMPLETED point is younger than ${MAX_AGE_HOURS}h."
echo "Reminder: existence is not a restore test. See docs/runbooks/backup-restore.md"
