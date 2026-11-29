# 08 — Schema-only load, then start DMS

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Load schema onto prod RDS, then start continuous replication before Sunday (TGT-6, TGT-7).

## Steps

Tool: `pg_dump` and `psql` over the VPN, then the AWS CLI.

On the colo database, before the task is started:

```bash
pg_dump --schema-only --no-owner --schema=public "$COLO_URL" | psql "$PROD_RDS_URL"
```

That load is the tables, indexes, foreign keys, defaults, and sequences. The DMS task is `DO_NOTHING`, so it will not drop them.

Then start the task. It stays running until a no-go or a rollback stops it.

```bash
aws dms start-replication-task \
  --replication-task-arn "$TASK_ARN" \
  --start-replication-task-type start-replication
```

Record the task id in the cutover note (TGT-7). Dev and stage never use this RDS instance.

## Checklist

- [ ] Schema-only load done; DMS running
- [ ] Task id in cutover note
- [ ] Next: [09 storefront](09-storefront-dev-stage.md)
