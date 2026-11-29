# ADR-0008: Ansible for migration runbooks only

- Status: Accepted (blueprint)
- ID: D8
- Date: 2025-11-17

## Context

Cutover order is already named in prose. Encoding prep, freeze, proofs, and validate as assert-heavy playbooks makes the operator path repeatable without changing who owns replication or deploy.

## Decision

Ansible under `ansible/` prepares colo, asserts preflight, freezes writes, collects evidence, validates the MGN cutover instance (check-only), and checks that colo can still accept rollback. Operators run playbooks from a control host that reaches colo over the VPN.

MGN still rehosts `archiv`. DMS still copies PostgreSQL. CI and Argo CD still own the image path. Ansible is **not** day-2 estate management.

## Consequences

- Positive: Single checklist for Sunday; CI can lint playbooks without reaching colo or AWS.
- Out of scope: Rebuild `archiv` on a fresh AMI; replace MGN or DMS; users/SSH/monitoring agents on cutover EC2; turning colo off (wave 3 stays description only).

## Links

- [ansible/README.md](../../ansible/README.md) · runbooks: [docs/runbooks/](../runbooks/README.md)
- Setup topics that call playbooks: 02, 10, 11, 12
