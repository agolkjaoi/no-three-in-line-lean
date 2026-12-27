import NTL157.Stride

/-! # Summing D4 costs by the farther coefficient -/

set_option autoImplicit false
namespace NTL157.Partner
open Finset

/-- There are at most A t indices with denominator t, each costing at
most C/t². The sum uses only these bounds and also covers an empty list. -/
theorem sum_bound {ι : Type} (S : Finset ι) (b : ι → ℕ) (c : ι → ℝ)
    {N A : ℕ} {C : ℝ} (hn : 0 ≤ C)
    (hb : ∀ i ∈ S, 1 ≤ b i ∧ b i ≤ N)
    (hc : ∀ i ∈ S, c i * (b i : ℝ)^2 ≤ C)
    (hf : ∀ t ∈ Icc 1 N, (S.filter fun i => b i = t).card ≤ A*t) :
    (∑ i ∈ S, c i) ≤ (A:ℝ)*C*((Nat.log 2 N:ℝ)+2) := by
  apply le_trans _ (mul_le_mul_of_nonneg_left (Stride.harm_log N)
    (show 0 ≤ (A:ℝ)*C by positivity))
  rw [← sum_fiberwise_of_maps_to (t := Icc 1 N) (g := b)
    (fun i hi => mem_Icc.mpr (hb i hi)), Stride.harm, mul_sum]
  refine sum_le_sum fun t ht => ?_
  have ht' : (0:ℝ) < t := by
    exact_mod_cast (show 0 < t from (mem_Icc.mp ht).1)
  calc
    _ ≤ ∑ _ ∈ S.filter (fun i => b i = t), C / (t:ℝ)^2 := by
      refine sum_le_sum fun i hi => ?_
      obtain ⟨hi',he⟩ := mem_filter.mp hi
      apply (le_div_iff₀ (pow_pos ht' 2)).mpr
      rw [← he]
      exact hc i hi'
    _ ≤ ((A:ℝ)*t) * (C / (t:ℝ)^2) := by
      rw [sum_const, nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (by exact_mod_cast hf t ht) (by positivity)
    _ = _ := by field_simp

/-- A bound on the weight times the squared rescaled box size suffices
to sum the D4 error over all coefficient pairs and role choices. -/
theorem sum_boxes {ι : Type} (S : Finset ι) (b : ι → ℕ) (U : ι → ℝ) (H : ι → ℕ)
    {N A : ℕ} {C ε : ℝ} (hn : 0 ≤ C) (hε : 0 ≤ ε)
    (hb : ∀ i ∈ S, 1 ≤ b i ∧ b i ≤ N)
    (hU : ∀ i ∈ S, U i * ((H i:ℝ) * b i)^2 ≤ C)
    (hf : ∀ t ∈ Icc 1 N, (S.filter fun i => b i = t).card ≤ A*t) :
    (∑ i ∈ S, 324 * U i * (H i:ℝ)^2 * ε) ≤
      (A:ℝ)*(324*C*ε)*((Nat.log 2 N:ℝ)+2) := by
  refine sum_bound S b _ (by positivity) hb ?_ hf
  intro i hi
  calc
    _ = 324 * (U i * ((H i:ℝ) * b i)^2) * ε := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left
        (hU i hi) (by norm_num)) hε

end NTL157.Partner

#print axioms NTL157.Partner.sum_bound
#print axioms NTL157.Partner.sum_boxes
