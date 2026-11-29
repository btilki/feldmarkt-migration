# Runbook — cutover window

Sunday 02:00–06:00 CET. Fill [cutover note](../guides/cutover.md) as you go.

## Before the window

1. TTL 60 on both DNS records (CUT-1).
2. `ansible-playbook playbooks/02-colo-prep.yml` then `03-preflight.yml`.
3. Confirm DMS running, schema-only on prod RDS, dev/stage health.

Detail: [setup 10](../guides/setup/10-sunday-prewindow.md).

## In the window

1. Freeze: `04-cutover-freeze.yml -e confirm_freeze=true`.
2. `archiv`: MGN start-cutover → `05-cutover-proofs.yml` → `07-validate-archiv-cutover.yml` → snapshot → private DNS only after proofs.
3. `storefront`: lag zero → row check → sequences → `argocd app sync storefront-prod` → health 200 → public DNS.

Commands: [setup 11](../guides/setup/11-sunday-window.md). Decision: [ADR-0006](../adr/0006-dns-caller-switch.md).

## Do not

- Change DNS before proofs for that workload.
- Treat “Terraform applied” as caller success.
- Let CI sync prod.
