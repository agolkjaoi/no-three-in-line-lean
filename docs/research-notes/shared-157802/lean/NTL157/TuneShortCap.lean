import NTL157.ShortRate
import NTL157.Handoff

/-! D5. A single scale comparison pays for all three nonzero
short caps. Only one factor of L is needed, even in the cubic case. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

variable {M J W V c i j : ℕ} {L z : ℝ}

private theorem line_count (hj : 0 < J) (hw : 0 < W) :
    2*(2*J*W)+1 ≤ 5*J*W := by
  have hp : 1 ≤ J*W := Nat.mul_pos hj hw
  linarith only [hp]

theorem short_pay {C e : ℕ} (hm : 0 < M) (hl : (10:ℝ)^100 ≤ L)
    (hj : J*L ≤ z) (he : e ≠ 0) (hc : C ≤ 165*J^e*(2001*W))
    (hz : z^e*W ≤ 4*M) :
    (C:ℝ)/M ≤ tol^2/(432*441) := by
  have hL : 1 ≤ L := le_trans (by norm_num) hl
  have hp : (J:ℝ)^e * 10^100 ≤ z^e := by
    refine (mul_le_mul_of_nonneg_left (hl.trans (le_self_pow₀ hL he))
      (by positivity : 0 ≤ (J:ℝ)^e)).trans ?_
    rw [← mul_pow]
    exact pow_le_pow_left₀ (mul_nonneg (Nat.cast_nonneg _) (zero_le_one.trans hL)) hj _
  have hc' : (C:ℝ) ≤ 165*(J:ℝ)^e*(2001*W) := by exact_mod_cast hc
  have ht := mul_le_mul_of_nonneg_right hc' (by norm_num : (0:ℝ) ≤ 10^100)
  have hw := mul_le_mul_of_nonneg_right hp (Nat.cast_nonneg W : (0:ℝ) ≤ _)
  rw [div_le_iff₀ (by positivity)]
  unfold tol
  linarith only [ht,hw,hz,Nat.cast_nonneg M (α := ℝ)]

theorem short_cap (hm : 0 < M) (hl : (10:ℝ)^100 ≤ L)
    (hj : J*L ≤ z) (hj' : 0 < J) (hw : 0 < W)
    (hs : i = j → c ≠ i → z^2*W ≤ 2*M)
    (hd : i ≠ j → z^3*W ≤ 2*M ∨ z^2*((W:ℝ)+V) ≤ 4*M) :
    ((Short.Triple.mk c i j J (2001*W)).cap (2001*V):ℝ)/M ≤ tol^2/(432*441) := by
  have hi := line_count hj' (by positivity : 0 < 2001*W)
  simp only [Short.Triple.cap,Nat.cast_inj]
  split
  · rename_i he
    split
    · simp only [Nat.cast_zero,zero_div]
      positivity
    · rename_i hn
      refine short_pay (W := W) (e := 2) hm hl hj (by decide) ?_
        ((hs he hn).trans (by linarith only [Nat.cast_nonneg M (α := ℝ)]))
      exact (Nat.mul_le_mul (by omega : 2*J ≤ 33*J) hi).trans_eq (by ring)
  · rename_i hn
    rcases hd hn with h|h
    · refine short_pay (W := W) (e := 3) hm hl hj (by decide) ?_
        (h.trans (by linarith only [Nat.cast_nonneg M (α := ℝ)]))
      exact (min_le_left _ _).trans ((Nat.mul_le_mul
        (Nat.mul_le_mul_left J (by omega : 2*J+1 ≤ 33*J)) hi).trans_eq (by ring))
    · refine short_pay (W := W+V) (e := 2) hm hl hj (by decide) ?_ (by simpa using h)
      have hi' := line_count hj' (by positivity : 0 < 2001*W+2001*V)
      exact (min_le_right _ _).trans ((Nat.mul_le_mul
        (by omega : 32*J+1 ≤ 33*J) hi').trans_eq (by ring))

end NTL157.Tune

#print axioms NTL157.Tune.short_pay
#print axioms NTL157.Tune.short_cap
