import NTL157.PartnerTarget

/-! Fixed loss in the common-form comparison. A constant accuracy
works even for the smallest width exponent in the corrected table. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset
open scoped Classical

def accuracy : ℝ := 1/10^46
def margin (n : ℕ) := Slack.gamma*Real.log n/16

theorem binary_bound {n : ℕ} (hn : 0 < n) (hl : 1 ≤ Real.log n) :
    (Nat.log 2 n:ℝ)+2 ≤ 4*Real.log n := by
  have he : (1:ℝ)/2 ≤ Real.log 2 := by
    have h := Real.log_le_sub_one_of_pos (by norm_num : (0:ℝ)<2⁻¹)
    rw [Real.log_inv] at h
    linarith only [h]
  have hm : (2:ℝ)^Nat.log 2 n ≤ n := by exact_mod_cast Nat.pow_log_le_self 2 hn.ne'
  have hp := Real.log_le_log (by positivity) hm
  rw [Real.log_pow] at hp
  linarith only [hp,hl,mul_le_mul_of_nonneg_left he (Nat.cast_nonneg (Nat.log 2 n) : (0:ℝ) ≤ _)]

theorem margin_pos {n : ℕ} (hl : 1 ≤ Real.log n) : 0 < margin n := by
  unfold margin Slack.gamma
  have : 0 < Real.log n := zero_lt_one.trans_le hl
  positivity

theorem price {n : ℕ} (hn : 0 < n) (hl : 1 ≤ Real.log n) :
    (882*(324*81*accuracy)*((Nat.log 2 n:ℝ)+2))/margin n ≤ tol^2/432 := by
  rw [div_le_iff₀ (margin_pos hl)]
  have hx := binary_bound hn hl
  unfold accuracy margin Slack.gamma tol
  linarith only [hx,hl]

end NTL157.Partner

#print axioms NTL157.Partner.binary_bound
#print axioms NTL157.Partner.margin_pos
#print axioms NTL157.Partner.price
