# Deployment and cutover

> Status: Blueprint. How `storefront` reaches the existing EKS path, and how Sunday DNS works. This is not a lived cutover log. Nothing here has been applied to a cloud account.

Related: [cutover note](cutover.md) (blank operator template) · [setup 09–13](setup/README.md) · [ADR-0006](../adr/0006-dns-caller-switch.md).

## Digest path (existing landing zone)

1. CI builds/tests the stand-in under `app/storefront/`, pushes an immutable image to ECR when `AWS_ROLE_ARN` is set, and opens a **dev** digest PR.
2. Merge the PR. Argo CD syncs `storefront-dev` from Git.
3. Promote the same digest to stage with a reviewed Git change (CI must not edit stage or prod).
4. Prod Application may be registered early; **prod sync is manual** and waits for the Sunday proofs.

Hard rule: **CI never deploys.** No `kubectl apply` or `argocd app sync` from the pipeline.

## Sunday order (summary)

DNS is the caller switch only after proofs — not “Terraform applied.”

1. Before 02:00 CET: TTL 60, preflight, DMS already running, dev/stage healthy ([setup 10](setup/10-sunday-prewindow.md)).
2. Freeze writes on both workloads ([setup 11](setup/11-sunday-window.md)).
3. `archiv`: MGN cutover → checksum + export → snapshot → **then** private DNS.
4. `storefront`: lag zero → row check → sequences → manual prod sync → `GET /health` 200 → **then** public DNS.
5. A failed proof stops that workload; its DNS stays on colo.

Fill blanks in [cutover.md](cutover.md) as you go.

## Rollback (short)

| Workload | Time | Actions |
|----------|------|---------|
| `archiv` | 30 min | Private DNS → colo; stop and keep cutover EC2 |
| `storefront` | 15 min | Scale prod to 0 → stop DMS → public DNS → colo → revert digest pin |

Post-switch RDS rows are not copied back. Detail: [setup 12](setup/12-rollback.md) · [runbooks/rollback.md](../runbooks/rollback.md).
