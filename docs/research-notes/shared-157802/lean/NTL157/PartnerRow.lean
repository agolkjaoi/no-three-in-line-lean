import NTL157.PartnerSmall
import NTL157.PartnerLarge
import NTL157.ShortSupport

/-! Both parallel-row estimates imply the same dimensionless bound. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess Anisotropic
open scoped Classical

abbrev Point := ℤ × ℤ

def residue (p : ℕ) (j : Point) : ZMod p × ZMod p := (j.1,j.2)

variable {p H : ℕ} [Fact p.Prime] {ε K : ℝ}
    (I : Finset Point) (f : ZMod p → ℝ)

theorem total_box (hH : 0 < H) (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H) :
    (I.card:ℝ) ≤ 9*(H:ℝ)^2 := by
  let S := Icc (-(H:ℤ)) H
  have hs : S.card = 2*H+1 := by unfold S; rw [Int.card_Icc]; omega
  have hi : I ⊆ S ×ˢ S := by
    intro j hj
    exact mem_product.mpr ⟨mem_Icc.mpr (abs_le.mp (hI j hj).1),
      mem_Icc.mpr (abs_le.mp (hI j hj).2)⟩
  have hc := card_le_card hi
  rw [card_product,hs] at hc
  have hu : 2*H+1 ≤ 3*H := by omega
  have h := hc.trans (Nat.mul_le_mul hu hu)
  apply (Nat.cast_le.mpr h : (I.card:ℝ) ≤ _).trans_eq
  push_cast
  ring

theorem mean_pos (hf : ∀ t, 0 ≤ f t) : 0 ≤ mean f :=
  div_nonneg (sum_nonneg fun _ _ => hf _) (by positivity)

theorem row (hH : 0 < H) (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H)
    (hf : ∀ t, 0 ≤ f t) (h0 : f 0 = 0) (hk : ∀ t, f t ≤ K)
    (he : 1 ≤ p*ε^2) (hK : K ≤ H*ε^2)
    (v : ZMod p × ZMod p) (hv : v ≠ 0) (q : Form (ZMod p)) :
    (∑ j ∈ I with det (residue p j) v = 0, f (eval q (residue p j))) ≤
      18*(H:ℝ)^2*ε^2*(1 + mean f) := by
  have hn := mean_pos f hf
  rcases lt_or_ge H p with h|h
  · apply le_trans (sum_le_sum (fun j _ => (hk (eval q (residue p j))).trans hK))
    rw [sum_const,nsmul_eq_mul]
    have hc : ((I.filter fun j => det (residue p j) v = 0).card:ℝ) ≤ 18*H := by
      exact_mod_cast (small h I hI v hv).trans (by omega : 3*(2*H+1) ≤ 18*H)
    refine (mul_le_mul_of_nonneg_right hc (by positivity : 0 ≤ H*ε^2)).trans ?_
    rw [show 18*H*((H:ℝ)*ε^2) = 18*(H:ℝ)^2*ε^2 by ring]
    exact le_mul_of_one_le_right (by positivity) (le_add_of_nonneg_right hn)
  · have hp : 0 < (p:ℝ) := by exact_mod_cast NeZero.pos p
    have hi : 1/(p:ℝ) ≤ ε^2 := (div_le_iff₀ hp).mpr (by rw [mul_comm]; exact he)
    refine (large h I hI v hv q f hf h0).trans ?_
    calc
      _ = 18*(H:ℝ)^2 * (1/(p:ℝ)) * mean f := by
        rw [mean,ZMod.card]
        field_simp
      _ ≤ _ := mul_le_mul (mul_le_mul_of_nonneg_left hi (by positivity))
        (le_add_of_nonneg_left zero_le_one) hn (by positivity)

end NTL157.Partner

#print axioms NTL157.Partner.total_box
#print axioms NTL157.Partner.mean_pos
#print axioms NTL157.Partner.row
