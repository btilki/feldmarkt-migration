# 10 — Sunday, before 02:00 CET

> Status: Blueprint. Nothing in this repository has been applied to a cloud account.

## Goal

Lower DNS TTL, run Ansible preflight, and confirm the cutover note can start.

## Steps

Tool: AWS CLI for DNS. Ansible preflight. The cutover note is the record.

Lower both DNS records to TTL 60. Fill `mgn_source_server_id`, `dms_replication_task_arn`, and `prod_rds_endpoint` in [ansible/group_vars/all/main.yml](../../../ansible/group_vars/all/main.yml), then:

```bash
cd ansible
ansible-playbook playbooks/03-preflight.yml
```

Confirm the schema-only load and the dev and stage health checks. The colo machines stay powered on.

## Checklist

- [ ] TTL 60 recorded in [cutover note](../cutover.md)
- [ ] `03-preflight.yml` passed
- [ ] Next: [11 Sunday window](11-sunday-window.md)
