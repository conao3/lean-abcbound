import Abcbound

-- Radical
#print axioms Abcbound.rad_eq_radical
#print axioms Abcbound.rad_zero
#print axioms Abcbound.rad_prime
#print axioms Abcbound.one_lt_rad_iff
#print axioms Abcbound.rad_pos
#print axioms Abcbound.rad_dvd
#print axioms Abcbound.rad_le
#print axioms Abcbound.rad_mul
#print axioms Abcbound.one_le_rad_cast
#print axioms Abcbound.rad_mul_mul_add

-- Sanity
#print axioms Abcbound.rad_one
#print axioms Abcbound.rad_twelve
#print axioms Abcbound.rad_one_mul_eight_mul_nine
#print axioms Abcbound.rad_two_pow
#print axioms Abcbound.not_bound_without_coprime

-- Equivalent
#print axioms Abcbound.pairwise_coprime_iff
#print axioms Abcbound.abcConjecture_iff_pairwise
#print axioms Abcbound.abcConjecture_of_finite
#print axioms Abcbound.finite_of_abcConjecture
#print axioms Abcbound.abcConjecture_iff_finite

-- Quality
#print axioms Abcbound.lt_abcQuality_iff
#print axioms Abcbound.abcConjectureFinite_iff_quality
#print axioms Abcbound.abcConjecture_iff_quality
