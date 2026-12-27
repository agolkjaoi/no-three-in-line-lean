import NTL157.TuneShiftPower

/-! For the common phase, a single integer R suffices. Using the
floor plus one avoids a divisibility case at the endpoint. -/
set_option autoImplicit false
namespace NTL157.Tune.Move

variable {M J A Q W V c i j : ℕ} {L z : ℝ} (h : Fits M J A Q W V c i j L z)
include h

theorem wide (hw : (M:ℝ) ≤ 2*z*W) : M ≤ 2*(A*W) := by
  have hu := mul_le_mul_of_nonneg_right (large h).2.1 (Nat.cast_nonneg W)
  exact_mod_cast (show (M:ℝ) ≤ 2*((A:ℝ)*W) by linarith only [hw,hu])

private theorem span (hv : z*V ≤ 2*(M:ℝ)) (hw : (M:ℝ) ≤ 2*z^2*W) :
    Q * (2001 * V) ≤ 2 * 2001 * (A * W) := by
  have hz : 0 < z := lt_of_lt_of_le zero_lt_one h.scale
  have hp := mul_le_mul_of_nonneg_left h.factor hz.le
  have hb : z*(4*Q) ≤ (A:ℝ) := hp.trans h.longStep
  have hh := mul_le_mul_of_nonneg_right hb
    (show 0 ≤ z*(W:ℝ) by positivity)
  have hs : (Q:ℝ)*V ≤ (A:ℝ)*W := by
    apply le_of_mul_le_mul_left _ hz
    linarith only [hh,mul_le_mul_of_nonneg_left hv (Nat.cast_nonneg Q),
      mul_le_mul_of_nonneg_left hw (Nat.cast_nonneg Q)]
  have ht : Q*V ≤ A*W := by exact_mod_cast hs
  linarith only [ht, Nat.zero_le (A*W)]

theorem common (hv : (M:ℝ) ≤ 2*z*V) (hu : z*V ≤ 2*(M:ℝ))
    (hw : (M:ℝ) ≤ 2*z^2*W) :
    ∃ R : ℕ, 2001*M ≤ Q*A*R ∧ Q*(2001*V) ≤ 2*2001*(A*W) ∧
      (R:ℝ)*10^31 ≤ (↑(2001*V : ℕ):ℝ) := by
  let a := 2001*M/A
  refine ⟨a+1,?_,span h hu hw,?_⟩
  · have hp := h.pos.2.2.2.2
    have hh : 2001*M < (a+1)*A := (Nat.div_lt_iff_lt_mul hp).mp (Nat.lt_succ_self _)
    rw [mul_comm (a+1)] at hh
    exact hh.le.trans (Nat.mul_le_mul_right _ (Nat.le_mul_of_pos_left _ h.stride))
  · have ha : (a:ℝ)*A ≤ 2001*(M:ℝ) := by
      exact_mod_cast Nat.div_mul_le_self (2001*M) A
    have hz : 0 < z := lt_of_lt_of_le zero_lt_one h.scale
    have hb : (a:ℝ)*10^31 ≤ 1001*(V:ℝ) := by
      apply le_of_mul_le_mul_left _ hz
      linarith only [ha,mul_le_mul_of_nonneg_left (large h).2.2 (Nat.cast_nonneg a),hv,
        mul_nonneg hz.le (Nat.cast_nonneg V)]
    have hc : (10:ℝ)^32 ≤ V := by exact_mod_cast h.pivot
    push_cast
    linarith only [hb,hc]

end NTL157.Tune.Move

#print axioms NTL157.Tune.Move.wide
#print axioms NTL157.Tune.Move.common
