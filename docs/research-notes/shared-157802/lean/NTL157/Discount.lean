import NTL157.Score
import Mathlib.Data.Finset.Prod
import Mathlib.Analysis.Complex.Exponential

/-!
# Part E. The cumulative discount on a single list

On each trial an ordered pair is charged only if both factors receive
an update. The active sets may depend on the entire history. Omissions
are already reflected in these sets. No stochastic law is required.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset
open scoped Classical

variable {α ι : Type*} {T : Finset ι} {F : Finset α}
    {A : ι → Finset α} {p : ι → ℝ} {B : α → α → ℝ} {J : ℝ}

/-- An elementary exponential bound avoids logarithms of discount products. -/
theorem exp_lower {u : ℝ} (h0 : 0 ≤ u) (h1 : u ≤ 1/2) :
    Real.exp (-(2*u)) ≤ 1-u := by
  rw [Real.exp_neg, inv_le_iff_one_le_mul₀ (Real.exp_pos _)]
  have h := mul_le_mul_of_nonneg_right (Real.add_one_le_exp (2*u))
    (show 0 ≤ 1-u by linarith)
  nlinarith [mul_nonneg h0 (show 0 ≤ 1-2*u by linarith)]

/-- The number of ordered distinct pairs is at least the number of
updates as soon as two or more factors receive an update. -/
theorem discount_step (S : Finset α) {u : ℝ} (h0 : 0 ≤ u) (h1 : u ≤ 1/2) :
    Real.exp (-(S.offDiag.card * (2*u))) ≤ Score.discount u S.card := by
  unfold Score.discount
  split
  · exact Real.exp_le_one_iff.mpr (neg_nonpos.mpr (by positivity))
  · rename_i hs
    have hc : S.card ≤ S.offDiag.card := by
      rw [offDiag_card]
      have := Nat.mul_le_mul_left S.card (le_of_not_gt hs)
      omega
    calc
      _ ≤ Real.exp (S.card * -(2*u)) := by
        rw [mul_neg]
        exact Real.exp_le_exp_of_le (neg_le_neg
          (mul_le_mul_of_nonneg_right (by exact_mod_cast hc) (by positivity)))
      _ = Real.exp (-(2*u)) ^ S.card := Real.exp_nat_mul _ _
      _ ≤ _ := pow_le_pow_left₀ (Real.exp_pos _).le (exp_lower h0 h1) _

/-- Exchange the order of the finite sums, retaining only common updates. -/
theorem pair_charge (sub : ∀ i ∈ T, A i ⊆ F)
    (pairs : ∀ x ∈ F, ∀ y ∈ F, x ≠ y →
      (∑ i ∈ T, if x ∈ A i ∧ y ∈ A i then p i else 0) ≤ B x y) :
    (∑ i ∈ T, (A i).offDiag.card * (2*p i)) ≤ ∑ z ∈ F.offDiag, 2 * B z.1 z.2 := by
  calc
    _ = ∑ i ∈ T, ∑ z ∈ F.offDiag,
        2 * (if z.1 ∈ A i ∧ z.2 ∈ A i then p i else 0) := by
      refine sum_congr rfl fun i hi => ?_
      have he : F.offDiag.filter (fun z => z.1 ∈ A i ∧ z.2 ∈ A i) = (A i).offDiag := by
        ext z
        simp only [mem_filter, mem_offDiag]
        exact ⟨fun h => ⟨h.2.1,h.2.2,h.1.2.2⟩,
          fun h => ⟨⟨sub i hi h.1,sub i hi h.2.1,h.2.2⟩,h.1,h.2.1⟩⟩
      simp only [mul_ite, mul_zero, ← sum_filter, he, sum_const, nsmul_eq_mul]
    _ ≤ _ := by
      rw [sum_comm]
      refine sum_le_sum fun z hz => ?_
      obtain ⟨hx,hy,hne⟩ := mem_offDiag.mp hz
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (pairs z.1 hx z.2 hy hne) (by norm_num)

/-- The ordered sum charges twice the trial weight per distinct pair.
This is equivalent to four times the sum over unordered pairs. -/
theorem discount_path (hp : ∀ i ∈ T, 0 ≤ p i ∧ p i ≤ 1/2)
    (sub : ∀ i ∈ T, A i ⊆ F)
    (pairs : ∀ x ∈ F, ∀ y ∈ F, x ≠ y →
      (∑ i ∈ T, if x ∈ A i ∧ y ∈ A i then p i else 0) ≤ B x y)
    (cost : (∑ z ∈ F.offDiag, 2 * B z.1 z.2) ≤ J) :
    Real.exp (-J) ≤ ∏ i ∈ T, Score.discount (p i) (A i).card := by
  have sum := (pair_charge sub pairs).trans cost
  apply (Real.exp_le_exp_of_le (neg_le_neg sum)).trans
  rw [← sum_neg_distrib, Real.exp_sum]
  exact prod_le_prod (fun _ _ => (Real.exp_pos _).le)
    (fun i hi => discount_step (A i) (hp i hi).1 (hp i hi).2)

end NTL157.Sweep

#print axioms NTL157.Sweep.exp_lower
#print axioms NTL157.Sweep.discount_step
#print axioms NTL157.Sweep.pair_charge
#print axioms NTL157.Sweep.discount_path
