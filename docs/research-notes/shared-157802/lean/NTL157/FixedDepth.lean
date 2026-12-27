import Mathlib.Analysis.SpecificLimits.Normed
import Mathlib.Analysis.Complex.Exponential
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
# Part E. One depth chosen before the board size

Setting t = ε/(384 k²) fixes the common exponential prefactor for line
and retirement alarms at exp 1. The denominator t⁴ in the fourth-moment
bound then costs a polynomial of degree eight in k. Both rates become
arbitrarily small at one common depth above the pair summation threshold.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale
open Filter Topology

private theorem factor_line {ε r : ℝ} (C : ℝ) {k : ℕ}
    (he : 0 < ε) (hr : 0 < r) (hk : 4 ≤ k) :
    Real.exp 1 * (16*(6*C)^4 * r^(k-4) / (ε/(384*(k:ℝ)^2))^4) =
      ((k:ℝ)^8 * r^k) * (Real.exp 1 * (16*(6*C)^4) * (384/ε)^4 / r^4) := by
  rw [pow_sub₀ r hr.ne' hk]
  have hk' : 0 < (k:ℝ) := by exact_mod_cast (show 0 < k by omega)
  field_simp

theorem choose_depth {ε C τ : ℝ} (he : 0 < ε) (he1 : ε ≤ 1) (hc : 0 < C) (ht : 0 < τ) :
    ∃ k : ℕ, 4096 < k ∧
      Real.exp 1 * (16*(6*C)^4 * ((1+ε/8)⁻¹)^(k-4) / (ε/(384*(k:ℝ)^2))^4) ≤ τ ∧
      Real.exp 1 * (1-ε/2)^k ≤ τ := by
  let r := (1+ε/8)⁻¹
  have hr : 0 < r := by unfold r; positivity
  have hr1 : r < 1 := by
    rw [show r = 1/(1+ε/8) from (one_div _).symm,div_lt_iff₀ (by positivity)]
    linarith only [he]
  let M := Real.exp 1 * (16*(6*C)^4) * (384/ε)^4 / r^4
  have hM : 0 < M := by unfold M; positivity
  have hl := (tendsto_pow_const_mul_const_pow_of_lt_one 8 hr.le hr1).eventually
    (gt_mem_nhds (div_pos ht hM))
  have hq : 0 ≤ 1-ε/2 := by linarith only [he1]
  have hq1 : 1-ε/2 < 1 := by linarith only [he]
  have hw := (tendsto_pow_atTop_nhds_zero_of_lt_one hq hq1).eventually
    (gt_mem_nhds (div_pos ht (Real.exp_pos 1)))
  obtain ⟨k,hk,hL,hW⟩ := ((eventually_gt_atTop (4096:ℕ)).and (hl.and hw)).exists
  refine ⟨k,hk,?_,?_⟩
  · rw [factor_line C he hr (by omega : 4 ≤ k)]
    exact ((lt_div_iff₀ hM).mp hL).le
  · rw [mul_comm]
    exact ((lt_div_iff₀ (Real.exp_pos 1)).mp hW).le

end NTL157.Scale

#print axioms NTL157.Scale.choose_depth
