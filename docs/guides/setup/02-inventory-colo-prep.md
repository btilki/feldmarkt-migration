# 02 — Inventory and colo prep

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Record INV-1..INV-3 evidence and assert colo prep for DMS.

## Why

Ansible is migration automation only ([D8](../../adr/0008-ansible-migration-runbooks.md)). These playbooks do not rewrite DNS zones.

## Steps

Tool: Ansible, from [ansible/](../../../ansible/).

```bash
cd ansible
cp inventory/hosts.example.yml inventory/hosts.yml
# fill ansible_host values; optional vault for the Postgres password
ansible-playbook playbooks/01-inventory.yml
ansible-playbook playbooks/02-colo-prep.yml
```

`01-inventory.yml` records INV-1..INV-3 evidence. `02-colo-prep.yml` asserts `wal_level=logical`, the DMS role, and TLS. Neither playbook rewrites DNS zones.

## Checklist

- [ ] Inventory rows filled for both VMs and PostgreSQL
- [ ] Prep asserts passed
- [ ] Next: [03 placeholders](03-placeholders.md)
