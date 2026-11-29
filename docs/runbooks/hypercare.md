# Runbook — hypercare

Hypercare starts at the later of the two go times (or the only go if one workload was a no-go). It ends seven days later.

| Keep on | Role |
|---------|------|
| Colo VMs + colo PostgreSQL | Rollback target |
| Site-to-site VPN | Archive users + residual replication path |
| RDS | Production writer if `storefront` went |

If the prod secret version changes, roll prod after External Secrets has updated `storefront-db-prod`.

Wave 3 (delete VPN, power off colo) is **not** part of this window. See [setup 13](../guides/setup/13-hypercare-wave3.md).
