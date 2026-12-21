.PHONY: check check-local check-source check-audit fmt audit

check:
	nix fmt -- --ci
	lake exe cache get
	$(MAKE) check-local

# Run the Lean checks with an already populated Mathlib cache.
check-local: check-audit
	lake env lean -DwarningAsError=true Test.lean

check-source:
	@set -eu; \
	if grep -nE '(^|[^[:alnum:]_])(sorry|admit|native_decide)([^[:alnum:]_]|$$)|(^|[[:space:]])axiom[[:space:]]' \
		Abcbound.lean Abcbound/*.lean; then \
		printf 'Forbidden proof or declaration syntax\n' >&2; \
		exit 1; \
	else \
		test "$$?" -eq 1; \
	fi
	@set -eu; missing=$$(awk ' \
		FNR == NR { \
			if (/^#print axioms Abcbound\./) { sub(/^#print axioms Abcbound\./, ""); sub(/[[:space:]].*/, ""); audited[$$0] = 1 } \
			next \
		} \
		/^[[:space:]]*(theorem|lemma)[[:space:]]/ { \
			sub(/^[[:space:]]*(theorem|lemma)[[:space:]]+/, ""); sub(/[[:space:]:({].*/, ""); \
			if (!($$0 in audited)) print $$0 \
		} \
	' Audit.lean Abcbound.lean Abcbound/*.lean); \
	if [ -n "$$missing" ]; then \
		printf 'Unaudited theorems (missing #print axioms in Audit.lean):\n%s\n' "$$missing" >&2; \
		exit 1; \
	fi

check-audit audit: check-source
	lake --wfail build
	leankeel --output text source check-source --config leankeel.toml --paths Abcbound.lean Abcbound Audit.lean Test.lean
	@set -eu; \
	output=$$(mktemp ./audit.expected.XXXXXX); \
	trap 'rm -f "$$output"' EXIT; \
	lake env lean -DwarningAsError=true Audit.lean > "$$output"; \
	awk -f scripts/check-axioms.awk "$$output"; \
	if [ "$@" = audit ]; then \
		chmod 644 "$$output"; \
		mv "$$output" audit.expected; \
	else \
		diff -u audit.expected "$$output"; \
	fi

fmt:
	nix fmt
