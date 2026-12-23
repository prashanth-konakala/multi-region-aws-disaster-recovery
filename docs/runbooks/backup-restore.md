# Runbook: Backup and restore

Backups cover a different failure than failover: accidental deletion,
corruption, or ransomware. Replication faithfully copies mistakes;
backups let you go back in time.

## What is backed up here

- AWS Backup plan with daily backups and cross-region copy
  (see `terraform/storage.tf`).
- S3 versioning on both buckets, so overwritten/deleted objects can
  be recovered within the retention window.

## Restore procedure (general)

1. Identify the restore point: last known-good time, before the
   corrupting event. When unsure, restore to a side location first.
2. Restore into an isolated target (new bucket / new database
   instance / staging account) — never overwrite production blindly.
3. Validate: counts, checksums, application smoke tests against the
   restored copy.
4. Cut over deliberately (swap endpoints/buckets) with a rollback path.
5. Record restore duration; compare with your RTO.

## Verification cadence

- Weekly: `scripts/backup-verify.sh` checks recent recovery points exist.
- Quarterly: perform a real restore drill into an isolated target and
  time it. Update this runbook with what you learned.
- After any backup policy change: run a restore drill before trusting it.

## Retention guidance

Keep enough history to cover slow-discovery problems (for example,
daily points for 35 days plus monthly points for a year), balanced
against cost and data-retention obligations. Document the choice.
