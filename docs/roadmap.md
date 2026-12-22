# Roadmap

The goal is a theorem `Abcbound.abc : Abcbound.ABCConjecture` whose `#print axioms` output lists `propext`, `Classical.choice`, and `Quot.sound` only. This page records what the library holds and where each remaining piece of work starts.

## What the library holds

| File | Content |
|---|---|
| `Abcbound/Statement.lean` | `rad` and `ABCConjecture` (constant form), over Mathlib alone |
| `Abcbound/Sanity.lean` | `rad_one`, `rad_twelve`, `rad_one_mul_eight_mul_nine`, `rad_two_pow`, and `not_bound_without_coprime` (failure of the bound once coprimality is removed) |
| `Abcbound/Radical.lean` | `rad_eq_radical`, `rad_zero`, `rad_prime`, `one_lt_rad_iff`, `rad_pos`, `rad_dvd`, `rad_le`, `rad_mul` for coprime factors, `one_le_rad_cast`, `rad_mul_mul_add` |
| `Abcbound/Equivalent.lean` | `pairwise_coprime_iff`, `abcConjecture_iff_pairwise` (the hypotheses of formal-conjectures), `abcConjecture_of_finite`, `finite_of_abcConjecture`, and `abcConjecture_iff_finite` (the finiteness form) |
| `Abcbound/Quality.lean` | `lt_abcQuality_iff` (pointwise quality threshold vs. strict power inequality), `abcConjectureFinite_iff_quality`, and `abcConjecture_iff_quality` (finiteness equivalences) |

A proof of any one of `ABCConjecture`, `ABCConjecturePairwise`, `ABCConjectureFinite`, or `ABCConjectureQuality` closes the goal through these equivalences. The quality form uses the logarithmic threshold described in [formal-conjectures](https://github.com/google-deepmind/formal-conjectures/blob/main/FormalConjectures/Wikipedia/ABC.lean).

## Small steps inside this repository

Each item is a theorem to prove over Mathlib alone. The plan next to it is the intended argument and is unchecked until the theorem is in `audit.expected`.

| Target | Plan |
|---|---|
| The exponent `1 + ε` is needed: `c < K * rad (a * b * c)` fails for every `K` | Use the triples `1 + (3 ^ (2 ^ n) - 1) = 3 ^ (2 ^ n)` for `n ≥ 1`, with `2 ^ (n + 2) ∣ 3 ^ (2 ^ n) - 1`. |
| `ABCConjecture` implies that `x ^ n + y ^ n = z ^ n` has no coprime positive solutions for all large `n` | Apply the bound to `(x ^ n, y ^ n, z ^ n)` with `rad (x * y * z) ≤ z ^ 3`. Mathlib states the equation in `Mathlib/NumberTheory/FLT/Basic.lean`. |
| The Szpiro conjecture for elliptic curves over `ℚ`, as a statement | Mathlib has minimal Weierstrass equations (`Mathlib/AlgebraicGeometry/EllipticCurve/Reduction.lean`) and heights (`Mathlib/NumberTheory/Height/`). The conductor of an elliptic curve is the definition to add first. |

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
