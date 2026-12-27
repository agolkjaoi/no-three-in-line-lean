import NTL157.PartnerBudget

/-! The two exceptional ranges together cost less than one ninth of the
per-board remainder allowance, per unit of unfiltered pivot mass. -/
set_option autoImplicit false
noncomputable section
namespace NTL157

theorem omit_rate {n D : ℕ} (hn : 0 < n) (hl : 1 ≤ Real.log n)
    (hd : (10:ℝ)^46 ≤ D) :
    (11 * (441 * (1458 * (Real.log n / 10^46)) +
      1296 * Stride.harm n / D)) / Partner.margin n ≤ tol^2/864 := by
  have hp : 0 ≤ Stride.harm n := by
    unfold Stride.harm
    exact Finset.sum_nonneg fun i _ => by positivity
  have ht := div_le_div_of_nonneg_left
    (by positivity : 0 ≤ 1296 * Stride.harm n) (by norm_num : (0:ℝ) < 10^46) hd
  have hb := (Stride.harm_log n).trans (Partner.binary_bound hn hl)
  rw [div_le_iff₀ (Partner.margin_pos hl)]
  unfold Partner.margin Slack.gamma tol
  linarith only [hl,ht,hb]

end NTL157

#print axioms NTL157.omit_rate
