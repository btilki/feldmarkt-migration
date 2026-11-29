# 06 — Replicate `archiv` with MGN

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Start continuous replication and a test instance before Sunday (PRF-3).

## Steps

Tool: AWS replication agent on the colo virtual machine, then the AWS CLI.

Install the agent on `archiv`. Replication uses TCP 1500 from the colo CIDR to the replication servers, over the VPN. Start a test instance before Sunday.

```bash
aws mgn start-test --source-server-ids "$SOURCE_SERVER_ID"
```

Record the date that test instance served port 8443 in the [cutover note](../cutover.md) (PRF-3). The test instance is not the Sunday machine. MGN launches a separate cutover instance in [11](11-sunday-window.md).

## Checklist

- [ ] Replication healthy over the VPN
- [ ] Test instance served 8443; date in cutover note
- [ ] Next: [07 wave 2](07-wave2-rds-dms-ecr.md) if not done in parallel
