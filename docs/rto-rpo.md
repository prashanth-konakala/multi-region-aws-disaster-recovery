# RTO and RPO, in plain English

Two questions decide your whole DR design:

- **RTO (Recovery Time Objective):** How long can the service be down?
  "We must be back within 30 minutes."
- **RPO (Recovery Point Objective):** How much data can we lose?
  "We can lose at most 5 minutes of orders."

Tighter targets cost more, because the secondary region must be warmer
and data must replicate faster. Pick targets per workload, not one
number for everything.

## Worked examples

| Workload | Example RTO | Example RPO | Fitting strategy |
| --- | --- | --- | --- |
| Internal reporting | 24 hours | 24 hours | Backup & restore |
| Customer web app | 1 hour | 15 minutes | Pilot light |
| Checkout / payments | 15 minutes | ~1 minute | Warm standby |
| Global consumer API | ~0 | ~0 | Active/active |

## How the choices map to this repo

- **RPO** is set by replication: S3 replication lag, backup frequency,
  and your database replication mode. Measure actual lag; do not assume.
- **RTO** is set by detection time (health-check interval x threshold),
  DNS TTL, secondary scale-up time, and human decision time. The
  runbooks exist to shrink the human part.
- `secondary_desired_count` trades cost against RTO directly:
  `0-1` is pilot light, near-primary counts are warm standby.

## Setting your targets

1. List the user-visible journeys (sign in, checkout, search).
2. For each, ask: what breaks, and what does an hour of downtime cost?
3. Write the RTO/RPO down with an owner and a review date.
4. Prove it with a game day; an unmeasured target is a guess.
5. Revisit after major architecture or traffic changes.

## Measuring

Track these in every drill and incident:

- Time to detect, time to decide, time to shift traffic, time to
  full capacity in the secondary region.
- Replication lag at the moment of failover (your real RPO).
- Any manual steps that were unclear — fix the runbook, not the person.
