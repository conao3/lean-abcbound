# AGENTS.md

`lean-abcbound` states the abc conjecture in Lean 4 against Mathlib and collects checked results about the statement.

## Layout

- `Abcbound/Statement.lean`: `Abcbound.rad` and `Abcbound.ABCConjecture`. It imports Mathlib alone.
- `Abcbound/Sanity.lean`: theorems that pin down the meaning of the statement.
- `Abcbound/Radical.lean`: basic facts about `rad`.
- `Abcbound/Equivalent.lean`: equivalent forms of the statement and the proofs of equivalence.
- `docs/roadmap.md`: the remaining work and where each piece starts. Update it in the commit that adds or completes a step.
- `Audit.lean`: `#print axioms` for every theorem in the library. `audit.expected` holds its output.
- `lean-toolchain`, `lakefile.toml`, `lake-manifest.json`: the Lean and Mathlib versions.

## Conventions

- Every theorem depends on `propext`, `Classical.choice`, and `Quot.sound` only. `sorry`, `admit`, `native_decide`, and `axiom` declarations stay out of the library.
- Apply all six deny rules in `leankeel.toml` to the library, `Audit.lean` and `Test.lean` in both `make check-local` and `make audit`.
- Each new theorem gets a `#print axioms` line in `Audit.lean`, and `make audit` regenerates `audit.expected` in the same commit.
- The README describes a result as proved only when the theorem is in the library and in `audit.expected`.
- The toolchain comes from elan in the devShell, and Mathlib comes from `lake exe cache get`. The leankeel adapter uses the same elan toolchain so it can load the cached Mathlib modules.
- Commit messages, comments, and documentation are in English.

## Verification

```console
$ nix develop --command make check
```
