import Abcbound

/-!
# Regression checks for the public entry point
-/

open Abcbound

-- The smallest positive triple has quality exactly one, not above one.
example : ¬ 1 < abcQuality 1 1 2 := by
  rw [lt_abcQuality_iff (by decide) (by decide) (by decide), show rad (1 * 1 * 2) = 2 by
    decide +kernel]
  norm_num

-- The triple (1, 8, 9) does have quality strictly above one.
example : 1 < abcQuality 1 8 9 := by
  rw [lt_abcQuality_iff (by decide) (by decide) (by decide), rad_one_mul_eight_mul_nine]
  norm_num

-- The quality statement implies the original statement through the public API.
example (h : ABCConjectureQuality) : ABCConjecture :=
  abcConjecture_iff_quality.mpr h
