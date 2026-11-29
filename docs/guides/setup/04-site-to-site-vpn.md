# 04 — Site-to-site VPN

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Create the temporary VPN that carries MGN, DMS, and archive users ([ADR-0005](../../adr/0005-site-to-site-vpn-temporary.md)).

## Why

Both copies must run while production still lives in colo. This repository has no Terraform for the VPN.

## Steps

Tool: AWS CLI. This repository has no Terraform for the VPN.

Create a customer gateway with the colo public IP, a virtual private gateway on the existing VPC, and a site-to-site VPN with static routes. Route the colo CIDR into the VPC, and the VPC CIDR back to the colo. The tunnel carries MGN replication, DMS replication, and the two archive users.

Leave this VPN up through the seven-day hypercare window. Wave 3 deletes it.

## Checklist

- [ ] Tunnel up; colo CIDR and VPC CIDR routed both ways
- [ ] Next: [05 wave 1](05-wave1-archiv-landing.md) (can proceed in parallel with wave 2 later)
