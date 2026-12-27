import NTL157.PartnerPrice

/-! Fixed-loss test on the original grid. Only the residual errors
are charged by a mass-weighted first moment. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [NeZero L] [Fact M.Prime] {E : Type}
    [Fintype E] (a : Design n L M E) {r : Fin a.q → Table.Role}

omit [NeZero L] [Fintype E] in
theorem mass_cap (h : a.Parameters r) (hn : 0 < n) :
    (∑ x ∈ a.sites, (a.site x).b) ≤ 9*n := by
  have hp : (0:ℝ) < n := by positivity
  have hc : a.sites.card ≤ n^2 := by
    apply (card_le_univ a.sites).trans_eq
    simp [Grid,sq]
  refine (sum_le_sum fun x _ => a.layout.weight x).trans ?_
  rw [h.density,sum_const,nsmul_eq_mul]
  refine (mul_le_mul_of_nonneg_right (Nat.cast_le.mpr hc)
    (show (0:ℝ) ≤ 9/n by positivity)).trans_eq ?_
  rw [Nat.cast_pow]
  field_simp

theorem fixed_cost (h : a.Parameters r) (hn : 0 < n) (hl : 1 ≤ Real.log n)
    (b : Grid n → Shift.Batch) (d : Grid n → Short.Batch)
    (g : Grid n → Partner.Bundle L E)
    (hs : ∀ x ∈ a.sites, (d x).allowance M (a.site x).radius ≤ tol^2/432)
    (hb : ∀ x ∈ a.sites, (b x).allowance ≤ tol^2/432)
    (hg : ∀ x ∈ a.sites, (g x).N = n ∧ (g x).A = 882 ∧
      (g x).C = 81 ∧ (g x).ε = Partner.accuracy)
    (hr : (∑ x ∈ a.sites, (a.site x).b *
      (Partner.avg (a.site x) (g x).rest / Partner.margin n)) ≤ tol^2/48*n) :
    (∑ x ∈ a.sites, (a.site x).b *
      ((g x).budget (a.site x) / Partner.margin n +
        (d x).allowance M (a.site x).radius + (b x).allowance)) ≤ tol^2/12*n := by
  let q (x : Grid n) := Partner.avg (a.site x) (g x).rest / Partner.margin n
  have he (x) (hx : x ∈ a.sites) :
      (a.site x).b * ((g x).budget (a.site x) / Partner.margin n +
        (d x).allowance M (a.site x).radius + (b x).allowance) ≤
      (a.site x).b * q x + (a.site x).b * (tol^2/144) := by
    rw [← mul_add]
    apply mul_le_mul_of_nonneg_left _ (a.site x).nonneg
    obtain ⟨hN,hA,hC,hε⟩ := hg x hx
    rw [Partner.Bundle.budget,hN,hA,hC,hε,add_div]
    push_cast
    unfold q
    linarith only [Partner.price hn hl,hs x hx,hb x hx]
  apply (sum_le_sum he).trans
  rw [sum_add_distrib,← sum_mul]
  exact (add_le_add hr (mul_le_mul_of_nonneg_right (a.mass_cap h hn)
    (show (0:ℝ) ≤ tol^2/144 by positivity))).trans_eq (by ring)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.mass_cap
#print axioms NTL157.GridLine.Design.fixed_cost
