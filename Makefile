.PHONY: check check-local check-source check-audit fmt audit

check:
	nix fmt -- --ci
	lake exe cache get
	$(MAKE) check-local

# Run the Lean checks with an already populated Mathlib cache.
check-local: check-audit
	lake env lean -DwarningAsError=true Test.lean

check-source:
	sh scripts/check-source.sh

check-audit audit: check-source
	lake --wfail build
	leankeel --output text source check-source --config leankeel.toml --paths Abcbound.lean Abcbound Audit.lean Test.lean
	@set -eu; \
	output=$$(mktemp ./audit.expected.XXXXXX); \
	trap 'rm -f "$$output"' EXIT; \
	lake env lean -DwarningAsError=true Audit.lean > "$$output"; \
	sh scripts/check-source.sh --verify-output "$$output"; \
	if [ "$@" = audit ]; then \
		chmod 644 "$$output"; \
		mv "$$output" audit.expected; \
	else \
		diff -u audit.expected "$$output"; \
	fi

fmt:
	nix fmt
