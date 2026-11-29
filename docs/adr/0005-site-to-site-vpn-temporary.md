# ADR-0005: Site-to-site VPN for the move only

- Status: Accepted (blueprint)
- ID: D5
- Date: 2025-11-17

## Context

Both copies must run while production still lives in colo. Two VMs do not justify a dedicated circuit. After hypercare, colo is off the production path.

## Decision

Use a site-to-site VPN from the Frankfurt colo to the existing VPC for MGN replication, DMS replication, and the two archive users on private DNS. Keep it through seven-day hypercare. Wave 3 removes it. **This repository has no Terraform for the VPN.**

## Consequences

- Positive: Private path for replication and archive users during the move.
- Negative: Operators must create the VPN with AWS CLI / console; not encoded as code here.
- After wave 3: archive users reach port 8443 via Systems Manager port forwarding; instance stays private.

## Links

- Setup: [04 site-to-site VPN](../guides/setup/04-site-to-site-vpn.md), [13 hypercare](../guides/setup/13-hypercare-wave3.md)
