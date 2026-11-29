# 12 — Rollback of a go

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Return callers to colo within the recovery times in requirements RBK-2..RBK-4.

## Steps

Same tools, in this order. Times start when the decision is made. Ansible only verifies the colo can still take traffic; it does not flip DNS or stop DMS.

```bash
cd ansible
ansible-playbook playbooks/06-rollback-checks.yml -e start_services=true
```

`archiv`, 30 minutes: point private DNS back at the colo machine, stop the cutover instance, keep the snapshot.

`storefront`, 15 minutes:

```bash
argocd app set storefront-prod --source-position 1 --helm-set replicaCount=0
argocd app sync storefront-prod
aws dms stop-replication-task --replication-task-arn "$TASK_ARN"
```

Then point public DNS back at the colo virtual machine and revert the Git digest pin. Do not sync prod again in that window. Rows written to RDS after the go line are not copied back.

Record times in the [cutover note](../cutover.md). Lean runbook: [rollback](../../runbooks/rollback.md).

## Checklist

- [ ] Rollback steps completed in order
- [ ] Cutover note updated
