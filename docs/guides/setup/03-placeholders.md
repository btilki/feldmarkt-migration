# 03 — Fill the placeholders

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Replace chart, GitOps, and Terraform placeholders without committing secrets.

## Why

Endpoints and secret ARNs do not exist until wave 2 has been applied, so this step is split.

## Before any apply

Do not commit live passwords or account secrets.

| Placeholder | Where |
|-------------|--------|
| `ACCOUNT` | Chart defaults, and [dev](../../../gitops/envs/dev/storefront.yaml), [stage](../../../gitops/envs/stage/storefront.yaml), and [prod](../../../gitops/envs/prod/storefront.yaml) |
| `REPLACE_WITH_EXISTING_ALB_GROUP`, `REPLACE_WITH_EXISTING_CERTIFICATE_ARN` | Prod env file and the chart defaults |
| `shop.example.invalid` | Prod Ingress host, in the prod env file and the chart defaults. Replace it with the public shop name |
| `REPLACE_WITH_RDS_ENDPOINT` | Chart default database host. Each env file overrides it after wave 2. Replace the chart default as well, so a render without an env file does not keep the placeholder |
| `https://github.com/btilki/feldmarkt-migration.git` | The three Argo CD Applications, if the repository name differs |
| Terraform variables | `terraform.tfvars` copied from each `terraform.tfvars.example` |

`archive_clients_cidr` during the move is the colo CIDR range, because the two users arrive over the VPN. It cannot be `0.0.0.0/0`.

## After wave 2 apply

From the Terraform outputs:

| Output | Where |
|--------|--------|
| `nonprod_endpoint` | `REPLACE_WITH_NONPROD_ENDPOINT` in the dev and stage env files |
| `prod_endpoint` | `REPLACE_WITH_PROD_ENDPOINT` in the prod env file |
| `nonprod_secret_arn`, `prod_secret_arn` | [gitops/secrets/](../../../gitops/secrets/) |
| `ecr_repository_url` | Repository variable `ECR_REPOSITORY` in [09](09-storefront-dev-stage.md) |

## Checklist

- [ ] Pre-apply placeholders filled
- [ ] Plan to write wave 2 outputs after [07](07-wave2-rds-dms-ecr.md)
- [ ] Next: [04 VPN](04-site-to-site-vpn.md)
