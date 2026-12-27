import NTL157.LowRisk
import NTL157.Slack
import NTL157.Handoff
import Mathlib.Analysis.SpecialFunctions.Log.Basic

/-!
The pointwise costs in the two line tests follow from the table scales.
We only need A and B separately bounded by log n. The lower cutoff on U
is deliberately loose and concerns just these two scalar inequalities.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale

private theorem low_scalar {n : ℕ} {U A L : ℝ} (root : U^128 = (n:ℝ))
    (large : (10:ℝ)^60 ≤ U) (hl : 1 ≤ L) (ha : A ≤ L) :
    Plane.Plan.lowCost n 9 U A ≤ 2*(Slack.gamma/8*L) := by
  have h1 : 1 ≤ U := le_trans (by norm_num) large
  have hu : 0 < U := zero_lt_one.trans_le h1
  have hn : 0 < (n:ℝ) := root ▸ pow_pos hu 128
  have hi : 1/U ≤ 1/10^60 := one_div_le_one_div_of_le (by norm_num) large
  have hm : (Four.boundary U:ℝ)*U ≤ (n:ℝ) := by
    calc
      _ ≤ U^12*U := mul_le_mul_of_nonneg_right (Nat.floor_le (by positivity)) hu.le
      _ = U^13 := (pow_succ U 12).symm
      _ ≤ U^128 := pow_le_pow_right₀ h1 (by decide)
      _ = _ := root
  have hd : 8*(2*(9/(n:ℝ))^2)*n*Four.boundary U ≤ 1296*(1/U) := by
    field_simp
    linarith only [hm]
  have he : (1+U)*(1/(4*U^2)) ≤ 1/U := by
    field_simp
    linarith only [h1]
  have hL : 0 ≤ L := zero_le_one.trans hl
  have h2 : 1+1/U ≤ 2 := by linarith only [hi]
  have hd' := mul_le_mul h2 hd (by positivity) (by norm_num)
  unfold Plane.Plan.lowCost Slack.gamma
  linarith only [he,hd',hi,hl,mul_le_mul_of_nonneg_left ha (by positivity : 0 ≤ 1/U),
    mul_le_mul_of_nonneg_right hi hL]

private theorem high_scalar {U B L : ℝ} (large : (10:ℝ)^60 ≤ U)
    (hl : 1 ≤ L) (hb : B ≤ L) :
    (4*(21:ℝ)*9/U)^2/2*(B+Slack.gamma/8*L) ≤ tol/6*(Slack.gamma/8*L)^2 := by
  have hu : 0 < U := lt_of_lt_of_le (by norm_num) large
  have hL : 0 ≤ L := zero_le_one.trans hl
  have cap : 4*(21:ℝ)*9/U ≤ 4*21*9/10^60 :=
    div_le_div_of_nonneg_left (by norm_num) (by norm_num) large
  calc
    _ ≤ (4*(21:ℝ)*9/U)^2/2*(2*L) := by
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      unfold Slack.gamma
      linarith only [hb,hL]
    _ ≤ (4*(21:ℝ)*9/10^60)^2/2*(2*L) :=
      mul_le_mul_of_nonneg_right
        (div_le_div_of_nonneg_right (pow_le_pow_left₀ (by positivity) cap 2) (by norm_num))
        (by positivity)
    _ ≤ _ := by
      unfold tol Slack.gamma
      linarith only [hL,mul_le_mul_of_nonneg_left hl hL]

theorem point_costs {n : ℕ} {U A B T : ℝ} (root : U^128 = (n:ℝ))
    (large : (10:ℝ)^60 ≤ U) (hl : 1 ≤ Real.log n)
    (ha : A ≤ Real.log n) (hb : B ≤ Real.log n) (ht : T = Slack.gamma/8*Real.log n) :
    Plane.Plan.lowCost n 9 U A ≤ 2*T ∧
      (4*(21:ℝ)*9/U)^2/2*(B+T) ≤ tol/6*T^2 := by
  rw [ht]
  exact ⟨low_scalar root large hl ha, high_scalar large hl hb⟩

end NTL157.Scale

#print axioms NTL157.Scale.point_costs
