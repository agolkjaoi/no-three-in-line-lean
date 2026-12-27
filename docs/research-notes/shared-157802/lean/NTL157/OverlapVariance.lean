import NTL157.Frequency

/-!
# Part D5. Averaged variance from actual window intersections

For each pivot residual, unequal frequencies contribute the independent
product exactly. Partners at the same frequency contribute the size of
their intersection times the number of phase values. The diagonal and
the other partners are charged separately before summing over residuals.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Frequency
open Finset
open scoped Classical
variable {M : ℕ} [Fact M.Prime] {I : Type*} [Fintype I]

private def ind (W : Finset (ZMod M)) (j : ZMod M) : ℝ :=
  if j ∈ W then 1 else 0

private theorem ind_sum (W : Finset (ZMod M)) :
    ∑ j, ind W j = (W.card : ℝ) := by simp [ind]

private theorem ind_shift (W : Finset (ZMod M)) (d : ZMod M) :
    ∑ j, ind W (j+d) = (W.card : ℝ) := by
  rw [← ind_sum]
  exact Fintype.sum_equiv (Equiv.addRight d) _ _ fun _ => rfl

private theorem same (W V : Finset (ZMod M)) (f : ZMod M) :
    (∑ θ, ∑ j, ind W (j+f*θ) * ind V (j+f*θ)) =
      (M : ℝ) * (W ∩ V).card := by
  have he (j : ZMod M) : ind W j * ind V j = ind (W ∩ V) j := by
    simp only [ind, mem_inter]
    split_ifs <;> simp_all
  simp_rw [he, ind_shift]
  simp [ZMod.card]

private theorem total_first (W : I → Finset (ZMod M)) (f : I → ZMod M)
    {H : ℕ} (hw : ∀ i, (W i).card = H) :
    (∑ θ, ∑ j, total W f θ j) = (M : ℝ) * (Fintype.card I * (H : ℝ)) := by
  have h (θ : ZMod M) : (∑ j, total W f θ j) = (Fintype.card I : ℝ) * H := by
    change (∑ j, ∑ i, ind (W i) (j+f i*θ)) = _
    rw [sum_comm]
    simp_rw [ind_shift, hw]
    simp
  simp_rw [h]
  simp [ZMod.card]

private theorem total_second (W : I → Finset (ZMod M)) (f : I → ZMod M) :
    (∑ θ, ∑ j, (total W f θ j)^2) =
      ∑ i, ∑ k, ∑ θ, ∑ j, ind (W i) (j+f i*θ) * ind (W k) (j+f k*θ) := by
  let F (p : ZMod M × ZMod M) (x : I × I) :=
    ind (W x.1) (p.2 + f x.1 * p.1) * ind (W x.2) (p.2 + f x.2 * p.1)
  have he : (∑ p, ∑ x, F p x) = ∑ x, ∑ p, F p x := sum_comm
  simp_rw [← univ_product_univ, sum_product] at he
  change (∑ θ, ∑ j, (∑ i, ind (W i) (j+f i*θ))^2) = _
  simp_rw [pow_two, sum_mul, mul_sum]
  exact he

variable [DecidableEq I]

private theorem row_bound (W : I → Finset (ZMod M)) (f : I → ZMod M)
    {H : ℕ} (hw : ∀ i, (W i).card = H) (i : I) :
    (∑ k, ∑ θ, ∑ j, ind (W i) (j+f i*θ) * ind (W k) (j+f k*θ)) ≤
      (Fintype.card I : ℝ) * H^2 + M * ((H : ℝ) +
        ∑ k ∈ univ.filter (fun k => f i = f k ∧ i ≠ k), ((W i ∩ W k).card:ℝ)) := by
  calc
    _ ≤ ∑ k, ((H : ℝ)^2 + M * ((if i = k then (H : ℝ) else 0) +
        if f i = f k ∧ i ≠ k then ((W i ∩ W k).card:ℝ) else 0)) := by
      refine sum_le_sum fun k _ => ?_
      by_cases h : i = k
      · subst k
        simp [same, hw]
      rw [if_neg h, zero_add]
      by_cases he : f i = f k
      · rw [if_pos ⟨he,h⟩, he, same]
        exact le_add_of_nonneg_left (sq_nonneg _)
      · rw [if_neg (fun a => he a.1), mul_zero, add_zero,
          independent (isUnit_iff_ne_zero.mpr (sub_ne_zero.mpr (Ne.symm he))),
          ind_sum, ind_sum, hw, hw, pow_two]
    _ = _ := by
      rw [sum_add_distrib, sum_const, card_univ, nsmul_eq_mul, ← mul_sum,
        sum_add_distrib, sum_filter]
      simp

private theorem fixed_variance (W : I → Finset (ZMod M)) (f : I → ZMod M)
    {H : ℕ} (hw : ∀ i, (W i).card = H) :
    let μ := (Fintype.card I : ℝ) * H / M
    (∑ θ, ∑ j, (total W f θ j - μ)^2) ≤
      ∑ i, (M : ℝ) * ((H : ℝ) +
        ∑ k ∈ univ.filter (fun k => f i = f k ∧ i ≠ k), ((W i ∩ W k).card:ℝ)) := by
  intro μ
  have hs := sum_le_sum (s := univ) (fun i _ => row_bound W f hw i)
  rw [← total_second, sum_add_distrib, sum_const, nsmul_eq_mul, card_univ, ← mul_sum] at hs
  have hc : (M : ℝ) * μ = (Fintype.card I : ℝ) * H :=
    mul_div_cancel₀ _ (by exact_mod_cast NeZero.ne M)
  have hx : (M : ℝ) * (M * μ^2) = (Fintype.card I : ℝ)^2 * H^2 := by
    rw [← mul_assoc, ← pow_two, ← mul_pow, hc, mul_pow]
  have hy : (M : ℝ) * (Fintype.card I * (H : ℝ)) * μ =
      (Fintype.card I : ℝ)^2 * H^2 := by
    rw [mul_comm (M : ℝ), mul_assoc, hc, ← pow_two, mul_pow]
  simp_rw [sub_sq, sum_add_distrib, sum_sub_distrib, ← sum_mul, ← mul_sum, sum_const,
    nsmul_eq_mul, card_univ, ZMod.card]
  rw [total_first W f hw]
  linarith

/-- The overlap sum excludes the diagonal and is already summed over
all residuals for each first index. No independence across residuals
or among equal-frequency candidates is required. -/
theorem overlap_variance (S : Finset ℤ) (W : ℤ → I → Finset (ZMod M)) (f : I → ZMod M)
    {H : ℕ} {K : ℝ} (hw : ∀ s ∈ S, ∀ i, (W s i).card = H)
    (hk : ∀ i, (∑ k ∈ univ.filter (fun k => f i = f k ∧ i ≠ k),
       ∑ s ∈ S, ((W s i ∩ W s k).card:ℝ)) ≤ K) :
    let μ := (Fintype.card I : ℝ) * H / M
    (∑ s ∈ S, ∑ θ, ∑ j, (total (W s) f θ j - μ)^2) ≤
      (Fintype.card I:ℝ) * M * (S.card*(H:ℝ) + K) := by
  intro μ
  apply le_trans (sum_le_sum (s := S) (fun s hs => fixed_variance (W s) f (hw s hs)))
  rw [sum_comm]
  calc
    _ ≤ ∑ _i : I, (M:ℝ) * (S.card*(H:ℝ) + K) := by
      refine sum_le_sum fun i _ => ?_
      rw [← mul_sum, sum_add_distrib, sum_const, nsmul_eq_mul, sum_comm]
      exact mul_le_mul_of_nonneg_left (add_le_add le_rfl (hk i)) (Nat.cast_nonneg _)
    _ = _ := by rw [sum_const, card_univ, nsmul_eq_mul, mul_assoc]

end NTL157.Frequency

#print axioms NTL157.Frequency.overlap_variance
