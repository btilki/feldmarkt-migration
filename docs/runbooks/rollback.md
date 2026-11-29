# Runbook — rollback

Times start when the rollback decision is made. Colo machines stay powered on.

```bash
cd ansible
ansible-playbook playbooks/06-rollback-checks.yml -e start_services=true
```

That playbook verifies colo can accept traffic again; it does **not** flip DNS or stop DMS.

## `archiv` (30 minutes)

1. Point private DNS back at the colo machine.
2. Stop the EC2 cutover instance and keep it.
3. Leave the volume snapshot in place.

## `storefront` (15 minutes)

Do these in order:

```bash
argocd app set storefront-prod --source-position 1 --helm-set replicaCount=0
argocd app sync storefront-prod
aws dms stop-replication-task --replication-task-arn "$TASK_ARN"
```

Then point public DNS back at the colo VM and revert the Git digest pin. Do not sync prod again in that window.

## Database

Point the application at colo PostgreSQL. Rows written to RDS after the go line are not copied back (RBK-4).

Full detail: [setup 12](../guides/setup/12-rollback.md) · [cutover note](../guides/cutover.md).
