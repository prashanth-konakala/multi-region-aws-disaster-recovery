# Runbook: Failback to the primary region

Failback is a planned change, not a race. Do it in a quiet window,
after the primary region is demonstrably healthy.

## Preconditions

- [ ] Primary region healthy for an agreed observation period
      (for example, several hours of green health checks).
- [ ] Root cause understood well enough that failback will not re-trigger it.
- [ ] Change window and rollback owner agreed.

## Steps

1. **Re-sync data secondary -> primary.** Reverse replication direction
   for the database and confirm S3 replication has caught up.
   Verify row/object counts or checksums on critical data.
2. **Warm the primary.** Scale the primary service to full count and
   confirm health behind its ALB using a test hostname.
3. **Freeze writes briefly if your data layer requires it**, or use
   your engine's switchover procedure. Keep the freeze as short as
   possible and communicate it.
4. **Shift DNS back** by restoring the PRIMARY record health; watch
   Route 53 answers and traffic graphs as clients migrate.
5. **Verify like a user** (same checks as the failover runbook).
6. **Restore normal replication direction** and backup schedules.
7. **Scale the secondary back** to pilot-light size.
8. **Close the loop:** update the incident timeline, RTO/RPO actuals,
   and any runbook gaps found.

## Rollback

If error rates rise after DNS shifts, re-point traffic to the
secondary (it is still warm) and return to step 1 in the next window.
