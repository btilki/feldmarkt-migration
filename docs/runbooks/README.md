# Runbooks

Lean pages for the Sunday window and rollback. Assert-heavy automation lives in [ansible/](../../ansible/).

Status: Blueprint — playbooks and notes are encoded; nothing has been applied to a colo or cloud account from this repository.

| Runbook | Use when |
|---------|----------|
| [cutover-window.md](cutover-window.md) | Sunday freeze → proofs → DNS |
| [archiv-validate.md](archiv-validate.md) | After MGN cutover instance is up |
| [rollback.md](rollback.md) | Undo a recorded go |
| [hypercare.md](hypercare.md) | Seven days after DNS |

Operator template (blank lines): [cutover note](../guides/cutover.md). Full ledger: [setup](../guides/setup/README.md).
