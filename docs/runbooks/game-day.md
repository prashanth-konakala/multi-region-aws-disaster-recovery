# Runbook: DR game day (practice drill)

A game day is a scheduled rehearsal. The goal is to find the gaps in
a calm afternoon instead of during a real outage.

## Before

- [ ] Pick a non-production environment that mirrors the real setup.
- [ ] Agree scope: DNS failover only, or full data promotion too?
- [ ] Assign roles: incident commander, operator, observer/scribe.
- [ ] Announce the window to anyone who might be paged by the drill.
- [ ] Snapshot current state (counts, lag, capacity) as the baseline.

## During

1. Simulate primary failure (for example, make the primary health
   check fail or scale the primary service to zero in the drill env).
2. Follow `failover.md` exactly as written. Note every step that is
   unclear, missing, or wrong — that list is the real output.
3. Measure: detect, decide, traffic shift, full capacity, data lag.
4. Run user-journey verification in the secondary region.
5. Practise failback with `failback.md`.

## After

- [ ] Compare measured RTO/RPO with targets (`docs/rto-rpo.md`).
- [ ] Turn every friction point into a ticket or a runbook edit.
- [ ] Share a short summary with stakeholders: what worked, what
      did not, what changes before the next drill.
- [ ] Schedule the next game day (quarterly is a good default).

## Safety rules

- Never drill against production without explicit approval and a
  rollback plan.
- Stop the drill immediately if real user impact appears.
- Blameless by design: you are testing the system and the docs,
  not the people.
