# AGENTS.md

`abcbound` states the abc conjecture in Lean 4 against Mathlib and collects checked results about the statement.

## Layout

- `Abcbound.lean`: root library entry point importing `Statement`, `Sanity`, `Radical`, `Equivalent`, and `Quality`.
- `Abcbound/Statement.lean`: `Abcbound.rad` and `Abcbound.ABCConjecture`. It imports Mathlib alone, through the umbrella `public import Mathlib`, so that the statement can be compared with external challenge files.
- `Abcbound/Radical.lean`: basic facts about `rad`, including boundary values and products.
- `Abcbound/Sanity.lean`: theorems that pin down the meaning of the statement, including the failure of its weakened forms.
- `Abcbound/Equivalent.lean`: the triple predicate `IsAbcTriple`, equivalent forms of the statement (`ABCConjecturePairwise`, `ABCConjectureFinite`, `ABCConjectureFinitePairwise`), and the proofs of equivalence.
- `Abcbound/Quality.lean`: logarithmic quality `abcQuality`, `ABCConjectureQuality`, `ABCConjectureQualityPairwise`, and equivalences with the other forms.
- `Audit.lean`: `#print axioms` for every definition and theorem in the library. `audit.expected` holds its output.
- `Test.lean`: the `lake test` driver, with regression checks, checks on concrete numbers, and the comparison with the text of formal-conjectures.
- `leankeel.toml`: six proof-hygiene deny rules enforced across the library, `Audit.lean`, and `Test.lean`.
- `scripts/check-source.sh`, `scripts/check-axioms.awk`, `scripts/test-audit-guards.sh`: source hygiene, version consistency, axiom verification, and negative guard tests.
- `Makefile`: build, kernel replay (`leanchecker`), audit, link check, and formatting targets (`make help` lists all targets).
- `docs/roadmap.md`: the remaining work and where each piece starts. Update it in the commit that adds or completes a step.
- `lean-toolchain`, `lakefile.toml`, `lake-manifest.json`: the Lean and Mathlib versions, and the package metadata.
- `flake.nix`: the devShell, the formatter, and `packages.default`, which holds the Lake package source.

## Conventions

- Every theorem depends on `propext`, `Classical.choice`, and `Quot.sound` only. `sorry`, `admit`, `native_decide`, and `axiom` declarations stay out of the library.
- Apply all six deny rules in `leankeel.toml` to the library, `Audit.lean`, and `Test.lean` in both `make check-local` and `make audit`.
- `Abcbound.lean` and every file under `Abcbound/` is a `module` with `public import` and `@[expose] public section`. `Audit.lean` and `Test.lean` are ordinary importers.
- `Abcbound/Statement.lean` writes its hypotheses out in full. `Abcbound/Equivalent.lean` and the modules that import it use `IsAbcTriple`, except where a statement mirrors formal-conjectures.
- A lemma takes a variable implicitly when a hypothesis determines it. Checks on concrete numbers are examples in `Test.lean`.
- Each new definition or theorem gets a `#print axioms` line in `Audit.lean`, and `make audit` regenerates `audit.expected` in the same commit.
- When updating `lean-toolchain`, update the `mathlib` `rev` in `lakefile.toml` and the Lean version badge in `README.md` in the same commit (`scripts/check-source.sh` enforces matching versions).
- The README describes a result as proved only when the theorem is in the library and in `audit.expected`.
- The toolchain comes from elan in the devShell, and Mathlib comes from `lake exe cache get`. The leankeel adapter uses the same elan toolchain so it can load the cached Mathlib modules.
- Commit messages, comments, and documentation are in English.

## Verification

```console
$ nix develop --command make check
$ nix develop --command make check-local
```
