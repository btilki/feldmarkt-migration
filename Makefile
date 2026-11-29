# Makefile — validation helpers only.
# Does NOT install CLIs, apply Terraform, or deploy to the cluster.
# Setup authority: docs/guides/setup/ (topics 01–13).

.PHONY: help lint docs-check

help:
	@echo "Targets:"
	@echo "  make lint       - terraform fmt -check (when .tf files exist) + doc spines"
	@echo "  make docs-check - verify docs tree, setup 01–13, ADRs, runbooks, key repo files"

lint:
	@echo "==> doc spines"
	@test -f README.md
	@test -f LICENSE
	@test -f docs/architecture.md
	@test -f docs/security.md
	@test -f docs/operations.md
	@test -f docs/guides/getting-started.md
	@test -f docs/guides/deployment.md
	@test -f docs/guides/implementation-plan.md
	@test -f docs/guides/setup/README.md
	@echo "==> terraform fmt -check on *.tf only (skip local *.tfvars)"
	@n=$$(find terraform -name '*.tf' -not -path '*/.terraform/*' 2>/dev/null | wc -l | tr -d ' '); \
	if [ "$$n" -eq 0 ]; then \
		echo "No .tf files — skip fmt"; \
	else \
		find terraform -name '*.tf' -not -path '*/.terraform/*' -exec terraform fmt -check {} \; ; \
	fi
	@echo "lint: OK"

docs-check:
	@echo "==> root + pillars"
	@test -f README.md
	@test -f LICENSE
	@test -f Makefile
	@test -f docs/architecture.md
	@test -f docs/security.md
	@test -f docs/operations.md
	@echo "==> guides"
	@test -f docs/guides/getting-started.md
	@test -f docs/guides/deployment.md
	@test -f docs/guides/implementation-plan.md
	@test -f docs/guides/scenario.md
	@test -f docs/guides/requirements.md
	@test -f docs/guides/cutover.md
	@test -f docs/guides/setup/README.md
	@test -f docs/guides/setup/01-prerequisites.md
	@test -f docs/guides/setup/02-inventory-colo-prep.md
	@test -f docs/guides/setup/03-placeholders.md
	@test -f docs/guides/setup/04-site-to-site-vpn.md
	@test -f docs/guides/setup/05-wave1-archiv-landing.md
	@test -f docs/guides/setup/06-mgn-replicate-archiv.md
	@test -f docs/guides/setup/07-wave2-rds-dms-ecr.md
	@test -f docs/guides/setup/08-schema-start-dms.md
	@test -f docs/guides/setup/09-storefront-dev-stage.md
	@test -f docs/guides/setup/10-sunday-prewindow.md
	@test -f docs/guides/setup/11-sunday-window.md
	@test -f docs/guides/setup/12-rollback.md
	@test -f docs/guides/setup/13-hypercare-wave3.md
	@echo "==> ADRs"
	@test -f docs/adr/README.md
	@test -f docs/adr/0001-mgn-rehost-archiv.md
	@test -f docs/adr/0002-eks-gitops-storefront.md
	@test -f docs/adr/0003-keep-spring-boot-monolith.md
	@test -f docs/adr/0004-dms-rds-postgresql.md
	@test -f docs/adr/0005-site-to-site-vpn-temporary.md
	@test -f docs/adr/0006-dns-caller-switch.md
	@test -f docs/adr/0007-blueprint-not-applied.md
	@test -f docs/adr/0008-ansible-migration-runbooks.md
	@echo "==> runbooks (lean set)"
	@test -f docs/runbooks/README.md
	@test -f docs/runbooks/cutover-window.md
	@test -f docs/runbooks/archiv-validate.md
	@test -f docs/runbooks/rollback.md
	@test -f docs/runbooks/hypercare.md
	@echo "==> proof asset + waves + ansible + CI"
	@test -f assets/images/feldmarkt-aws-migration-architecture-map.png
	@test -f terraform/wave1-archiv/README.md
	@test -f terraform/wave2-storefront/README.md
	@test -f ansible/README.md
	@test -f ansible/playbooks/01-inventory.yml
	@test -f ansible/playbooks/07-validate-archiv-cutover.yml
	@test -f .github/workflows/ansible-lint.yml
	@test -f .github/workflows/storefront-digest.yml
	@test -f charts/storefront/Chart.yaml
	@test -f gitops/envs/dev/storefront.yaml
	@echo "==> content anchors"
	@grep -q 'CI never deploys' README.md
	@grep -q 'docs/guides/setup' README.md
	@grep -q 'Blueprint' README.md
	@grep -q 'DNS' docs/adr/0006-dns-caller-switch.md
	@echo "docs-check: OK"
