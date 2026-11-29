# Implementation plan

Slim wave / phase map for this migration blueprint. **Not** a second install guide — commands live in [setup](setup/README.md).

Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goals

- Move `archiv` (MGN → private EC2) and `storefront` (digest GitOps + DMS → private RDS) before the colo contract ends.
- Keep one Sunday window (02:00–06:00 CET) with proofs before DNS.
- Reuse an existing EKS GitOps landing zone; do not rebuild the platform here.

## Done when (design)

| Criterion | Evidence in repo |
|-----------|------------------|
| Paths chosen | [ADRs](../adr/README.md) D1–D8 |
| Checks named | [requirements](requirements.md) |
| Operator order encoded | [setup 01–13](setup/README.md) + [ansible/](../../ansible/) |
| Wave 1 / wave 2 landable | `terraform/wave1-archiv`, `terraform/wave2-storefront` |
| CI gates | ansible-lint + storefront digest workflows |

Lived cutover and billable AWS from this repo are **out of scope** until an operator applies the blueprint ([ADR-0007](../adr/0007-blueprint-not-applied.md)).

## Wave → setup / ADR map

| Wave | Intent | Setup | ADRs |
|------|--------|-------|------|
| 0 | Scenario, requirements, ADRs, architecture, cutover note | docs (this tree) | all |
| 1 | `archiv` landing + MGN | 05–06 | 0001, 0005 |
| 2 | RDS/DMS/ECR + digests on existing EKS | 07–09 | 0002–0004 |
| Sunday | Freeze, proofs, DNS | 10–12 | 0006, 0008 |
| Hypercare | Seven days; colo still on | 13 | 0005, 0006 |
| 3 | Remove colo + VPN | 13 (prose only; no code) | 0005, 0007 |

Wave 1 and wave 2 landing can proceed in parallel before Sunday. A no-go for one workload does not undo a go for the other.

## Milestones (blueprint encoding)

| Milestone | State in this repo |
|-----------|--------------------|
| Docs + ADRs | Encoded |
| Ansible runbooks | Encoded; CI lint |
| Terraform waves | Encoded; local validate |
| Chart + GitOps pins | Encoded; placeholders |
| Lived Sunday | Not done — blank [cutover](cutover.md) |

## Scope limits

- No new VPC/EKS/observability/progressive-delivery stack.
- No Spring Boot upgrade or microservice split.
- No VPN Terraform; no wave 3 automation.
- Stand-in under `app/storefront/` is not the Feldmarkt shop JAR.
- Ansible is not day-2 estate management ([ADR-0008](../adr/0008-ansible-migration-runbooks.md)).
