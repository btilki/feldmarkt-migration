# 11 — Sunday window

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Freeze writes, finish copies, prove both workloads, then change DNS only after proofs ([ADR-0006](../../adr/0006-dns-caller-switch.md)).

## Steps

Fill the [cutover note](../cutover.md) while you do this. A failed proof stops that workload and leaves its DNS on the colo.

Freeze, at 02:00 CET. Ansible stops the units and sets the database read-only. Requires an explicit confirm:

```bash
cd ansible
ansible-playbook playbooks/04-cutover-freeze.yml -e confirm_freeze=true
```

Equivalent SQL if run by hand:

```sql
ALTER DATABASE storefront SET default_transaction_read_only = on;
```

**`archiv`.** Start the MGN cutover. That launches the cutover instance and runs the final sync. The test instance from [06](06-mgn-replicate-archiv.md) stays a test.

```bash
aws mgn start-cutover --source-server-ids "$SOURCE_SERVER_ID"
```

Wait until the final sync has finished and the cutover instance is running. Collect colo proof helpers, then validate the cutover instance (check-only) before private DNS:

```bash
cd ansible
ansible-playbook playbooks/05-cutover-proofs.yml
# set archiv_cutover ansible_host to the cutover private IP in inventory/hosts.yml
ansible-playbook playbooks/07-validate-archiv-cutover.yml
```

Run one archive export on the cutover instance. Snapshot that instance's data volume:

```bash
aws ec2 create-snapshot --volume-id "$VOLUME_ID" --description "feldmarkt-archiv-before-dns"
```

Write the go line, then change the private DNS record to the cutover instance. On a failed proof, write the no-go line and do not change DNS.

**`storefront`.** Wait until DMS lag is zero. Build the row-check statement on either side, then run that same statement on colo PostgreSQL and on prod RDS. The two results must be equal. Write both in the cutover note.

```sql
SELECT string_agg(
  format(
    'SELECT %L AS table_name, count(*)::bigint AS rows FROM %I.%I',
    c.relname, n.nspname, c.relname
  ),
  E'\nUNION ALL\n' ORDER BY c.relname
) AS row_check
FROM pg_class c
JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relkind = 'r';
```

Set sequences on prod RDS from the colo values. Run this on the colo and copy the printed statements onto prod RDS. Skip a sequence that has never been called. Do not run `setval` on the colo.

```sql
SELECT format(
  'SELECT setval(%L::regclass, %s);',
  format('%I.%I', schemaname, sequencename),
  last_value
)
FROM pg_sequences
WHERE schemaname = 'public' AND last_value IS NOT NULL;
```

Sync prod. This is the first time those pods exist.

```bash
argocd app sync storefront-prod
```

The Ingress on that sync adds the host rule to the existing load balancer. Then `GET /health` on those pods, the same port-forward check as [09](09-storefront-dev-stage.md), in namespace `storefront-prod`. Write the go line only after that 200, and point public DNS at the load balancer.

On a no-go after the sync, scale prod to 0 and stop DMS before leaving the window:

```bash
argocd app set storefront-prod --source-position 1 --helm-set replicaCount=0
argocd app sync storefront-prod
aws dms stop-replication-task --replication-task-arn "$TASK_ARN"
```

## Checklist

- [ ] Go or no-go lines written per workload in the cutover note
- [ ] DNS changed only after proofs for that workload
- [ ] Next if rollback needed: [12](12-rollback.md); else [13](13-hypercare-wave3.md)
