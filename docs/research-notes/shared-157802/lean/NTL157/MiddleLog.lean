import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Data.Nat.Log
import Mathlib.Tactic.Linarith

/-! Convert a power-66 logarithmic ratio bound to an explicit
fraction of log n. The scaled tangent estimate avoids square roots. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Middle

theorem log_ratio {n B J : ℕ} (hl : (10:ℝ)^100 ≤ Real.log n) (hJ : 0 < J)
    (hb : (B:ℝ) ≤ J*(Real.log n)^66) :
    (Nat.log 2 (B/J):ℝ) + 1 ≤ Real.log n / 10^46 := by
  have hn : 0 < Real.log n := (by norm_num : (0:ℝ)<10^100).trans_le hl
  have hm : (2:ℝ)^Nat.log 2 (B/J) ≤ (Real.log n)^66 := by
    by_cases hz : B/J = 0
    · rw [hz,Nat.log_zero_right,pow_zero]
      exact one_le_pow₀ ((by norm_num : (1:ℝ) ≤ 10^100).trans hl)
    have ht : (2:ℝ)^Nat.log 2 (B/J) ≤ (↑(B/J:ℕ):ℝ) := by
      exact_mod_cast Nat.pow_log_le_self 2 hz
    refine ht.trans (le_of_mul_le_mul_left ?_ (Nat.cast_pos.mpr hJ))
    exact (show (J:ℝ) * ↑(B/J:ℕ) ≤ B by
      rw [mul_comm]
      exact_mod_cast Nat.div_mul_le_self B J).trans hb
  have he : (1:ℝ)/2 ≤ Real.log 2 := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<2⁻¹)
    rw [Real.log_inv] at h
    linarith only [h]
  have hp := Real.log_le_log (by positivity) hm
  rw [Real.log_pow,Real.log_pow] at hp
  have hs := Real.log_le_sub_one_of_pos (by positivity : 0 < Real.log n / 10^49)
  rw [Real.log_div hn.ne' (by norm_num), Real.log_pow] at hs
  have ht := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<10)
  linarith only [hp,hl,hs,ht,
    mul_le_mul_of_nonneg_left he (Nat.cast_nonneg (Nat.log 2 (B/J)) : (0:ℝ) ≤ _)]

end NTL157.Middle

#print axioms NTL157.Middle.log_ratio
