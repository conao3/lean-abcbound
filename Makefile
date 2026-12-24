.DEFAULT_GOAL := help

.PHONY: help
help:
	@printf '%s\n' \
		'Targets:' \
		'  check               Check formatting, fetch Mathlib cache, and run check-local' \
		'  check-local         Run Lean build, kernel replay, leankeel, axiom audit, and Test.lean' \
		'  check-source        Validate Lean source hygiene, versions, and audit guard tests' \
		'  check-audit         Build, replay Abcbound in leanchecker, and diff axiom output' \
		'  check-kernel-fresh  Replay Abcbound and transitive dependencies in leanchecker --fresh' \
		'  check-links         Check the external links in the Markdown files with lychee' \
		'  audit               Rebuild and update audit.expected after axiom validation passes' \
		'  fmt                 Format Nix files with nix fmt'

.PHONY: check
check:
	nix fmt -- --ci
	lake exe cache get
	$(MAKE) check-local

# Run the Lean checks with an already populated Mathlib cache.
.PHONY: check-local
check-local: check-audit
	lake test --wfail

.PHONY: check-source
check-source:
	sh scripts/check-source.sh

# Replay modules one at a time. leanchecker replays them concurrently by default, and
# overlapping Mathlib imports cannot share the fixed .olean mappings, so each one copies them
# to the heap. Four threads need over 14 GB, one needs 0.3 GB. Every module is still replayed.
LEANCHECKER := LEAN_NUM_THREADS=1 lake env leanchecker

.PHONY: check-audit
check-audit: check-source
	lake --wfail build
	$(LEANCHECKER) Abcbound
	leankeel --output text source check-source --config leankeel.toml --paths Abcbound.lean Abcbound Audit.lean Test.lean
	@set -eu; \
	output=$$(mktemp "$${TMPDIR:-/tmp}/abcbound-audit.XXXXXX"); \
	trap 'rm -f "$$output"' EXIT; \
	lake env lean -DwarningAsError=true Audit.lean > "$$output"; \
	sh scripts/check-source.sh --verify-output "$$output"; \
	diff -u audit.expected "$$output"

.PHONY: check-kernel-fresh
check-kernel-fresh:
	lake --wfail build
	$(LEANCHECKER) --fresh Abcbound

# External sites can fail independently of this repository, so this target stays out of check.
.PHONY: check-links
check-links:
	lychee --no-progress --max-retries 3 --timeout 30 README.md AGENTS.md docs

.PHONY: audit
audit: check-source
	lake --wfail build
	$(LEANCHECKER) Abcbound
	leankeel --output text source check-source --config leankeel.toml --paths Abcbound.lean Abcbound Audit.lean Test.lean
	@set -eu; \
	output=$$(mktemp "$${TMPDIR:-/tmp}/abcbound-audit.XXXXXX"); \
	trap 'rm -f "$$output"' EXIT; \
	lake env lean -DwarningAsError=true Audit.lean > "$$output"; \
	sh scripts/check-source.sh --verify-output "$$output"; \
	install -m 644 "$$output" audit.expected

.PHONY: fmt
fmt:
	nix fmt
