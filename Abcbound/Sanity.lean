module

public import Abcbound.Radical

/-!
# Checks that the statement says what is intended
-/

@[expose] public section

namespace Abcbound

/-- Every positive power of `2` has radical `2`. -/
theorem rad_two_pow {n : ℕ} (hn : n ≠ 0) : rad (2 ^ n) = 2 := by
  simp [rad, Nat.primeFactors_prime_pow hn Nat.prime_two]

/-- Dropping the coprimality hypothesis makes the statement false: the triples
`2 ^ n + 2 ^ n = 2 ^ (n + 1)` all have radical `2`. -/
theorem not_bound_without_coprime :
    ¬ ∀ ε : ℝ, 0 < ε → ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → a + b = c →
      (c : ℝ) < K * (rad (a * b * c) : ℝ) ^ (1 + ε) := by
  intro h
  obtain ⟨K, hK⟩ := h 1 one_pos
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (K * 4) (one_lt_two : (1 : ℝ) < 2)
  have h1 := hK (2 ^ n) (2 ^ n) (2 ^ (n + 1)) (by positivity) (by positivity) (by ring)
  have hrad : rad (2 ^ n * 2 ^ n * 2 ^ (n + 1)) = 2 := by
    rw [← pow_add, ← pow_add]
    exact rad_two_pow (by omega)
  rw [hrad] at h1
  have h2 : ((2 : ℕ) : ℝ) ^ ((1 : ℝ) + 1) = 4 := by norm_num
  rw [h2] at h1
  have h3 : (2 : ℝ) ^ n ≤ 2 ^ (n + 1) := pow_le_pow_right₀ one_le_two (Nat.le_succ n)
  push_cast at h1
  linarith

/-- The exponent `1 + ε` cannot be lowered to `1`: no constant `K` gives
`c < K * rad (a * b * c)` for all coprime triples. The witnesses are
`1 + (3 ^ (2 ^ n) - 1) = 3 ^ (2 ^ n)`, where `2 ^ (n + 1)` divides `3 ^ (2 ^ n) - 1`. -/
theorem not_bound_with_exponent_one :
    ¬ ∃ K : ℝ, ∀ a b c : ℕ, 0 < a → 0 < b → a.Coprime b → a + b = c →
      (c : ℝ) < K * (rad (a * b * c) : ℝ) := by
  rintro ⟨K, hK⟩
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (K * 3) (one_lt_two : (1 : ℝ) < 2)
  have hone : 1 < 3 ^ (2 ^ n) := Nat.one_lt_pow (by positivity) (by norm_num)
  have hdvd : 2 ^ (n + 1) ∣ 3 ^ (2 ^ n) - 1 := by
    have h := Nat.ModEq.pow_totient (Nat.Coprime.pow_right (n + 1) (by decide : Nat.Coprime 3 2))
    rw [Nat.totient_prime_pow_succ Nat.prime_two, Nat.add_one_sub_one, mul_one] at h
    exact (Nat.modEq_iff_dvd' hone.le).mp h.symm
  obtain ⟨m, hm⟩ := hdvd
  obtain ⟨b, hb⟩ : ∃ b, b = 3 ^ (2 ^ n) - 1 := ⟨_, rfl⟩
  have hsum : 1 + b = 3 ^ (2 ^ n) := by omega
  have hb0 : 0 < b := by omega
  have hm0 : m ≠ 0 := by
    rintro rfl
    omega
  have hradb : rad b ≤ 2 * m := by
    rw [hb, hm]
    calc
      rad (2 ^ (n + 1) * m) ≤ rad (2 ^ (n + 1)) * rad m :=
        Nat.le_of_dvd (Nat.mul_pos (rad_pos _) (rad_pos _)) (rad_mul_dvd _ _)
      _ ≤ 2 * m := by
        rw [rad_two_pow (Nat.succ_ne_zero n)]
        exact Nat.mul_le_mul_left 2 (rad_le hm0)
  have hrad : rad (1 * b * (1 + b)) = rad b * 3 := by
    rw [rad_mul_mul_add (Nat.coprime_one_left b), rad_one, one_mul, hsum]
    congr 1
    simp [rad, Nat.primeFactors_prime_pow (pow_ne_zero n two_ne_zero) Nat.prime_three]
  have hsmall : 2 ^ n * rad b < 1 + b := by
    calc
      2 ^ n * rad b ≤ 2 ^ n * (2 * m) := Nat.mul_le_mul_left _ hradb
      _ = b := by rw [hb, hm, pow_succ, mul_assoc]
      _ < 1 + b := by omega
  have h1 := hK 1 b (1 + b) one_pos hb0 (Nat.coprime_one_left b) rfl
  rw [hrad] at h1
  have h2 : (2 : ℝ) ^ n * (rad b : ℝ) < ((1 + b : ℕ) : ℝ) := by exact_mod_cast hsmall
  have h3 : (0 : ℝ) < (rad b : ℝ) := by exact_mod_cast rad_pos b
  have h4 := mul_lt_mul_of_pos_right hn h3
  push_cast at h1 h2
  linarith

end Abcbound
