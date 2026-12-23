# Multi-Region AWS Disaster Recovery

A practical skeleton for surviving the loss of an AWS region — and, just as
importantly, the runbooks and checks that make recovery a rehearsed routine
instead of an improvisation.

In plain English: your application normally runs in one region (primary).
A second region (secondary) keeps copies of your data and enough
infrastructure ready to take over. If the primary region becomes unhealthy,
DNS (Route 53) sends users to the secondary. When the primary recovers,
you fail back in a controlled way.

## What is included

- **Terraform skeleton** (`terraform/`) with aliased providers for two
  regions, a reusable regional stack module, Route 53 failover records
  with health checks, S3 cross-region replication, and AWS Backup plans
  with cross-region copy.
- **RTO / RPO guide** (`docs/rto-rpo.md`) — how to pick recovery targets
  and what each strategy costs.
- **Runbooks** (`docs/runbooks/`) — failover, failback, backup restore,
  and a game-day (practice drill) checklist.
- **Scripts** (`scripts/`) — read-only health and backup checks you can
  run before, during, and after an incident.
- **CI** — Terraform fmt/validate/TFLint plus script syntax checks.
  CI never applies changes and needs no AWS credentials.

## Strategies at a glance

| Strategy | Secondary region | Typical RTO | Typical RPO | Cost |
| --- | --- | --- | --- | --- |
| Backup & restore | Backups only | Hours | Hours | Lowest |
| Pilot light | Data replicated, minimal compute | Tens of minutes | Minutes | Low |
| Warm standby | Scaled-down full stack running | Minutes | Minutes or less | Medium |
| Active/active | Full traffic in both regions | Near zero | Near zero | Highest |

This repo implements a **pilot-light / warm-standby ready** skeleton:
data is replicated continuously, the secondary stack exists, and
`secondary_desired_count` controls how warm it runs. Start small,
measure a real failover in a game day, then decide how warm you need to be.

## Quick start

> Creates real AWS resources and can incur cost in two regions.
> Review the plan, use a sandbox account while learning, and destroy
> resources you no longer need.

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit: regions, domain name, hosted zone ID, image, bucket names.
terraform init
terraform plan
terraform apply
```

Then rehearse: follow [the game-day runbook](docs/runbooks/game-day.md)
in a non-production environment before you ever need this for real.

## Repository layout

```text
.
├── terraform/
│   ├── main.tf            # providers + both regional stacks
│   ├── route53.tf         # failover DNS + health checks
│   ├── storage.tf         # S3 replication + AWS Backup
│   ├── variables.tf
│   ├── outputs.tf
│   └── modules/
│       └── regional-stack/
├── docs/
│   ├── architecture.md
│   ├── rto-rpo.md
│   └── runbooks/
│       ├── failover.md
│       ├── failback.md
│       ├── backup-restore.md
│       └── game-day.md
└── scripts/
    ├── health-check.sh
    ├── backup-verify.sh
    └── failover-check.py
```

## Principles

1. **Data first.** Compute is replaceable; unreplicated data is not.
2. **Automate detection, rehearse decisions.** Health checks can move DNS,
   but people should practise the surrounding steps.
3. **Failback is part of the design**, not an afterthought.
4. **Test restores.** A backup that has never been restored is a hope,
   not a backup.
5. **No secrets in git.** Real `terraform.tfvars` files stay local.

## License

MIT — see [LICENSE](LICENSE).
