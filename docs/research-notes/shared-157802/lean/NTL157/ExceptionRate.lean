import NTL157.ExceptionWeight
import NTL157.PartnerBudget

/-! D4. A fixed reserve for both kinds of exceptional labels and the
uniform matched-grid error on every pair. The cutoff on log n also
implies the much weaker power bound needed for the mesh term. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Exceptional
open Finset

def meshFee (n : ℕ) : ℝ := 1458 * (4/(n:ℝ)^8) * Stride.harm n

theorem rate {n q : ℕ} (hn : 0 < n) (hl : (10:ℝ)^46 ≤ Real.log n)
    (hq : q = 21) (p : Fin q → ℕ) (hp : ∀ j, (10:ℝ)^46 ≤ p j) :
    ((∑ j, 2 * bill n (p j)) + meshFee n) / Partner.margin n ≤ tol^2/864 := by
  have hl' : 1 ≤ Real.log n := le_trans (by norm_num) hl
  have hm := Partner.margin_pos hl'
  have hh := (Stride.harm_log n).trans (Partner.binary_bound hn hl')
  have hh' : 0 ≤ Stride.harm n := sum_nonneg fun _ _ => by positivity
  have hs : (∑ j, 2 * bill n (p j)) ≤
      21 * (2 * (729*(10*(4*Real.log n / 10^46)+32))) := by
    have hb (j : Fin q) (_ : j ∈ univ) :
        2 * bill n (p j) ≤ 2 * (729*(10*(4*Real.log n / 10^46)+32)) := by
      have he : Stride.harm n / p j ≤ 4*Real.log n / 10^46 :=
        (div_le_div_of_nonneg_left hh' (by norm_num) (hp j)).trans
          (div_le_div_of_nonneg_right hh (by norm_num))
      unfold bill
      linarith only [he]
    apply (sum_le_sum hb).trans_eq
    rw [sum_const,nsmul_eq_mul,card_univ,Fintype.card_fin,hq,Nat.cast_ofNat]
  have hpow : (10:ℝ)^46 ≤ (n:ℝ)^8 := by
    have hn' : 1 ≤ (n:ℝ) := by exact_mod_cast (show 1 ≤ n from hn)
    have h : (10:ℝ)^46 ≤ n := by
      linarith only [hl,Real.log_le_sub_one_of_pos (by positivity : (0:ℝ)<n)]
    exact h.trans (le_self_pow₀ hn' (by decide : 8 ≠ 0))
  have hf : meshFee n ≤ 1458 * (4/10^46) * (4*Real.log n) := by
    apply mul_le_mul _ hh hh' (by norm_num)
    exact mul_le_mul_of_nonneg_left
      (div_le_div_of_nonneg_left (by norm_num) (by norm_num) hpow) (by norm_num)
  rw [div_le_iff₀ hm]
  unfold tol Partner.margin Slack.gamma
  linarith only [hs,hf,hl]

end NTL157.Exceptional

#print axioms NTL157.Exceptional.rate
