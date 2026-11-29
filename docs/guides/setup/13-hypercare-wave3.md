# 13 — Hypercare and wave 3

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Keep colo and VPN for seven days, then remove them after a clean hypercare. Wave 3 has no code in this repository.

## Steps

Leave the colo machines, colo PostgreSQL, and the VPN up for seven days. RDS is the writer for `storefront` if that go line was written.

If the prod secret version changes, roll the deployment after External Secrets has updated `storefront-db-prod`.

After those seven days with no open rollback, delete the site-to-site VPN and power off the colo machines. This repository has no code for that deletion.

The two archive users then reach the private instance with the Session Manager plugin:

```bash
aws ssm start-session \
  --target "$INSTANCE_ID" \
  --document-name AWS-StartPortForwardingSession \
  --parameters '{"portNumber":["8443"],"localPortNumber":["8443"]}'
```

They use `https://127.0.0.1:8443` on their own machine. The instance still has no public address.

## Checklist

- [ ] Hypercare start/end recorded in the cutover note
- [ ] Wave 3 only after seven clean days
