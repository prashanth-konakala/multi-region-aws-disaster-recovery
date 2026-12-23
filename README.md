# Multi-Region AWS Disaster Recovery

**In plain English:** how to keep an online service running even if one whole cloud location fails, by running it in more than one place and practising how to switch over.

> Status: learning/portfolio case study in progress. It explains an approach and results from my public profile; it is not production code and contains no internal employer details.

## Why it matters

If a service lives in only one place, one failure can take it offline for everyone. Spreading it across regions (separate AWS locations around the world) means users can be sent to a healthy copy instead.

## The problem

- A single-region service is a single point of failure
- Incidents took too long to detect, decide on and recover from
- Teams need a clear, agreed definition of "healthy" before an incident happens

## The approach

1. **Run in multiple regions** so traffic can move if one region has problems.
2. **Measure health with SLOs and SLIs** — simply put, agreed targets (for example, "99.99% of requests succeed") and the measurements that show whether the target is being met.
3. **Automate failover** (switching to the backup region) and rehearse it, so it is routine rather than improvised.
4. **Improve incident management** with clear alerts, runbooks (step-by-step recovery guides) and post-incident reviews.

## Tools, explained simply

- **AWS** — Amazon's cloud, where the service runs in several regions
- **Route 53** — the traffic director that sends users to a healthy region
- **Terraform** — describes infrastructure in code so every region is built the same way
- **Dynatrace / Splunk** — monitoring tools that spot problems and help find the cause

## How it flows

```text
Users -> Route 53 (traffic director) -> Region A (primary)  -> service
                                     -> Region B (standby)  -> service
Health checks watch both regions. If Region A fails, traffic moves to Region B.
```

## Results (from my public profile)

- **99.99% uptime** across a multi-region AWS platform
- **MTTR reduced by 30%** — MTTR means "mean time to recover": incidents were fixed about a third faster

## Roadmap

- [x] Case-study write-up
- [ ] Example multi-region architecture diagram
- [ ] Sample SLO/SLI definitions and alert rules
- [ ] Failover runbook template
- [ ] Terraform examples (clearly marked placeholders)

## Author

Prashanth Konakala — DevOps & Site Reliability Engineer

- GitHub: https://github.com/prashanth-konakala
- LinkedIn: https://www.linkedin.com/in/prashanth-konakala-15929962
