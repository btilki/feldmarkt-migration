# ADR-0004: Replatform PostgreSQL to RDS with DMS

- Status: Accepted (blueprint)
- ID: D4
- Date: 2025-11-17

## Context

Shop data lives in PostgreSQL on the `storefront` VM. Leaving it there keeps colo in the production path after the JAR moves. A dump only inside the Sunday window lengthens the freeze.

## Decision

Move to private RDS PostgreSQL with DMS. Same major version, same schema. Apply a schema-only copy to prod RDS before the task starts. Task uses `DO_NOTHING` table preparation, full LOB mode, and row validation. Replication runs over the site-to-site VPN before Sunday. In the window: freeze writes, lag to zero, row check, set sequences from colo, then manual prod sync.

## Consequences

- Positive: Continuous copy shortens freeze; schema preserved.
- Negative: Post-switch RDS writes are not copied back on rollback (RBK-4).
- Out of scope: Second database, engine change, schema rewrite, public RDS, passwords in Git.

## Links

- [ADR-0006](0006-dns-caller-switch.md) · [requirements](../guides/requirements.md) TGT-6, TGT-7, SEC-3, SEC-4, SEC-5
- Setup: [07 wave 2](../guides/setup/07-wave2-rds-dms-ecr.md), [08 schema and DMS](../guides/setup/08-schema-start-dms.md)
