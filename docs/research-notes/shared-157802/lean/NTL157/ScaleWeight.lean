import NTL157.Handoff

/-! The total weighted error controls the mass discarded by imposing a
pointwise threshold. No bound on the number of discarded sites is needed. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale
open Finset
open scoped Classical

theorem retain {J : Type} (s : Finset J) (b q : J → ℝ) (n : ℕ)
    (hb : ∀ x ∈ s, 0 ≤ b x) (hq : ∀ x ∈ s, 0 ≤ q x)
    (mass : (tableMass - tol/2)*n ≤ ∑ x ∈ s, b x)
    (budget : (∑ x ∈ s, b x * q x) ≤ tol^2/12*n) :
    (tableMass - tol)*n ≤ ∑ x ∈ s.filter (fun x => q x ≤ tol/6), b x := by
  have loss : ((∑ x ∈ s, b x) - ∑ x ∈ s.filter (fun x => q x ≤ tol/6), b x) * (tol/6) ≤
      ∑ x ∈ s, b x * q x := by
    rw [sum_filter, ← sum_sub_distrib, sum_mul]
    refine sum_le_sum fun x hx => ?_
    split_ifs with h
    · rw [sub_self, zero_mul]
      exact mul_nonneg (hb x hx) (hq x hx)
    · rw [sub_zero]
      exact mul_le_mul_of_nonneg_left (le_of_not_ge h) (hb x hx)
  have ht : 0 < tol/6 := by norm_num [tol]
  apply (mul_le_mul_iff_left₀ ht).mp
  linarith only [mul_le_mul_of_nonneg_right mass ht.le, loss, budget]

end NTL157.Scale

#print axioms NTL157.Scale.retain
