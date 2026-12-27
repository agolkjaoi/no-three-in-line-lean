import NTL157.Envelope
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-!
# Part E. Transferring the table exponent to the retirement test

The amplification factor and baseline mass give a pointwise inverse
power bound. Taking logarithms supplies the additive gap with the same
correction log C at all positive predicted sites.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale

theorem role_peak {n C m P : ℝ} (v : Table.Role) (hn : 0 < n) (hc : 0 ≤ C)
    (mass : m ≤ C*P/(2*n)) (gain : P ≤ 2*n^(1-Table.alpha v)) :
    m ≤ C / n^(Table.alpha v) := by
  calc
    m ≤ C*P/(2*n) := mass
    _ ≤ C*(2*n^(1-Table.alpha v))/(2*n) :=
      div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left gain hc) (by positivity)
    _ = C / n^(Table.alpha v) := by
      have hp := Real.rpow_pos_of_pos hn (Table.alpha v)
      rw [Real.rpow_sub hn, Real.rpow_one]
      field_simp

theorem role_gap {n ε m R C : ℝ} (v : Table.Role) (hn : 1 ≤ n) (he : 0 < ε)
    (hc : 0 < C) (hm : 0 < m) (peak : m ≤ C / n^(Table.alpha v))
    (risk : R ≤ (Table.alpha v - 2*ε)*Real.log n) :
    R ≤ Real.log n ∧ R + 2*ε*Real.log n ≤ Real.log (1/m) + Real.log C := by
  constructor
  · have ha : Table.alpha v ≤ 1 := by
      unfold Table.alpha
      exact sub_le_self _ (by positivity)
    exact risk.trans (mul_le_of_le_one_left (Real.log_nonneg hn) (by linarith only [ha,he]))
  · have hn' : 0 < n := lt_of_lt_of_le zero_lt_one hn
    have hl := Real.log_le_log hm peak
    rw [Real.log_div hc.ne' (Real.rpow_pos_of_pos hn' _).ne',Real.log_rpow hn'] at hl
    rw [Real.log_div one_ne_zero hm.ne',Real.log_one]
    linarith only [risk,hl]

end NTL157.Scale

#print axioms NTL157.Scale.role_peak
#print axioms NTL157.Scale.role_gap
