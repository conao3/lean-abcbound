import Abcbound.Equivalent

/-!
# The quality form of the abc conjecture
-/

namespace Abcbound

/-- The logarithmic quality of a triple. For positive summands with `a + b = c`,
the denominator is strictly positive. On degenerate inputs where `a * b * c ≤ 1` or `c = 0`,
`Real.log 0 = 0`, `Real.log 1 = 0`, and Lean's division by zero convention yield `0`. -/
noncomputable def abcQuality (a b c : ℕ) : ℝ :=
  Real.log (c : ℝ) / Real.log (rad (a * b * c) : ℝ)

/-- For positive summands, a quality threshold is the same as a strict power bound
on the radical. This comparison does not require coprimality. -/
theorem lt_abcQuality_iff {a b c : ℕ} (ha : 0 < a) (hb : 0 < b) (hsum : a + b = c)
    {q : ℝ} : q < abcQuality a b c ↔ (rad (a * b * c) : ℝ) ^ q < c := by
  have hc : 1 < c := by omega
  have hprod : 1 < a * b * c := by
    calc
      1 < c := hc
      _ = 1 * c := (one_mul c).symm
      _ ≤ (a * b) * c := Nat.mul_le_mul_right c (Nat.succ_le_of_lt (Nat.mul_pos ha hb))
  have hr : (1 : ℝ) < (rad (a * b * c) : ℝ) := by
    exact_mod_cast one_lt_rad_iff.mpr hprod
  have hr0 : (0 : ℝ) < (rad (a * b * c) : ℝ) := zero_lt_one.trans hr
  have hc0 : (0 : ℝ) < (c : ℝ) := by exact_mod_cast (zero_lt_one.trans hc)
  rw [abcQuality, lt_div_iff₀ (Real.log_pos hr), ← Real.log_rpow hr0,
    Real.log_lt_log_iff (Real.rpow_pos_of_pos hr0 q) hc0]

/-- The quality form: for each `ε > 0`, only finitely many coprime positive triples
with `a + b = c` have logarithmic quality strictly greater than `1 + ε`. -/
def ABCConjectureQuality : Prop :=
  ∀ ε : ℝ, 0 < ε → {t : ℕ × ℕ × ℕ | 0 < t.1 ∧ 0 < t.2.1 ∧ t.1.Coprime t.2.1 ∧
    t.1 + t.2.1 = t.2.2 ∧ 1 + ε < abcQuality t.1 t.2.1 t.2.2}.Finite

/-- The finiteness form and the quality form of the abc conjecture are equivalent. -/
theorem abcConjectureFinite_iff_quality : ABCConjectureFinite ↔ ABCConjectureQuality := by
  constructor
  · intro h ε hε
    apply (h ε hε).subset
    rintro ⟨a, b, c⟩ ⟨ha, hb, hab, hsum, hq⟩
    exact ⟨ha, hb, hab, hsum, (lt_abcQuality_iff ha hb hsum).mp hq⟩
  · intro h ε hε
    apply (h ε hε).subset
    rintro ⟨a, b, c⟩ ⟨ha, hb, hab, hsum, hr⟩
    exact ⟨ha, hb, hab, hsum, (lt_abcQuality_iff ha hb hsum).mpr hr⟩

/-- The constant form and the quality form of the abc conjecture are equivalent. -/
theorem abcConjecture_iff_quality : ABCConjecture ↔ ABCConjectureQuality :=
  abcConjecture_iff_finite.trans abcConjectureFinite_iff_quality

end Abcbound
