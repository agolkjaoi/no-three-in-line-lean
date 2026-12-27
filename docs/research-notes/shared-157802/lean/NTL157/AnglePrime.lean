import NTL157.AnglePrimeDilate

/-! An interval of primitive slopes, with the cost of both endpoints
included in the additive constant. No limiting density theorem is needed. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Finset

private theorem log_multiplier : Real.log Slack.K ≤ 81 := by
  have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ) < 10)
  rw [Slack.K, Nat.cast_pow, Nat.cast_ofNat, Real.log_pow, Nat.cast_ofNat]
  linarith only [h]

theorem primitive_interval {n : ℕ} {β a b : ℝ}
    (hn : 1 ≤ n) (hβ : 0 ≤ β) (ha : 0 ≤ a) (hab : a ≤ b) (hb : b ≤ 1) :
    Slack.Q1 * primitive n β (fun t => if a ≤ t ∧ t ≤ b then 1 else 0) ≤
      β * Real.log n * (b-a) + 84 := by
  have hn' : 1 ≤ (n:ℝ) := by exact_mod_cast hn
  have hp : 0 < (n:ℝ) := zero_lt_one.trans_le hn'
  have hk : 1 ≤ Slack.K := by norm_num [Slack.K]
  have hk' : 0 < (Slack.K:ℝ) := Nat.cast_pos.mpr hk
  let D := Slack.K * ⌊(n:ℝ)^β⌋₊
  have hu := Real.one_le_rpow hn' hβ
  have hD : 1 ≤ D := Nat.mul_pos hk (Nat.le_floor (by simpa only [Nat.cast_one] using hu))
  have he : (D:ℝ) ≤ (Slack.K:ℝ)*(n:ℝ)^β := by
    unfold D
    rw [Nat.cast_mul]
    exact mul_le_mul_of_nonneg_left (Nat.floor_le (zero_le_one.trans hu)) hk'.le
  have hl := Real.log_le_log (Nat.cast_pos.mpr hD) he
  rw [Real.log_mul hk'.ne' (Real.rpow_pos_of_pos hp _).ne', Real.log_rpow hp] at hl
  have hh : Real.log D ≤ 81 + β * Real.log n := hl.trans (add_le_add_left log_multiplier _)
  refine (mul_le_mul_of_nonneg_right Slack.lower ?_).trans
    ((dilated_sum n Slack.K β a b).trans ((square_estimate hD hab).trans ?_))
  · unfold primitive
    apply sum_nonneg
    intro k _
    change 0 ≤ intervalTerm a b k
    unfold intervalTerm
    split <;> positivity
  · have hm := mul_le_mul_of_nonneg_left hh (sub_nonneg.mpr hab)
    linarith only [hm,ha,hb]

end NTL157.Angle

#print axioms NTL157.Angle.primitive_interval
