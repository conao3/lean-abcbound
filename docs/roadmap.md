# Roadmap

The goal is a theorem `Abcbound.abc : Abcbound.ABCConjecture` whose `#print axioms` output lists `propext`, `Classical.choice`, and `Quot.sound` only. This page records what the library holds and where each remaining piece of work starts.

## What the library holds

| File | Content |
|---|---|
| `Abcbound/Statement.lean` | `rad` and `ABCConjecture` (constant form), over Mathlib alone |
| `Abcbound/Sanity.lean` | `rad_two_pow`, `not_bound_without_coprime` (failure of the bound once coprimality is removed), and `not_bound_with_exponent_one` (failure of the bound at `ε = 0`) |
| `Abcbound/Radical.lean` | `rad_eq_radical`, `rad_zero`, `rad_one`, `rad_prime`, `one_lt_rad_iff`, `rad_pos`, `rad_dvd`, `rad_le`, `rad_mul` for coprime factors, `rad_mul_dvd`, `one_le_rad_cast`, `rad_mul_mul_add` |
| `Abcbound/Equivalent.lean` | `IsAbcTriple`, `pairwise_coprime_iff`, `isAbcTriple_iff_pairwise`, `abcConjecture_iff_pairwise` and `abcConjectureFinite_iff_pairwise` (the hypotheses of formal-conjectures), `abcConjecture_of_finite`, `finite_of_abcConjecture`, and `abcConjecture_iff_finite` (the finiteness form) |
| `Abcbound/Quality.lean` | `lt_abcQuality_iff` (pointwise quality threshold vs. strict power inequality), `abcConjectureFinite_iff_quality` and `abcConjecture_iff_quality` (finiteness equivalences), and `abcConjectureQuality_iff_pairwise` (the hypotheses of formal-conjectures) |

A proof of any one of `ABCConjecture`, `ABCConjectureFinite`, `ABCConjectureQuality`, or their pairwise-coprime versions `ABCConjecturePairwise`, `ABCConjectureFinitePairwise`, and `ABCConjectureQualityPairwise` closes the goal through these equivalences. The pairwise versions are the three statements of [formal-conjectures](https://github.com/google-deepmind/formal-conjectures/blob/dafc97c41c5b3807281840878d096534769e7876/FormalConjectures/Wikipedia/ABC.lean), and `Test.lean` checks that correspondence by `Iff.rfl`.

## Small steps inside this repository

Each item is a theorem to prove over Mathlib alone. The plan next to it is the intended argument and is unchecked until the theorem is in `audit.expected`.

| Target | Plan |
|---|---|
| `ABCConjecture` implies that `x ^ n + y ^ n = z ^ n` has no coprime positive solutions for all large `n` | Apply the bound to `(x ^ n, y ^ n, z ^ n)` with `rad (x * y * z) ≤ z ^ 3`. Mathlib states the equation in `Mathlib/NumberTheory/FLT/Basic.lean`. |
| The Szpiro conjecture for elliptic curves over `ℚ`, as a statement | Mathlib has minimal Weierstrass equations (`Mathlib/AlgebraicGeometry/EllipticCurve/Reduction.lean`) and heights (`Mathlib/NumberTheory/Height/`). The conductor of an elliptic curve is the definition to add first. |

## External Lean proof

[openai/math](https://github.com/openai/math/tree/d8a83e95f2784780115951f4e26343f0de305676/lean) publishes a Lean proof of the conjecture, built with Lean `v4.34.1` over Mathlib. Andrew Sutherland's [verification page](https://math.mit.edu/~drew/abc/), updated on 2026-12-15, reports on commit `d8a83e95f278`:

- The solution modules compile, and `leanchecker` and lean4lean accept every module.
- `#print axioms` lists `propext`, `Classical.choice`, and `Quot.sound` for each checked theorem.
- Comparator accepts the solution against challenge files that import Mathlib alone, and several independent kernels accept the exported proof.
- The `ClassicalABC` statements have the same text as those of formal-conjectures.

The page states that whether the checked statements say what the papers claim is a separate question. The checks have not been repeated here.

The three `ClassicalABC` statements correspond to `ABCConjectureFinitePairwise`, `ABCConjecturePairwise`, and `ABCConjectureQualityPairwise`, so a theorem with any of these types gives `ABCConjecture` through the equivalences in this library. This library depends on Mathlib only. Deriving `Abcbound.abc` from the external proof requires adding openai/math as a dependency and building both on one Lean and Mathlib version.

## The route through inter-universal Teichmüller theory

Mochizuki's progress report ([On the formalization of IUT, April 2026](https://www.kurims.kyoto-u.ac.jp/~motizuki/Formalization%20of%20IUT%20(2026-04).pdf), §2) divides the formalization into five stages. The stage numbers below are his.

| Stage | Content | State in the sources | Where to start |
|---|---|---|---|
| 1 | [IUTchIII] Theorem 3.11 ⟹ Corollary 3.12 | Disputed since the 2018 report of Scholze and Stix. Mochizuki's report places the work in the early skeletal portion of this stage: his group has skeletal Lean code for the last portion, "3.11.5 ⟹ 3.12", and is writing it for "3.11 ⟹ 3.11.5". Project LANA reports that a proof of the required compatibility is still to be reconstructed. | [LANA interim report, July 2026](https://ncatlab.org/nlab/files/LANAProject-Report-July2026.pdf), §8 "On the logic from theorem 3.11 to corollary 3.12" and §9 "Points to be clarified": the open point is whether a certain diagram commutes, or a certain isomorphism is the identity, once the indeterminacies Ind1, Ind2, Ind3 are taken into account. Mochizuki's report, §4, describes the decomposition of this stage. |
| 2 | Proof of Theorem 3.11 modulo [IUTchI–II] | To be formalized | Mochizuki's report, §3 |
| 3 | [IUTchI–II] modulo earlier results | To be formalized | The papers [IUTchI], [IUTchII] |
| 4 | Earlier results (1995–2015): anabelian geometry, Frobenioids, the étale theta function | Mochizuki's report describes these as understood by a larger class of mathematicians and as candidates for autoformalization. Project LANA set the formalization of the basic parts of anabelian geometry as its first target (LANA interim report, §0.2). | The reference list of Mochizuki's report: [pGC], [AbsAnb], [SemiAn], [FrdI–II], [EtTh], [GenEll], [AbsTopI–III] |
| 5 | Numerical aspects: [IUTchIV], [ExpEst] | To be formalized; described in the same terms as stage 4 | The papers [IUTchIV] and [ExpEst] |

The Lean code named in the two reports is described there in prose. Its public location is the first thing to look up before working on stages 1 and 2.

Stage 1 decides whether this route proves the conjecture. Stages 4 and 5 are the parts that can be worked on independently of that question. Stage 4 starts from definitions: a search of Mathlib `v4.35.0` for "anabelian" and "Frobenioid" returns no file.

## The route through a new proof

The Lean proof of the Riemann Hypothesis released on 20 November 2026 is the model for how a result of this size is accepted: a statement file over Mathlib alone, a comparison of the proved theorem against that statement, and several independent kernels on an exported proof ([joint statement of the Lean FRO and the Mathlib Initiative](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/), [verification files](https://math.mit.edu/~drew/grh/)). `Abcbound/Statement.lean` plays the role of the statement file here.

## Related results in Mathlib

- `UniqueFactorizationMonoid.radical` (`Mathlib/RingTheory/Radical/`), equal to `Abcbound.rad` on `ℕ` by `Abcbound.rad_eq_radical`.
- `Polynomial.abc`, the Mason–Stothers theorem (`Mathlib/NumberTheory/FLT/MasonStothers.lean`): the analogue of the conjecture for polynomials.
- Heights (`Mathlib/NumberTheory/Height/`) and elliptic curves (`Mathlib/AlgebraicGeometry/EllipticCurve/`).

The paths refer to Mathlib `v4.35.0`.

## External sources

`make check-links` checks that these links resolve, and CI runs it on pushes to `master` and on pull requests. The dates record when each source was last retrieved.

| Source | Retrieved |
|---|---|
| [openai/math scope document](https://github.com/openai/math/blob/d8a83e95f2784780115951f4e26343f0de305676/lean/docs/383.md) | 2026-12-24 |
| [abc verification page](https://math.mit.edu/~drew/abc/) | 2026-12-24 |
| [formal-conjectures `ABC.lean`](https://github.com/google-deepmind/formal-conjectures/blob/dafc97c41c5b3807281840878d096534769e7876/FormalConjectures/Wikipedia/ABC.lean) | 2026-12-24 |
| [Joint statement on the Riemann Hypothesis](https://leanprover-community.github.io/blog/posts/riemann-hypothesis/) | 2026-12-24 |
| [Riemann Hypothesis verification files](https://math.mit.edu/~drew/grh/) | 2026-12-24 |
| [Mochizuki's progress report](https://www.kurims.kyoto-u.ac.jp/~motizuki/Formalization%20of%20IUT%20(2026-04).pdf) | 2026-12-24 |
| [LANA interim report](https://ncatlab.org/nlab/files/LANAProject-Report-July2026.pdf) | 2026-12-24 |
