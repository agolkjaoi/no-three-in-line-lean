import NTL157.TuneSpec
import NTL157.TuneShortCap

/-! The common scalar conditions cover the entire short batch. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

variable {M J A Q W V c i j : ℕ} {L z : ℝ}

theorem Fits.short (h : Fits M J A Q W V c i j L z) :
    let d : Short.Triple := ⟨c,i,j,J,2001*W⟩
    2001*(16*J) < M ∧
    (i ≠ j → 18*(2001*W+2001*V) < M) ∧
    (i = j → c = i → 2*J*(2001*W+2001*V) < 2001*M) ∧
    (d.cap (2001*V):ℝ) / M ≤ tol^2/(432*441) := by
  obtain ⟨hm,hw,_,hj,_⟩ := h.pos
  have hm' : (0:ℝ) < M := Nat.cast_pos.mpr hm
  have hL : (10:ℝ)^6 < L := lt_of_lt_of_le (by norm_num) h.big
  have hl : 1 ≤ L := le_trans (by norm_num) hL.le
  refine ⟨?_,?_,?_,short_cap hm h.big h.shortStep hj hw h.shared h.distinct⟩
  · have hz : z ≤ z*L := le_mul_of_one_le_right (zero_le_one.trans h.scale) hl
    apply (Nat.cast_lt (α := ℝ)).mp
    push_cast
    linarith only [h.shortStep,hz,h.longStep,(Nat.cast_le (α := ℝ)).mpr h.upper,
      mul_lt_mul_of_pos_left hL (Nat.cast_pos.mpr hj : (0:ℝ) < J)]
  · intro _
    apply (Nat.cast_lt (α := ℝ)).mp
    push_cast
    apply lt_of_mul_lt_mul_right _ (zero_le_one.trans hl)
    linarith only [h.near,h.far,mul_lt_mul_of_pos_left hL hm',hm']
  · intro hij hci
    apply (Nat.cast_lt (α := ℝ)).mp
    push_cast
    apply lt_of_mul_lt_mul_right _ (zero_le_one.trans hl)
    have hs := mul_le_mul_of_nonneg_right h.shortStep
      (by positivity : 0 ≤ (W:ℝ)+V)
    linarith only [hs,h.equal hij hci,mul_lt_mul_of_pos_left hL hm',hm']

end NTL157.Tune

#print axioms NTL157.Tune.Fits.short
