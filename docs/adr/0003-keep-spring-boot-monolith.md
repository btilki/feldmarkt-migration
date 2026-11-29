# ADR-0003: Keep the Spring Boot monolith on its current version

- Status: Accepted (blueprint)
- ID: D3
- Date: 2025-11-17

## Context

The colo deadline is a weekend window. A framework upgrade or a microservice split changes application behavior while DNS and the database writer also switch.

## Decision

Ship the inventory Spring Boot version in the image. Keep pages and API in one JAR. Do not rewrite, upgrade the framework, split into microservices, replace with SaaS, leave the shop in colo, or turn it off in this wave.

## Consequences

- Positive: Migration proves the same monolith on a new runtime.
- Negative: Tech debt in the app stays for a later wave outside this blueprint.
- Proof: Image manifest Spring Boot version must match INV-2 (TGT-4).

## Links

- [requirements](../guides/requirements.md) INV-2, TGT-4
- Stand-in under `app/storefront/` is a health contract only — not the Feldmarkt shop JAR.
