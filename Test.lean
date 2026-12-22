import Abcbound

/-!
# Regression checks for the public entry point
-/

open Abcbound

-- Boundary values of rad.
example : rad 0 = 1 := rad_zero

example : rad 17 = 17 :=
  rad_prime (by decide)

-- The smallest positive triple has quality exactly one, not above one.
example : ¬ 1 < abcQuality 1 1 2 := by
  rw [lt_abcQuality_iff (by decide) (by decide) (by decide), show rad (1 * 1 * 2) = 2 by
    decide +kernel]
  norm_num

-- The triple (1, 8, 9) does have quality strictly above one.
example : 1 < abcQuality 1 8 9 := by
  rw [lt_abcQuality_iff (by decide) (by decide) (by decide), rad_one_mul_eight_mul_nine]
  norm_num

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

-- Bidirectional equivalences across all four public formulations.
example : ABCConjecture ↔ ABCConjecturePairwise := abcConjecture_iff_pairwise
example : ABCConjecture ↔ ABCConjectureFinite := abcConjecture_iff_finite
example : ABCConjecture ↔ ABCConjectureQuality := abcConjecture_iff_quality
example : ABCConjecturePairwise ↔ ABCConjectureFinite :=
  abcConjecture_iff_pairwise.symm.trans abcConjecture_iff_finite
example : ABCConjecturePairwise ↔ ABCConjectureQuality :=
  abcConjecture_iff_pairwise.symm.trans abcConjecture_iff_quality
example : ABCConjectureFinite ↔ ABCConjectureQuality := abcConjectureFinite_iff_quality
