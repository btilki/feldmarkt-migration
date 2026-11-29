# Operations

Day-2 and cutover operations for this **migration blueprint**. Nothing here has been applied to a cloud account.

For step-by-step Sunday actions, use [setup 10–13](guides/setup/README.md) and [runbooks](runbooks/README.md). Ansible owns prep / freeze / proofs / validate — not day-2 estate management ([ADR-0008](adr/0008-ansible-migration-runbooks.md)).

Related: [architecture](architecture.md) · [security](security.md) · [deployment](guides/deployment.md).

## What “day-2” means here

| Topic | How it works |
|-------|----------------|
| Who deploys `storefront` | Argo CD from Git; **CI never** changes the cluster |
| Who rehosts `archiv` | MGN; Terraform only shapes landing network/IAM |
| Migration automation | Ansible runbooks under `ansible/` |
| After wave 3 | Instance stays private; users use Systems Manager port forwarding |

This repo does **not** encode ongoing config management of the cutover EC2 (users, SSH hardening, monitoring agents).

## Hypercare (seven days)

After a successful DNS go:

- Colo VMs, colo PostgreSQL, and the VPN stay up for rollback.
- RDS is the production writer for `storefront` if that go was recorded.
- Callers are not sent to both sides.
- Record start/end in the [cutover note](guides/cutover.md).

Wave 3 (remove colo + VPN) waits until hypercare ends with no open rollback. There is no wave 3 code in this repository.

## Rollback

Prefer the ordered steps in [setup 12](guides/setup/12-rollback.md) and [runbooks/rollback.md](runbooks/rollback.md).

| Situation | Short action |
|-----------|--------------|
| `archiv` no-go or rollback | Private DNS → colo; stop and keep cutover EC2 |
| `storefront` no-go after sync | Scale prod to 0; stop DMS; leave public DNS on colo |
| `storefront` rollback after go | Scale prod to 0 → stop DMS → DNS → colo → revert digest pin |
| Database rollback | Point app at colo PostgreSQL; post-switch RDS rows are not recovered |

## Design takeaways (folded)

Useful corrections from designing this blueprint (not a lived postmortem):

- Prod health cannot gate sync if pods only exist after sync. Order is row check → sequences → manual prod sync → health → DNS.
- DMS defaults would drop schema and truncate LOBs — use `DO_NOTHING`, full LOB, validation on, schema-only load first.
- Digest CI must keep the `sha256:` field from `docker push`, not the size token on that line.
- Rollback must scale prod to 0 and stop DMS before DNS returns to colo.
- Separate nonprod and prod RDS security groups; do not share the node group.

## Limits for a lived run

- Placeholders remain until real inventory and landing-zone IDs exist.
- VPN is required and not Terraform here.
- Wave 3 stays description only.
- Proof today is CI lint/digest and local validate — not a Sunday gallery.
