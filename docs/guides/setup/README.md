# Setup — apply-later ledger

Ordered rebuild / apply path for this **migration blueprint**. Nothing in this repository has been applied to a cloud account.

Follow topics **01 → 13**. Sunday results go in the [cutover note](../cutover.md). Phase map (not a second install novel): [implementation plan](../implementation-plan.md).

| # | Topic |
|---|--------|
| 01 | [Prerequisites and landing zone](01-prerequisites.md) |
| 02 | [Inventory and colo prep](02-inventory-colo-prep.md) |
| 03 | [Fill the placeholders](03-placeholders.md) |
| 04 | [Site-to-site VPN](04-site-to-site-vpn.md) |
| 05 | [Wave 1: archiv landing](05-wave1-archiv-landing.md) |
| 06 | [Replicate archiv with MGN](06-mgn-replicate-archiv.md) |
| 07 | [Wave 2: RDS, DMS, ECR](07-wave2-rds-dms-ecr.md) |
| 08 | [Schema-only load, start DMS](08-schema-start-dms.md) |
| 09 | [storefront digests on existing EKS](09-storefront-dev-stage.md) |
| 10 | [Sunday before 02:00 CET](10-sunday-prewindow.md) |
| 11 | [Sunday window](11-sunday-window.md) |
| 12 | [Rollback of a go](12-rollback.md) |
| 13 | [Hypercare and wave 3](13-hypercare-wave3.md) |

Hard rule: **DNS** is the caller switch only after proofs — not “Terraform applied.” **CI never deploys**; Argo CD reconciles on the existing landing zone.

Ansible playbooks: [ansible/README.md](../../../ansible/README.md). Lean incident pages: [runbooks](../../runbooks/README.md).
