# Getting started

Short path to understand and later apply this **migration blueprint**. Nothing here has been applied to a cloud account.

**Full operator order:** [`docs/guides/setup/`](setup/README.md) topics **01 → 13**. This page is the overview; setup has the CLI details.

Optional: why the work was ordered that way — [implementation plan](implementation-plan.md) (wave map only; not a rebuild guide).

## Prerequisites

| Need | Notes |
|------|--------|
| AWS account + existing landing zone | VPC, EKS, Argo CD, ALB, ClusterSecretStore — not created by this repo |
| Colo access | Two Ubuntu VMs; site-to-site VPN (CLI; no Terraform in this repo) |
| CLI tools | Terraform ≥ 1.9, Ansible ≥ 2.15, AWS CLI v2, Helm 3, `psql`, Session Manager plugin |
| Local checks | Root [`Makefile`](../../Makefile) — `make help`, `make lint`, `make docs-check` (no apply, no deploy) |

## Bootstrap order (summary)

1. [01 Prerequisites](setup/01-prerequisites.md)
2. [02 Inventory / colo prep](setup/02-inventory-colo-prep.md)
3. [03 Placeholders](setup/03-placeholders.md)
4. [04 VPN](setup/04-site-to-site-vpn.md)
5. [05–06 Wave 1 + MGN](setup/05-wave1-archiv-landing.md)
6. [07–08 Wave 2 + DMS](setup/07-wave2-rds-dms-ecr.md)
7. [09 Digests on existing EKS](setup/09-storefront-dev-stage.md)
8. [10–11 Sunday](setup/10-sunday-prewindow.md)
9. [12 Rollback](setup/12-rollback.md) / [13 Hypercare](setup/13-hypercare-wave3.md)

Index: [setup/README.md](setup/README.md). Main cutover rule: [ADR-0006](../adr/0006-dns-caller-switch.md).

## Related

- Story: [scenario](scenario.md) · Checks: [requirements](requirements.md)
- System map: [architecture](../architecture.md)
- Promote / Sunday: [deployment](deployment.md)
