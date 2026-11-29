# ADR-0007: This repository is a blueprint

- Status: Accepted (blueprint)
- ID: D7
- Date: 2025-11-17

## Context

The judgment that matters is the path per workload, the temporary network, cutover order, and rollback limits. Applying a stand-in colo would add account cost without changing those decisions.

## Decision

This repository holds scenario, requirements, ADRs, architecture, cutover note, Ansible migration runbooks, and wave 1 / wave 2 code ready to apply later. **Nothing here has been applied to a cloud account from this repository.** It is not a lived cutover record and not a closed reference torn down after a pilot.

## Consequences

- Positive: Honest maturity signal; encode once, apply when a real window exists.
- Negative: No lived Sunday gallery; placeholders until real inventory and landing-zone IDs exist.
- Proof today: CI ansible-lint / digest workflows and local validate — not billable AWS from this repo.

## Links

- README Proof · [implementation plan](../guides/implementation-plan.md)
