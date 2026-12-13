.PHONY: check
check:
	nix fmt -- --ci
	! git grep -n -E '\bsorry\b|\badmit\b|native_decide|^axiom ' -- Abc.lean 'Abc/*.lean'
	@missing=$$(awk ' \
		FNR == NR { \
			if (/^#print axioms Abc\./) { sub(/^#print axioms Abc\./, ""); sub(/[[:space:]].*/, ""); audited[$$0] = 1 } \
			next \
		} \
		/^theorem / { \
			sub(/^theorem[[:space:]]+/, ""); sub(/[[:space:]:({].*/, ""); \
			if (!($$0 in audited)) print $$0 \
		} \
	' Audit.lean Abc.lean Abc/*.lean | sort -u); \
	if [ -n "$$missing" ]; then \
		printf 'unaudited theorems (missing #print axioms in Audit.lean):\n%s\n' "$$missing" >&2; \
		exit 1; \
	fi
	lake exe cache get
	lake build
	lake env lean Audit.lean | diff -u audit.expected -

.PHONY: fmt
fmt:
	nix fmt

.PHONY: audit
audit:
	lake build
	lake env lean Audit.lean > audit.expected
