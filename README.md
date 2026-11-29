# feldmarkt-migration

On-premises → AWS **migration** blueprint: rehost one virtual machine, replatform one Spring Boot monolith and its PostgreSQL database onto an existing EKS GitOps landing zone.

[![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.9-purple.svg)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-eu--central--1-FF9900.svg)](https://aws.amazon.com/)
[![Ansible](https://img.shields.io/badge/Ansible-migration%20runbooks-EE0000.svg)](ansible/README.md)
[![ansible lint](https://github.com/btilki/feldmarkt-migration/actions/workflows/ansible-lint.yml/badge.svg)](https://github.com/btilki/feldmarkt-migration/actions/workflows/ansible-lint.yml)
[![storefront digest](https://github.com/btilki/feldmarkt-migration/actions/workflows/storefront-digest.yml/badge.svg)](https://github.com/btilki/feldmarkt-migration/actions/workflows/storefront-digest.yml)
[![Maturity](https://img.shields.io/badge/maturity-blueprint-blue.svg)](docs/guides/scenario.md)
[![License](https://img.shields.io/badge/license-Apache%202.0-blue.svg)](LICENSE)

## What this is

A **migration** blueprint for two colo workloads into `eu-central-1`:

- Rehost `archiv` with MGN to private EC2
- Replatform Spring Boot `storefront` + PostgreSQL via DMS → private RDS onto an **existing** EKS GitOps path
- Sunday DNS cutover after proofs, then seven days of hypercare with colo still on for rollback

Ansible encodes migration runbooks (prep / freeze / proofs / validate). It is not day-2 estate management. Terraform waves live under `terraform/wave1-archiv` and `terraform/wave2-storefront`.

> Status: **Blueprint**. Nothing in this repository has been applied to a cloud account. No lived cutover. No billable AWS from this repo.

Destination pattern: [boutique-eks-gitops](https://github.com/btilki/boutique-eks-gitops) · Author: [Birol Tilki](https://www.linkedin.com/in/birol-tilki-48731326/)

GitOps / EKS / Helm / digest CI are the **destination paved road**, not the product of this repository. Keep them accurate and secondary to the migration story.

---

## Problem

A colo contract ends. Two Ubuntu virtual machines still run production: an internal archive with a data disk, and a Spring Boot shop with PostgreSQL on the same host. Releases are a shell script. Rewriting the shop, upgrading Spring Boot, or splitting into microservices in the same weekend as the move adds risk without solving the colo deadline.

## Decision

- Rehost `archiv` with MGN to a private EC2 instance. Systems Manager only. No public SSH ([ADR-0001](docs/adr/0001-mgn-rehost-archiv.md)).
- Replatform the same Spring Boot JAR onto the existing EKS GitOps path. CI opens a digest change. Argo CD deploys. **CI never deploys** ([ADR-0002](docs/adr/0002-eks-gitops-storefront.md)).
- Move PostgreSQL to private RDS with DMS. Same major version, same schema ([ADR-0004](docs/adr/0004-dms-rds-postgresql.md)).
- **DNS** is the caller switch on Sunday 02:00–06:00 CET, only after proofs — not “Terraform applied” as success. Seven days of hypercare with colo still on ([ADR-0006](docs/adr/0006-dns-caller-switch.md)).
- Ansible encodes prep, freeze, proofs, and check-only validate after MGN cutover ([ADR-0008](docs/adr/0008-ansible-migration-runbooks.md)).

## Result

The blueprint holds scenario, requirements, ADRs, architecture, a blank cutover note, wave 1 and wave 2 Terraform, the storefront chart and GitOps pins, a stand-in image, and Ansible runbooks. CI runs ansible lint and digest pull requests; local checks include Terraform validate, `mvn verify`, and `helm template` (see Proof). No lived cutover, no billable AWS resources from this repository.

---

## At a glance

| | |
|-|-|
| What | Colo → AWS `eu-central-1`: MGN rehost, DMS to RDS, digest GitOps onto existing EKS |
| Hard rule | DNS after proofs; **CI never deploys** — GitHub Actions opens a digest PR for dev; Argo CD reconciles; prod sync is manual |
| Scope | Blueprint for two workloads and one Sunday window — not a lived pilot |
| Stack | Terraform · MGN · DMS · RDS · EKS · Argo CD · Helm · Ansible · GitHub Actions |

```mermaid
flowchart LR
  subgraph colo [Frankfurt colo]
    ArchivVM[archiv VM and disk]
    ShopVM[storefront JAR and PostgreSQL]
  end

  subgraph aws [AWS eu-central-1]
    EC2[EC2 via MGN]
    RDS[(RDS PostgreSQL)]
    EKS[Existing EKS GitOps]
  end

  ArchivVM -->|wave 1 rehost| EC2
  ShopVM -->|wave 2 DMS| RDS
  ShopVM -->|wave 2 digest| EKS
  EKS --> RDS
```

Before Sunday, production DNS and writes stay on the colo. Dev and stage rehearse against nonprod RDS. On Sunday, writes freeze, copies finish, proofs pass, then DNS moves. Hypercare is seven days with the colo still powered for rollback.

More detail: [architecture](docs/architecture.md).

---

## Proof

This repository is a blueprint. There is no live cutover screenshot set.

| Where | What runs |
|-------|-----------|
| CI on push/PR | `ansible-lint` and `ansible-playbook --syntax-check` on every playbook when `ansible/` changes ([workflow](.github/workflows/ansible-lint.yml)). |
| CI on push to `main` | Storefront tests, optional ECR push, and a dev digest pull request when `app/storefront/` or `charts/storefront/` change. Digest job runs only if `AWS_ROLE_ARN` is set ([workflow](.github/workflows/storefront-digest.yml)). |
| Local while encoding | `terraform validate` (wave 1 and wave 2), `mvn verify` on the stand-in, `helm template`, `make docs-check` |

Operator evidence for a real window still lives as blank lines in [docs/guides/cutover.md](docs/guides/cutover.md).

---

## Where to start

| I want to… | Read |
|------------|------|
| Skim the migration story (~10 min) | This page → [scenario](docs/guides/scenario.md) → [ADR index](docs/adr/README.md) |
| Design review (paths and checks) | [architecture](docs/architecture.md) · [requirements](docs/guides/requirements.md) · [security](docs/security.md) |
| See the Sunday order | [deployment](docs/guides/deployment.md) · [cutover note](docs/guides/cutover.md) · [architecture §3](docs/architecture.md) |
| Apply later (operator path) | [getting-started](docs/guides/getting-started.md) → [setup 01–13](docs/guides/setup/README.md) · [ansible/README.md](ansible/README.md) |
| Day-2 / hypercare / rollback limits | [operations](docs/operations.md) · [runbooks](docs/runbooks/README.md) |

### Doc map

| Doc | Role |
|-----|------|
| [architecture](docs/architecture.md) | Today / during move / Sunday / after seven days |
| [security](docs/security.md) | Controls in the repo vs design intent |
| [operations](docs/operations.md) | Hypercare, rollback, Ansible day-2 limits |
| [getting-started](docs/guides/getting-started.md) | Apply-later overview |
| [deployment](docs/guides/deployment.md) | Digest promote + Sunday DNS order |
| [implementation-plan](docs/guides/implementation-plan.md) | Slim wave map |
| [setup/](docs/guides/setup/README.md) | Ordered apply ledger |
| [scenario](docs/guides/scenario.md) · [requirements](docs/guides/requirements.md) · [cutover](docs/guides/cutover.md) | Migration-specific guides |
| [adr/](docs/adr/README.md) | D1–D8 decisions |
| [runbooks/](docs/runbooks/README.md) | Lean pointers to Ansible + cutover |

---

## Tradeoffs / what I would change for a lived run

- Blueprint, not applied — inventory hostnames, exact Spring/Postgres minors, and colo DNS provider steps stay placeholders until a real window.
- The app under `app/storefront/` is a stand-in (`GET /health` + `SELECT 1`), not the Feldmarkt shop JAR.
- Site-to-site VPN is described and required; this repo has no Terraform for it.
- Wave 3 (remove colo and VPN) is prose only.
- VPC, EKS, Argo CD, and the ALB group are assumed from the existing landing zone.

More detail: [operations](docs/operations.md) · [implementation plan](docs/guides/implementation-plan.md).

---

## Repository map

![Feldmarkt migration — repository map and architecture](assets/images/feldmarkt-aws-migration-architecture-map.png)

Map labels and on-disk path spelling: [assets/images/README.md](assets/images/README.md).

## The two workloads

| Workload | Today | This wave |
|----------|--------|-----------|
| `archiv` | systemd on port 8443, 40 GB disk at `/var/lib/feldmarkt`, two users | MGN cutover instance in a private subnet. Systems Manager. No public SSH. |
| `storefront` | One Spring Boot JAR on port 8080. Shell-script deploy. PostgreSQL on the same machine. | Container on the existing EKS path. Database on RDS. Spring Boot version unchanged. |

A rewrite, a Spring Boot upgrade, and a split into microservices are refused for this wave. Reasons: [ADRs](docs/adr/README.md).

## Waves

| Wave | What moves | Where it lives |
|------|------------|----------------|
| 0 | Scenario, requirements, ADRs, architecture, cutover note | [docs/](docs/) |
| 1 | `archiv` landing shape. MGN launches the machine. | [terraform/wave1-archiv](terraform/wave1-archiv/) |
| 2 | Chart, digest pins, CI that does not deploy, private RDS, stopped DMS task | [charts/storefront](charts/storefront/), [gitops/](gitops/), [terraform/wave2-storefront](terraform/wave2-storefront/) |
| — | Migration runbooks (prep, freeze, proofs, validate) | [ansible/](ansible/) |
| 3 | Colo and VPN removed after seven clean days | Written in the scenario. No code. |

---

## Technology stack

| Area | Choices |
|------|---------|
| Cloud / region | AWS `eu-central-1` |
| IaC | Terraform >= 1.9, AWS provider ~> 6.0 |
| Rehost | MGN → private EC2, Systems Manager |
| Database | DMS → private RDS PostgreSQL (same major, same schema) |
| App delivery | Helm, digest pins, Argo CD; GitHub Actions digest PR for dev only |
| Migration automation | Ansible runbooks (not day-2 estate management) |
| Secrets | Secrets Manager + External Secrets (ClusterSecretStore `aws-secrets`) |

---

## Repository layout

```text
feldmarkt-migration/
├── docs/                      # Pillars, guides, ADRs, runbooks
├── ansible/                   # Migration runbooks (prep, freeze, proofs, validate)
├── terraform/wave1-archiv/    # Private EC2 landing shape for MGN
├── terraform/wave2-storefront/# Private RDS, DMS task created stopped, ECR
├── app/storefront/            # Stand-in image: GET /health and SELECT 1
├── charts/storefront/         # Digest-pinned Helm chart
├── gitops/                    # Dev, stage, prod pins; prod sync is manual
├── assets/images/             # Architecture map
└── .github/workflows/         # Digest PR (dev) · ansible-lint
```

The stand-in is not the Feldmarkt shop. Spring Boot 3.5.5 is the version this blueprint moves, not an upgrade target.

---

## Outside this repository

A second database, a different engine, a schema rewrite, a new VPC or EKS cluster, a new progressive-delivery or observability stack, VMware tooling, Ansible as day-2 estate management, a second region, and code that turns the colo off.

The VPC, the cluster, and Argo CD are the existing landing zone. This repository does not build them again.

---

## Quick clone

```bash
git clone https://github.com/btilki/feldmarkt-migration.git
cd feldmarkt-migration
make docs-check
```

Do not apply Terraform or run freeze playbooks from this file. Operator order: [docs/guides/setup/](docs/guides/setup/README.md).

---

## License · References

Licensed under Apache License 2.0 — see [LICENSE](LICENSE). Security notes: [docs/security.md](docs/security.md).

Stack references: [AWS MGN](https://docs.aws.amazon.com/mgn/) · [AWS DMS](https://docs.aws.amazon.com/dms/) · [Argo CD](https://argo-cd.readthedocs.io/) · [Ansible](https://docs.ansible.com/) · [External Secrets](https://external-secrets.io/)
