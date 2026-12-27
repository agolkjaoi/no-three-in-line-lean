import NTL157.TuneSpec

/-! Scalar inequalities for the simple and mixed shift rules. The
lower bound on A absorbs both the fixed fee and the dyadic count. -/
set_option autoImplicit false
namespace NTL157.Tune.Move

variable {M J A Q W V c i j : ℕ} {L z : ℝ} (h : Fits M J A Q W V c i j L z)
include h

theorem large :
    (10:ℝ)^31 ≤ A ∧ z ≤ A ∧ 4*10^31*z ≤ A := by
  have hL : (4:ℝ)*10^31 ≤ L := le_trans (by norm_num) h.big
  have ht : 4*10^31*z ≤ A := by
    rw [mul_comm]
    exact (mul_le_mul_of_nonneg_left hL (zero_le_one.trans h.scale)).trans h.longStep
  exact ⟨by linarith only [ht,h.scale],by linarith only [ht,h.scale],ht⟩

private theorem power_two :
    z^2 * (10:ℝ)^31 ≤ (A:ℝ)^2 ∧
    z^2 * (8*L*10^31) ≤ (A:ℝ)^2 := by
  have hL : 1 ≤ L := le_trans (by norm_num) h.big
  have hsq := pow_le_pow_left₀
    (mul_nonneg (zero_le_one.trans h.scale) (zero_le_one.trans hL)) h.longStep 2
  rw [mul_pow] at hsq
  have hh : 8*L*10^31 ≤ L^2 := by
    rw [mul_comm 8, mul_assoc, sq]
    exact mul_le_mul_of_nonneg_left (le_trans (by norm_num) h.big) (zero_le_one.trans hL)
  constructor
  · exact (mul_le_mul_of_nonneg_left (show (10:ℝ)^31 ≤ L^2 by linarith only [hL,hh])
      (sq_nonneg z)).trans hsq
  · exact (mul_le_mul_of_nonneg_left hh (sq_nonneg z)).trans hsq

theorem simple (hw : (M:ℝ) ≤ 2*z^2*W) :
    (M:ℝ)*10^31 ≤ (A:ℝ)*(2*(↑(A*W : ℕ):ℝ)) := by
  push_cast
  have hh := (power_two h).1
  linarith only [hw,mul_le_mul_of_nonneg_right hh (Nat.cast_nonneg W)]

theorem mixed (hw : (M:ℝ) ≤ 2*z^3*W) (hv : (M:ℝ) ≤ 2*z^2*V) :
    (M:ℝ)*10^31 ≤ (A:ℝ)^2*(2*(↑(A*W : ℕ):ℝ)) ∧
    (2001:ℝ)*M*((Nat.log 2 (2*A):ℝ)+2)*10^31 ≤ (A:ℝ)^2*(↑(2001*V : ℕ):ℝ) := by
  push_cast
  have hz := zero_le_one.trans h.scale
  have hL : 0 ≤ L := le_trans (by norm_num) h.big
  obtain ⟨ha,hb⟩ := power_two h
  constructor
  · have hh := mul_le_mul ha (large h).2.1 hz (sq_nonneg (A:ℝ))
    linarith only [hw,mul_le_mul_of_nonneg_right hh (Nat.cast_nonneg W)]
  · linarith only [mul_le_mul_of_nonneg_right hb (Nat.cast_nonneg V),
      mul_le_mul_of_nonneg_right hv hL,
      mul_le_mul_of_nonneg_left h.logBound (Nat.cast_nonneg M)]

end NTL157.Tune.Move

#print axioms NTL157.Tune.Move.large
#print axioms NTL157.Tune.Move.simple
#print axioms NTL157.Tune.Move.mixed
