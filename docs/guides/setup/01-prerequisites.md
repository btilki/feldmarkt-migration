# 01 — Prerequisites and landing zone

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

Read [scenario](../scenario.md), [ADRs](../../adr/README.md), and the [cutover note](../cutover.md) before the first command. This ledger says which tool runs each step. Sunday results go in the cutover note.

## Goal

Confirm tools and landing-zone assumptions before inventory or Terraform.

## Tools

| Tool | Pin | Does | Does not |
|------|-----|------|----------|
| Terraform | >= 1.9, AWS provider ~> 6.0 | Apply [wave 1](../../../terraform/wave1-archiv/) and [wave 2](../../../terraform/wave2-storefront/) | Launch the `archiv` machine. Deploy `storefront`. |
| Ansible | >= 2.15 | Colo inventory, prep asserts, Sunday freeze, proof helpers, post-MGN check-only validate, rollback checks ([ansible/](../../../ansible/)) | Rebuild `archiv`. Replace MGN or DMS. Day-2 estate management |
| AWS CLI | v2 | MGN settings, DMS start and stop, the volume snapshot, Systems Manager, DNS TTL | Deploy to the cluster |
| Session Manager plugin | current | Operator shell on `archiv`. After wave 3, the two users reach port 8443 through it | Replace private DNS during the seven days |
| Helm | 3 | Render the chart and read the manifest | Apply the chart. Argo CD is the deployer |
| Argo CD CLI | v2, already on the cluster | Manual prod sync. Scale prod to 0 on rollback | Run inside CI |
| Docker | current | Build the stand-in image. CI does this | Deploy |
| Git | current | Digest pins. CI opens a pull request for dev only | |
| psql | client major version = colo PostgreSQL | Schema-only load, row check, sequence alignment | |
| python3 | 3 | The digest pin in CI | |

`kubectl apply` and `argocd app sync` from CI are forbidden. An operator applies the Application and ExternalSecret manifests once, in [09](09-storefront-dev-stage.md), and may use `kubectl port-forward` to read `GET /health`. Sync and scale go through the Argo CD CLI.

## Already on the landing zone

This repository does not create these. Later steps fail closed when one is missing.

- VPC and at least two private subnets in `eu-central-1`
- A private path for TCP 443 from those subnets to the MGN and DMS APIs
- EKS, Argo CD, the AWS Load Balancer Controller, and one existing ALB group name
- The certificate on that load balancer
- ClusterSecretStore named `aws-secrets`
- Two different pod security groups: one for dev and stage, one for prod. Neither is the shared node group
- The Frankfurt colo, with a public IP address for the customer gateway

Destination pattern: [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops). This repo does not paste that platform's setup topics.

## Checklist

- [ ] Tools pinned above are available on the control host
- [ ] Landing-zone items confirmed in the target account
- [ ] Next: [02 inventory](02-inventory-colo-prep.md)
