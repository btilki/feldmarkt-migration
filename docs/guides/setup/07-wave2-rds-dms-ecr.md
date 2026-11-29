# 07 — Wave 2: RDS, DMS, and ECR

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Create nonprod and prod RDS, a stopped DMS task, and the immutable ECR repository ([ADR-0004](../../adr/0004-dms-rds-postgresql.md)).

## Steps

Tool: Terraform, from [terraform/wave2-storefront](../../../terraform/wave2-storefront/).

```bash
terraform init
terraform plan
terraform apply
```

This creates nonprod RDS, prod RDS, a stopped DMS task, and the immutable ECR repository. Prod RDS accepts PostgreSQL only from the prod pod security group and from DMS. Nonprod accepts it only from the dev and stage pod security group.

Write the four outputs from the [03](03-placeholders.md) table into Git and into `ECR_REPOSITORY`. Commit the Git values. Do not commit a password.

## Checklist

- [ ] Wave 2 applied; outputs written to env files and secrets
- [ ] Next: [08 schema and DMS](08-schema-start-dms.md)
