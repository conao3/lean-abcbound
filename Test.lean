import Abcbound

/-!
# Regression checks for the public entry point
-/

open Abcbound

-- Boundary values of rad.
example : rad 0 = 1 := rad_zero

example : rad 1 = 1 := rad_one

example : rad 17 = 17 :=
  rad_prime (by decide)

-- Values of rad computed by the kernel.
example : rad 12 = 6 := by decide +kernel

example : rad (1 * 8 * 9) = 6 := by decide +kernel

-- The radical is not multiplicative without coprimality, where rad_mul_dvd still applies.
example : rad (2 * 2) ≠ rad 2 * rad 2 := by decide +kernel

example : rad (2 * 2) ∣ rad 2 * rad 2 := rad_mul_dvd 2 2

example : rad (2 ^ 10) = 2 := rad_two_pow (by decide)

-- The smallest positive triple has quality exactly one, not above one.
example : ¬ 1 < abcQuality 1 1 2 := by
  rw [lt_abcQuality_iff (by decide) (by decide) (by decide), show rad (1 * 1 * 2) = 2 by
    decide +kernel]
  norm_num

-- The triple (1, 8, 9) does have quality strictly above one.
example : 1 < abcQuality 1 8 9 := by
  rw [lt_abcQuality_iff (by decide) (by decide) (by decide), show rad (1 * 8 * 9) = 6 by
    decide +kernel]
  norm_num

-- The triple (1, 8, 9) satisfies the shared hypotheses, and (2, 2, 4) fails coprimality.
example : IsAbcTriple 1 8 9 := ⟨by decide, by decide, by decide, rfl⟩

example : ¬ IsAbcTriple 2 2 4 := fun h => absurd h.2.2.1 (by decide)

-- Pairwise coprimality holds for the degenerate duplicate-element triple (1, 1, 2).
example : ({1, 1, 2} : Set ℕ).Pairwise Nat.Coprime :=
  (pairwise_coprime_iff (a := 1) (b := 1) (c := 2) (by decide) rfl).mpr (by decide)

-- Without 0 < a, pairwise_coprime_iff fails at (0, 0, 0): {0} is trivially pairwise coprime,
-- whereas Nat.Coprime 0 0 is false.
example : ¬ (({0, 0, 0} : Set ℕ).Pairwise Nat.Coprime ↔ Nat.Coprime 0 0) := by
  have hp : ({0, 0, 0} : Set ℕ).Pairwise Nat.Coprime := by
    have hset : ({0, 0, 0} : Set ℕ) = {0} := by ext; simp
    rw [hset]
    exact Set.pairwise_singleton 0 Nat.Coprime
  have hnc : ¬ Nat.Coprime 0 0 := by decide
  exact fun h => hnc (h.mp hp)

-- Without 0 < a, lt_abcQuality_iff fails at (0, 1, 1) and q = -1:
-- abcQuality 0 1 1 = 0 exceeds -1, whereas rad (0 * 1 * 1) ^ (-1 : ℝ) = 1 is not below 1.
example : ¬ ((-1 : ℝ) < abcQuality 0 1 1 ↔ (rad (0 * 1 * 1) : ℝ) ^ (-1 : ℝ) < (1 : ℕ)) := by
  have hq : (-1 : ℝ) < abcQuality 0 1 1 := by
    simp [abcQuality]
  have hnr : ¬ ((rad (0 * 1 * 1) : ℝ) ^ (-1 : ℝ) < (1 : ℕ)) := by
    simp [rad_zero]
  exact fun h => hnr (h.mp hq)

-- Bidirectional equivalences across the public formulations.
example : ABCConjecture ↔ ABCConjecturePairwise := abcConjecture_iff_pairwise
example : ABCConjecture ↔ ABCConjectureFinite := abcConjecture_iff_finite
example : ABCConjecture ↔ ABCConjectureQuality := abcConjecture_iff_quality
example : ABCConjecturePairwise ↔ ABCConjectureFinite :=
  abcConjecture_iff_pairwise.symm.trans abcConjecture_iff_finite
example : ABCConjecturePairwise ↔ ABCConjectureQuality :=
  abcConjecture_iff_pairwise.symm.trans abcConjecture_iff_quality
example : ABCConjectureFinite ↔ ABCConjectureQuality := abcConjectureFinite_iff_quality
example : ABCConjectureFinite ↔ ABCConjectureFinitePairwise := abcConjectureFinite_iff_pairwise
example : ABCConjectureQuality ↔ ABCConjectureQualityPairwise := abcConjectureQuality_iff_pairwise

/-!
## Comparison with google-deepmind/formal-conjectures

`radical`, `quality`, and the three statements below carry the text of
`FormalConjectures/Wikipedia/ABC.lean` at commit `dafc97c41c5b3807281840878d096534769e7876`, with `ε` quantified inside
each proposition.
-/

namespace FormalConjectures

def radical (n : ℕ) : ℕ := n.primeFactors.prod id

noncomputable def quality (a b c : ℕ) : ℝ := (c : ℝ).log / (radical <| a * b * c : ℝ).log

-- `ABC.abc`
example : (∀ ε : ℝ, 0 < ε →
    {(a, b, c) : ℕ × ℕ × ℕ | 0 < a ∧ 0 < b ∧ 0 < c ∧ ({a, b, c} : Set ℕ).Pairwise Nat.Coprime ∧
    a + b = c ∧ (radical <| a * b * c : ℝ)^(1 + ε) < c}.Finite) ↔
    ABCConjectureFinitePairwise := Iff.rfl

-- `ABC.abc.variants.lt_constant_mul`
example : (∀ ε : ℝ, 0 < ε → ∃ K,
    ∀ (a b c : ℕ), 0 < a → 0 < b → 0 < c → ({a, b, c} : Set ℕ).Pairwise Nat.Coprime → a + b = c →
    c < K * (radical <| a * b * c : ℝ)^(1 + ε)) ↔
    ABCConjecturePairwise := Iff.rfl

-- `ABC.abc.variants.quality`
example : (∀ ε : ℝ, 0 < ε →
    {(a, b, c) : ℕ × ℕ × ℕ | 0 < a ∧ 0 < b ∧ 0 < c ∧ ({a, b, c} : Set ℕ).Pairwise Nat.Coprime ∧
    a + b = c ∧ quality a b c > (1 + ε)}.Finite) ↔
    ABCConjectureQualityPairwise := Iff.rfl

end FormalConjectures
