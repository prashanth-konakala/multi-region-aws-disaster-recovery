# Runbook: Failover to the secondary region

Use when the primary region is impaired and the service is down or
degraded beyond your RTO. Route 53 may already have moved DNS; this
runbook covers the human steps around that automation.

## 0. Decide (target: minutes, not hours)

- [ ] Confirm impact: dashboards, synthetic checks, cloud provider status.
- [ ] Run `scripts/health-check.sh` against both regional endpoints.
- [ ] Incident commander declares failover and starts the timeline log.
- [ ] Post the first status update (what users see, what you are doing).

## 1. Protect the data

- [ ] Note current replication lag (database + S3). This is your real RPO.
- [ ] If the primary is partially alive, stop writes there first
      (maintenance mode / revoke write credentials) to avoid split-brain.
- [ ] Promote the secondary database/replica per your engine's procedure.

## 2. Bring the secondary up to full strength

- [ ] Scale the secondary service to primary capacity
      (`secondary_desired_count`, then `terraform apply`, or scale via
      the ECS console/CLI during the incident and reconcile later).
- [ ] Confirm tasks are healthy behind the secondary ALB.
- [ ] Verify scheduled jobs / workers run in exactly one region.

## 3. Shift traffic

- [ ] Confirm Route 53 answers with the secondary record
      (`scripts/failover-check.py --domain app.example.com`).
- [ ] If DNS has not moved, check the health check status; as a last
      resort, update the record manually and note it for reconciliation.
- [ ] Watch error rate, latency, and saturation in the secondary region.

## 4. Verify like a user

- [ ] Sign in, run the top 3 user journeys, place a test order if safe.
- [ ] Check background jobs, emails/webhooks, and third-party callbacks.
- [ ] Confirm alerting now watches the secondary region as primary.

## 5. Communicate and record

- [ ] Status update: service restored, any data-loss window stated plainly.
- [ ] Record detection/decision/traffic-shift times for the RTO review.
- [ ] Open follow-ups: root cause, runbook fixes, failback plan.
