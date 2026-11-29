# Runbook — validate `archiv` cutover

After MGN has launched the cutover instance, put its private IP in the `archiv_cutover` group in `ansible/inventory/hosts.yml`, then:

```bash
cd ansible
ansible-playbook playbooks/07-validate-archiv-cutover.yml
```

Compare the checksum to the colo result from `05-cutover-proofs.yml`. Private DNS still waits for the cutover note go line.

Playbook is check-only: unit, port, disk, checksum print. It does not install packages, open SSH, or change DNS.

See [ansible/README.md](../../ansible/README.md) · [ADR-0008](../adr/0008-ansible-migration-runbooks.md).
