module

public import Abcbound.Statement

/-!
# Basic facts about `rad`
-/

@[expose] public section

namespace Abcbound

/-- On `ℕ`, `rad` agrees with Mathlib's `UniqueFactorizationMonoid.radical`. -/
theorem rad_eq_radical (n : ℕ) : rad n = UniqueFactorizationMonoid.radical n :=
  (Nat.radical_eq_prod_primeFactors).symm

/-- By the empty product convention over `0.primeFactors = ∅`, `rad 0 = 1`. -/
theorem rad_zero : rad 0 = 1 := by
  simp [rad]

/-- The radical of `1` is `1`. -/
theorem rad_one : rad 1 = 1 := by
  simp [rad]

/-- The radical of a prime number is the prime itself. -/
theorem rad_prime {p : ℕ} (hp : p.Prime) : rad p = p := by
  simp [rad, hp.primeFactors]

/-- The radical exceeds one exactly when its argument does. -/
theorem one_lt_rad_iff {n : ℕ} : 1 < rad n ↔ 1 < n := by
  rw [rad_eq_radical, Nat.one_lt_radical_iff]

/-- The radical of any natural number is strictly positive. -/
theorem rad_pos (n : ℕ) : 0 < rad n :=
  Finset.prod_pos fun _ hp => (Nat.prime_of_mem_primeFactors hp).pos

/-- The radical of `n` divides `n`. -/
theorem rad_dvd (n : ℕ) : rad n ∣ n :=
  Nat.prod_primeFactors_dvd n

/-- For nonzero `n`, `rad n` does not exceed `n`. -/
theorem rad_le {n : ℕ} (hn : n ≠ 0) : rad n ≤ n :=
  Nat.le_of_dvd (Nat.pos_of_ne_zero hn) (rad_dvd n)

/-- The radical is multiplicative on coprime arguments. -/
theorem rad_mul {a b : ℕ} (h : a.Coprime b) : rad (a * b) = rad a * rad b := by
  rw [rad, rad, rad, h.primeFactors_mul, Finset.prod_union h.disjoint_primeFactors]

/-- The radical of a product divides the product of the radicals, without coprimality. -/
theorem rad_mul_dvd (a b : ℕ) : rad (a * b) ∣ rad a * rad b := by
  simpa only [rad_eq_radical] using UniqueFactorizationMonoid.radical_mul_dvd (a := a) (b := b)

/-- Cast to `ℝ`, `rad n` is at least `1`. -/
theorem one_le_rad_cast (n : ℕ) : (1 : ℝ) ≤ (rad n : ℝ) := by
  exact_mod_cast rad_pos n

/-- For a coprime pair, the radical of `a * b * (a + b)` splits into three factors. -/
theorem rad_mul_mul_add {a b : ℕ} (h : a.Coprime b) :
    rad (a * b * (a + b)) = rad a * rad b * rad (a + b) := by
  have ha : a.Coprime (a + b) := by simpa using h
  have hb : b.Coprime (a + b) := by simpa using h.symm
  have hc : (a * b).Coprime (a + b) := Nat.Coprime.mul_left ha hb
  rw [rad_mul hc, rad_mul h]

end Abcbound
