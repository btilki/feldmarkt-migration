# 05 — Wave 1: `archiv` landing shape

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Apply the private EC2 landing shape for the MGN cutover instance.

## Why

Terraform creates network and access only. MGN launches the machine ([ADR-0001](../../adr/0001-mgn-rehost-archiv.md)).

## Steps

Tool: Terraform, from [terraform/wave1-archiv](../../../terraform/wave1-archiv/).

```bash
terraform init
terraform plan
terraform apply
```

This creates the private security groups, the Systems Manager instance profile, and a launch template with no AMI. It does not start an instance.

Copy `mgn_replication_settings` into the MGN replication template in the account: private subnet, the replication security group, `create_public_ip` false, `PRIVATE_IP` routing. MGN creates its own launch template per source server. Copy these fields into that template. Do not tell MGN to launch our template id.

- Subnet: the private subnet
- Security group: `cutover_security_group_id`
- Instance profile: `instance_profile_name`
- Public IP: off
- IMDSv2: required

## Checklist

- [ ] Wave 1 applied (when you choose to apply)
- [ ] MGN templates updated from outputs
- [ ] Next: [06 replicate](06-mgn-replicate-archiv.md)
