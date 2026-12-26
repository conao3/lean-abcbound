# Stage 2 independent disproof

Reviewed `5a81b509b882461229a7696b5cbbaaf4240bae04`. Two findings survived, four were disproved as change candidates and none were vetoed.

Static review via GitHub at the pinned commit. Checked representative line and token patterns in JavaScript and recomputed paired timings. Cloud provisioning failed, so no shell or Lean tests were run.

All 35 names match in order across the five modules in inventory order, api-surface.before.txt, Audit.lean and audit.expected. Preserve all exports and consumers. No finding targets a timeout or cancellation victim sleep. Leave all timing controls unchanged. No workflow or actions.lock changes are required.

## 1. Multiline declarations escape the audit (survived)

`scripts/check-source.sh:97-116`

Case 2 in scripts/test-audit-guards.sh covers modifiers but keeps each name on the keyword line. Compare `theorem extra : True := trivial` with the same declaration split after `theorem` and indented inside namespace Abcbound. Lean permits whitespace there. AWK resets line from $0 on each record. The first record lacks a name and the second lacks a keyword. Neither emits extra. The source check against Audit.lean, output membership and expected count all use this extractor. The unchanged 35 reports still satisfy every check. Kernel replay does not add missing #print commands. Require both source and output modes to reject the unaudited split form and accept it once listed and reported.

## 2. String literals trigger the proof guard (survived)

`scripts/check-source.sh:55-56,157-158`

Case 0 removes forbidden words in comments. Ordinary strings take a different path. The scanner copies the quotes and contents of `example : String := "sorry"`. Both quotes satisfy the non-identifier boundaries in grep, so check_forbidden rejects this harmless Test.lean example before Lean runs. There is no declaration inventory issue for an example. Case 1 checks actual forbidden syntax only. Test the literal alone and then with a real `by sorry` on the same line, preserving rejection of the latter.

## 3. Verification extracts the same declarations twice (disproved)

`scripts/check-source.sh:181,227-229`

Verification does read the library twice. The first pass checks membership and the second counts nonempty records. Recomputing both sets of ten paired log ratios from 10wh.md gives geometric means of 1.5434x and 1.3934x with lower 95% endpoints of 1.1466x and 0.9930x respectively. The normal point estimate alone cannot establish a 1.5x win. No deterministic test delay is removed. Keep the NF filter and empty-input behavior.

## 4. Duplicate report accounting (disproved)

`scripts/check-axioms.awk:3-7,12-16`

The two anchored patterns are mutually exclusive and both need accounting before next. Both use the same seen[$1], so a no-axioms report followed by a dependency report for the same name fails even when expected=2. Malformed input falls through and fails. Cases 4-6 cover unexpected axioms, duplicates and count mismatch. Extracting a helper fixes no observed error.

## 5. Two recipes share the audit pipeline (disproved)

`Makefile:38-46,60-68`

CI runs make check through check-local to check-audit, ending in diff. Only the explicit audit target installs audit.expected. Both must run the six leankeel rules, replay and validate temporary output before the final action. The shared text causes no double execution in that CI path. Combining the recipes would couple a read-only check to a snapshot writer without a demonstrated benefit.

## 6. Two docstrings restate the theorem (disproved)

`Abcbound/Radical.lean:21-22,37-38`

Both comments are public Lean docstrings in an exposed section re-exported by Abcbound.lean. Test.lean and Sanity.lean use rad_one and rad_le uses rad_dvd. README.md lists both. The prose makes the equations readable in documentation and matches neighboring lemmas. Removing it would reduce public documentation for no verified gain.
