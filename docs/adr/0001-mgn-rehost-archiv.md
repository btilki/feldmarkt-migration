# ADR-0001: Rehost `archiv` with MGN

- Status: Accepted (blueprint)
- ID: D1
- Date: 2025-11-17

## Context

`archiv` is an internal archive for two people. Value sits in the installed systemd service and the 40 GB disk at `/var/lib/feldmarkt`. The colo contract is ending. Containerizing the archive would rewrite paths, the export job, and the unit file in the same weekend as the move.

## Decision

Rehost `archiv` to private EC2 in `eu-central-1` with MGN. Keep the service, port 8443, and the data disk as they are. Operators use Systems Manager only — no public SSH.

## Consequences

- Positive: Lift as-is; test instance before Sunday; cutover instance in the window.
- Negative: Machine shape stays a VM; not on the EKS paved road.
- Out of scope: Do not containerize `archiv`. Do not rebuild by hand on a fresh AMI. Do not manage it with Ansible as day-2 estate config. Colo copy stays powered through seven-day hypercare (RBK-2).

## Links

- [requirements](../guides/requirements.md) TGT-1, TGT-3, SEC-1, SEC-2
- Setup: [05 wave 1](../guides/setup/05-wave1-archiv-landing.md), [06 MGN replicate](../guides/setup/06-mgn-replicate-archiv.md)
