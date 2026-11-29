# ADR-0006: DNS switches callers; database writer switches first

- Status: Accepted (blueprint)
- ID: D6
- Date: 2025-11-17

## Context

Callers follow DNS. The new app must not serve shoppers while it still writes to colo PostgreSQL, and must not serve them until the row check passes. **DNS — not “Terraform applied” — is the success signal for callers.**

## Decision

Lower DNS TTL to 60 seconds before Sunday. Private DNS for `archiv` moves only after archive proofs. For `storefront`: lag zero → row check → sequence alignment → manual prod sync → `GET /health` 200 from those pods → then public DNS. A failed proof stops that workload and leaves its DNS on colo.

## Rollback

- `archiv` (30 min): point private DNS back at colo; stop and keep cutover instance.
- `storefront` (15 min): scale prod to 0 → stop DMS → point DNS at colo VM → revert Git digest pin. Rows written to RDS after the switch are not copied back (RBK-4).

## Links

- [cutover note](../guides/cutover.md) · [architecture §3](../architecture.md) · [deployment](../guides/deployment.md)
- Setup: [11 Sunday window](../guides/setup/11-sunday-window.md), [12 rollback](../guides/setup/12-rollback.md)
