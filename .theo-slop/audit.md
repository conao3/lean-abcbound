# Stage 1 source and test audit

Full review covers Abcbound.lean, the five modules listed in api-surface.before.txt, Audit.lean, Test.lean, audit.expected, all three scripts, Makefile, flake.nix, Lake and leankeel configuration, ci.yml and actions.lock.

No infallible tests, redundant wrappers, dead legacy paths or fixed sleeps identified. The 26 Lean examples check types, computations, counterexamples and external formulations. Iff.rfl requires definitional equality. The guard fixtures exercise both successful and failing commands. Public equivalences provide named API statements.

The 35 source signatures match both audit inventories by name and order. The shell baseline excludes Lean elaboration and kernel replay. Findings require independent review before edits.

## 1. Multiline declarations escape the audit

scripts/check-source.sh:97-116 (bug)

In a temporary checkout append namespace Abcbound, theorem, extra : True := trivial and end Abcbound on separate lines to Abcbound.lean. Both sh scripts/check-source.sh --no-self-test and sh scripts/check-source.sh --verify-output audit.expected exit 0 with no report for extra. The extractor requires the keyword and name on one line. Test both modes with a split declaration.

## 2. String literals trigger the proof guard

scripts/check-source.sh:55-56,157-158 (bug)

Appending example : String := "sorry" to Abcbound.lean in isolation makes sh scripts/check-source.sh --no-self-test exit 1. The scanner preserves quoted text and grep treats the string as proof syntax. Test quoted text alongside an actual forbidden token.

## 3. Verification extracts the same declarations twice

scripts/check-source.sh:181,227-229 (duplication)

The membership check builds a declaration list. The count check scans all library files again. A shared list must preserve empty input handling. See 10wh.md for timing.

## 4. Duplicate report accounting

scripts/check-axioms.awk:3-7,12-16 (duplication)

Both accepted report formats repeat the count increment and duplicate name check. A common function must retain detection across mixed formats and exclude malformed lines.

## 5. Two recipes share the audit pipeline

Makefile:38-46,60-68 (duplication)

check-audit and audit share build, replay, lint, temporary output and validation. Only the final diff or install differs. Keep the read-only comparison separate from snapshot updates. CI invokes only check-audit through check-local.

## 6. Two docstrings restate the theorem

Abcbound/Radical.lean:21-22,37-38 (comment)

The descriptions of rad_one and rad_dvd repeat the signatures. They also supply English text for generated documentation. Retain pending independent review.
