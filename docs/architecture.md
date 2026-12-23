# Architecture

```text
                         Route 53 (failover routing)
                        /                           \
            health check OK                   health check fails
                  |                                   |
                  v                                   v
      +------------------------+          +------------------------+
      | Primary region         |          | Secondary region       |
      | ALB -> ECS service     |          | ALB -> ECS service     |
      | (full desired count)   |          | (pilot-light count)    |
      +------------------------+          +------------------------+
                  |                                   ^
                  +---- S3 replication ---------------+
                  +---- AWS Backup cross-region copy--+
                  +---- DB replication (your engine) -+
```

## Components

- **Regional stack module** — the same VPC/ALB/ECS shape in each region,
  so failover does not depend on two hand-maintained snowflakes.
  This skeleton keeps the module intentionally small (VPC, ALB, ECS
  cluster/service, log group); extend it with your real service or
  compose it with a fuller ECS platform module.
- **Route 53 failover** — PRIMARY/SECONDARY records for the same name.
  The primary record is tied to a health check against the primary ALB;
  when it fails, DNS answers with the secondary ALB.
- **S3 replication** — versioned buckets with cross-region replication
  for objects/files.
- **AWS Backup** — scheduled backups with a cross-region copy action,
  so restore points exist even if the primary region is unavailable.
- **Database** — engine-specific and deliberately left as a documented
  integration point: Aurora Global Database, RDS cross-region read
  replica, or DynamoDB global tables are the usual choices. Pick based
  on your RPO (see `rto-rpo.md`) and wire the endpoint into the
  regional stack's environment variables.

## Traffic behaviour during failover

- DNS TTL is kept low (60s) so clients pick up the change quickly,
  but some resolvers cache longer — expect a gradual shift, not a flip.
- In-flight requests to the primary region will fail; clients should
  retry with backoff.
- Scale the secondary service up as part of the failover runbook;
  pilot-light capacity is for correctness first, load second.

## What this skeleton does not do

- It does not replicate your database for you (engine choice matters).
- It does not move stateful sessions; keep sessions stateless or
  store them in a replicated store.
- It does not replace incident communication: status page, support
  macros, and stakeholder updates live in the runbooks.
