# 09 — `storefront` on dev, then stage

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Publish the stand-in image, pin digests via CI for dev, register Argo Applications, and prove health against nonprod RDS. **CI never deploys.**

## Steps

Tool: GitHub Actions for the image, `kubectl` once to register the manifests, Argo CD for the deploy.

The digest job stays off until both repository variables are set.

- `ECR_REPOSITORY` — wave 2 output `ecr_repository_url`
- `AWS_ROLE_ARN` — existing GitHub OIDC role that can push to that repository. This repository does not create that role.

```bash
gh variable set AWS_ROLE_ARN --body "$AWS_ROLE_ARN"
gh variable set ECR_REPOSITORY --body "$ECR_REPOSITORY"
```

Push to `main` under `app/storefront/`. The workflow tests, pushes an immutable image, and opens a pull request that changes only `gitops/envs/dev/storefront.yaml`. The pin is the `sha256:` value from the push, 64 hex characters. Merge that pull request.

Nothing in this repository registers the Applications or the ExternalSecrets on the cluster.

After the dev digest on `main` is that published value, create the namespaces, apply the secrets, then register dev:

```bash
kubectl create namespace storefront-dev --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace storefront-stage --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace storefront-prod --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f gitops/secrets/storefront-nonprod.yaml
kubectl apply -f gitops/secrets/storefront-prod.yaml
kubectl apply -f gitops/apps/storefront-dev.yaml
```

`storefront-dev` then syncs from Git. Apply `storefront-stage` only after a reviewed commit has put that same digest in the stage env file. Apply `storefront-prod` after its placeholders are filled. Prod has no automated sync, so that apply does not start pods.

```bash
kubectl apply -f gitops/apps/storefront-stage.yaml
kubectl apply -f gitops/apps/storefront-prod.yaml
```

Do not let CI edit stage or prod.

Prove dev and stage with a read-only check.

- `GET /health` on port 8080 must return 200. Both envs use the nonprod endpoint.
- The image has no shell tools, so the check is a port-forward from the operator machine.

```bash
kubectl port-forward -n storefront-dev deploy/storefront 8080:8080
curl -fsS http://127.0.0.1:8080/health
```

Prod stays unsynced. Its Ingress is in Git and joins the existing ALB group only when that Application is synced.

## Checklist

- [ ] Dev digest PR merged; stage digest reviewed and applied
- [ ] Dev and stage `GET /health` 200 against nonprod RDS
- [ ] Prod Application registered but not synced
- [ ] Next: [10 pre-window](10-sunday-prewindow.md)
