import NTL157.ScaleRoot
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.FieldSimp

/-! One cutoff for both filter errors and the variable line threshold. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale

theorem cutoff (A : ℝ) {b t : ℝ} (hb : 0 < b) (ht : 0 < t) :
    ∃ Y : ℝ, ∀ y : ℝ, Y ≤ y →
      2/y^16 ≤ 1/y^2 ∧ A/y^16 ≤ 1/y^2 ∧ 1/y^2 ≤ t ∧ 1/(2*y^16) < b := by
  refine ⟨max (max 2 A) (max (1/b) (1/t)),?_⟩
  intro y hy
  obtain ⟨ha,hc⟩ := max_le_iff.mp hy
  obtain ⟨h2,hA⟩ := max_le_iff.mp ha
  obtain ⟨hB,hT⟩ := max_le_iff.mp hc
  have hp : 0 < y := by linarith only [h2]
  have h1 : 1 ≤ y := by linarith only [h2]
  have pow3 : y^3 ≤ y^16 := pow_le_pow_right₀ h1 (by decide)
  have main : y / y^16 ≤ 1/y^2 := by
    rw [div_le_div_iff₀ (by positivity) (by positivity), one_mul]
    exact le_trans (le_of_eq (by ring)) pow3
  refine ⟨(div_le_div_of_nonneg_right h2 (by positivity)).trans main,
    (div_le_div_of_nonneg_right hA (by positivity)).trans main,?_,?_⟩
  · rw [div_le_iff₀ (by positivity)]
    apply le_trans ((div_le_iff₀ ht).mp hT)
    rw [mul_comm y]
    exact mul_le_mul_of_nonneg_left (by nlinarith only [h1]) ht.le
  · rw [div_lt_iff₀ (by positivity)]
    have yl : y ≤ y^16 := by
      simpa only [pow_one] using pow_le_pow_right₀ h1 (show (1:ℕ) ≤ 16 by decide)
    apply lt_of_le_of_lt ((div_le_iff₀ hb).mp hB)
    rw [mul_comm y]
    exact mul_lt_mul_of_pos_left (by linarith only [yl,hp]) hb

theorem fixed_degree (C : ℝ) {z : ℝ} (hz : 0 < z) :
    ∃ d : ℕ, 8*(6*C)^2 ≤ d*z^2 := by
  obtain ⟨d,hd⟩ := exists_nat_gt (8*(6*C)^2 / z^2)
  exact ⟨d,(div_le_iff₀ (by positivity)).mp hd.le⟩

end NTL157.Scale

#print axioms NTL157.Scale.cutoff
#print axioms NTL157.Scale.fixed_degree
