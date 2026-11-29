# Security

How to read this page:

- **In the repo** — you can open a file and verify it.
- **Design intent** — required for a lived apply; may still be a placeholder or landing-zone assumption.

Related: [requirements](guides/requirements.md) (SEC-1…SEC-5) · [ADRs](adr/README.md) · former root notes folded here.

## Threat posture

**In the repo:** This is a **migration blueprint**. Nothing from this repository has been applied to a cloud account. Placeholders (`ACCOUNT`, digests of zeros, `REPLACE_WITH_*`) remain until a real window.

**Design intent:** Move two colo workloads onto an existing private AWS landing zone with least privilege on the migration path — not a multi-tenant SaaS and not a full zero-trust program.

## Identity and access

### In the repo

| Control | Where |
|---------|--------|
| **CI never deploys** — digest PR for dev only; no cluster deploy from Actions | `.github/workflows/storefront-digest.yml` · [ADR-0002](adr/0002-eks-gitops-storefront.md) |
| CI role pushes to ECR only (when `AWS_ROLE_ARN` is set) | Workflow + landing-zone OIDC role (not created here) |
| Prod Argo sync is manual | `gitops/apps/` · [deployment](guides/deployment.md) |
| Operators reach `archiv` via Systems Manager; no inbound SSH from the internet | Wave 1 Terraform · SEC-1 |

### Design intent

- GitHub OIDC role and ALB certificate ARNs come from the existing landing zone.
- After wave 3, archive users use Systems Manager port forwarding to 8443 (SEC-2).

## Secrets and data

### In the repo

| Control | Where |
|---------|--------|
| RDS master secrets in Secrets Manager; External Secrets projects them | `gitops/secrets/` · SEC-3 |
| Chart reads a Kubernetes secret — no password in Git | Chart + ExternalSecret |
| Ansible vault example is gitignored | `ansible/group_vars/all/vault.yml.example` |

### Design intent

- Never commit `vault.yml` or live passwords.
- Rotate prod secret versions only after External Secrets has updated `storefront-db-prod` (hypercare note).

## Network

### In the repo

| Control | Where |
|---------|--------|
| Archiv cutover instance: private subnet, no public IP | `terraform/wave1-archiv` · SEC-2 |
| RDS `publicly_accessible = false` | `terraform/wave2-storefront` · SEC-4 |
| Separate pod security groups for nonprod vs prod (neither is the node group) | Wave 2 · SEC-5 |
| Site-to-site VPN required for the move | [ADR-0005](adr/0005-site-to-site-vpn-temporary.md) — **no VPN Terraform in this repo** |

## Migration automation

Ansible asserts and freezes; it does not rewrite SSH or open the archive to the internet ([ADR-0008](adr/0008-ansible-migration-runbooks.md)).

## What is intentionally not claimed

- Lived cutover evidence or billable AWS from this repository.
- VPN or wave 3 encoded as code.
- The stand-in under `app/storefront/` as the Feldmarkt shop JAR.
- A new VPC, EKS cluster, or admission/progressive-delivery stack built here — those belong to the existing landing zone ([boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) pattern).

## Reporting

If you find a vulnerability in this repository’s configs or docs, contact the owner ([@btilki](https://github.com/btilki)). Do not open a public issue with exploit details against a live account.
