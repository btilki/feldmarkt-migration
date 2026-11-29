# ADR-0002: Replatform `storefront` onto existing EKS GitOps

- Status: Accepted (blueprint)
- ID: D2
- Date: 2025-11-17

## Context

`storefront` is one Spring Boot JAR with a shell-script release path. Shop data is not on local disk. An EKS GitOps landing zone already exists (pattern: boutique-eks-gitops). Building a new cluster for the move adds risk without helping the colo deadline.

## Decision

Replatform the same JAR onto the existing EKS GitOps path. CI publishes an image and opens a digest PR for dev. Argo CD deploys. **CI never deploys** — no `kubectl apply` or Argo sync from the pipeline. Prod sync stays manual.

## Consequences

- Positive: Reuses the paved digest path (dev → stage → prod). Reviewable pins in Git.
- Negative: Depends on landing-zone readiness (VPC, EKS, Argo CD, ALB, ClusterSecretStore).
- Out of scope: Do not build a new VPC, EKS cluster, progressive-delivery stack, or observability stack in this repo.

## Links

- [ADR-0003](0003-keep-spring-boot-monolith.md) · [requirements](../guides/requirements.md) TGT-4, TGT-5
- Setup: [09 storefront digests](../guides/setup/09-storefront-dev-stage.md)
