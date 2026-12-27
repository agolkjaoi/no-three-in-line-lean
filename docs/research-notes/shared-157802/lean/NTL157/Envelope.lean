import NTL157.Table
import NTL157.Slack

/-!
Part F for the particular width vector. The score here is a real bound for
chord products. The interpolation and enclosure algorithms are external.
-/
noncomputable section
set_option autoImplicit false
open Finset

namespace NTL157.Table

def alpha (v : Role) : ℝ := 1 - ((modulus v : ℝ) + width v) / 1000000000000
def beta (v i j : Role) : ℝ := 1 - (discount v i j : ℝ) / F
def coeff (v i j : Role) : ℝ := (price v i j : ℝ) / F

theorem alpha_lower (v : Role) : 1/8 ≤ alpha v := by
  have h : modulus v + width v ≤ 872520289284 := by have := data v; omega
  have hr : (modulus v : ℝ) + width v ≤ 872520289284 := by exact_mod_cast h
  unfold alpha
  linarith

private lemma coeff_aux (x y : ℕ) (hxy : x + y = K) :
    (x : ℝ) / F = 1 - (y : ℝ) / F + Slack.cushion := by
  have hF : (F : ℝ) = 6000000000000 := by norm_num [F]
  have hK : (K : ℝ) = 6000000060000 := by
    have hk : K = 6000000060000 := by decide
    rw [hk]
    norm_num
  have hr : (x : ℝ) + y = K := by exact_mod_cast hxy
  have hc : Slack.cushion = 1/100000000 := by norm_num [Slack.cushion]
  rw [hF, hc]
  linarith only [hK, hr]

theorem coeff_eq (v i j : Role) : coeff v i j = beta v i j + Slack.cushion :=
  coeff_aux _ _ (Nat.sub_add_cancel ((discount_range v i j).2.trans (Nat.le_add_right _ _)))

theorem coeff_bounds (v i j : Role) : 0 ≤ beta v i j ∧ coeff v i j ≤ 1 := by
  have h := discount_range v i j
  have hf : 0 < F := by decide
  have hb : price v i j ≤ F := by unfold price K; omega
  have hfr : (0:ℝ) < F := by exact_mod_cast hf
  constructor
  · exact sub_nonneg.mpr ((div_le_one hfr).mpr (by exact_mod_cast h.2))
  · exact (div_le_one hfr).mpr (by exact_mod_cast hb)

/-- The external bound can already include chart and bin weights in g. -/
theorem table_slack {ι : Type*} (v : Role) (E : Finset ι) (x y : ι → Role)
    (g : ι → ℝ) (hg : ∀ i ∈ E, 0 ≤ g i)
    (hc : (∑ i ∈ E, coeff v (x i) (y i) * g i) ≤ 2*Slack.Q0*alpha v) :
    (∑ i ∈ E, beta v (x i) (y i) * g i) ≤
      2*Slack.Q1*(alpha v - Slack.gamma) := by
  refine Slack.weighted_slack E _ g (alpha_lower v) ?_ hg ?_
  · intro i _
    have hb := (coeff_bounds v (x i) (y i)).2
    rw [coeff_eq] at hb
    exact le_trans (le_add_of_nonneg_right (by norm_num [Slack.cushion])) hb
  · simpa only [coeff_eq] using hc

/-- No mask checks are required from individual leaves. -/
theorem shared_upper (v : Role) (E : Finset Role) (h p : Role → ℕ) (R L : ℕ)
    (hR : 0 < R) (hL : 0 < L)
    (hh : ∀ i ∈ univ, i ∉ E → h i = 0)
    (hl : L^2 ≤ F * ∑ i, ∑ j, h i * price v i j * h j)
    (hp : ∀ i ∈ E, R * (∑ j, price v i j * h j) ≤ L * p i)
    (J V : Role → ℝ) (hJ : ∀ i ∈ E, 0 ≤ J i)
    (hzero : ∀ i ∈ univ, i ∉ E → J i = 0)
    (p₀ U : ℝ) (hfloor : 0 ≤ p₀) (hlow : ∀ i ∈ E, p₀ ≤ p i)
    (htotal : (∑ i, J i) ≤ U) (hchord : ∀ i ∈ E, J i ≤ V i) :
    Price.form univ (coeff v) J J ≤
      ((p₀ * U + ∑ i ∈ E, ((p i : ℝ) - p₀) * V i) / R)^2 :=
  Price.envelope_from_checks (subset_univ E) masks (price v) K (fun _ => 1) (bit v)
    h p F R L (by decide) hR hL (fun i _ j _ => entry v i j) hh hl hp
    J V hJ hzero p₀ U hfloor hlow htotal hchord

end NTL157.Table

#print axioms NTL157.Table.shared_upper
#print axioms NTL157.Table.table_slack
