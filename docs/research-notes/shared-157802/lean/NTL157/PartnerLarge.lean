import NTL157.PartnerCount
import Mathlib.Algebra.Ring.Commute

/-!
# Parallel residues of a quadratic form in D4

Along a line through the origin a homogeneous quadratic form is a
constant times a square. Resetting the weight at zero makes the estimate
valid even for a form which vanishes on the entire line.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess
open scoped Classical

variable {ι K : Type*} [Field K]

private def coefficient (v w : K × K) : K :=
  if v.1 = 0 then w.2 / v.2 else w.1 / v.1

private theorem along {v w : K × K} (hv : v ≠ 0) (h : det w v = 0) :
    w = (coefficient v w * v.1, coefficient v w * v.2) := by
  have he := sub_eq_zero.mp h
  unfold coefficient
  by_cases hx : v.1 = 0
  · have hy : v.2 ≠ 0 := fun hy => hv (Prod.ext hx hy)
    rw [if_pos hx]
    refine Prod.ext ?_ (div_mul_cancel₀ w.2 hy).symm
    change w.1 = w.2 / v.2 * v.1
    rw [hx, mul_zero]
    rw [hx, mul_zero] at he
    exact (mul_eq_zero.mp he).resolve_right hy
  · rw [if_neg hx]
    refine Prod.ext (div_mul_cancel₀ w.1 hx).symm ?_
    change w.2 = w.1 / v.1 * v.2
    rw [div_mul_eq_mul_div, he, mul_div_cancel_right₀ _ hx]

private theorem scalar_eval (v : K × K) (a : K) (q : Form K) :
    eval q (a * v.1, a * v.2) = a^2 * eval q v := by
  simp only [eval]
  ring

variable [Fintype K]

omit [Field K] in
private theorem by_fibre [DecidableEq K] (I : Finset ι) (g : ι → K) (f : K → ℝ) {D : ℝ}
    (hf : ∀ t, 0 ≤ f t)
    (hd : ∀ t, ((I.filter fun j => g j = t).card : ℝ) ≤ D) :
    ∑ j ∈ I, f (g j) ≤ D * ∑ t, f t := by
  rw [← sum_fiberwise_of_maps_to (t := univ) (g := g) (fun _ _ => mem_univ _), mul_sum]
  refine sum_le_sum fun t _ => ?_
  calc
    _ = ∑ _ ∈ I.filter (fun j => g j = t), f t := by
      exact sum_congr rfl fun j hj => congrArg f (mem_filter.mp hj).2
    _ ≤ D * f t := by
      rw [sum_const, nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (hd t) (hf t)

/-- The factor two counts the possible signs of a square root.
The case of an identically zero restriction uses only the reset condition. -/
theorem square_sum (c : K) (f : K → ℝ) (hf : ∀ t, 0 ≤ f t) (h0 : f 0 = 0) :
    ∑ a : K, f (a^2 * c) ≤ 2 * ∑ t, f t := by
  by_cases hc : c = 0
  · simp only [hc, mul_zero, h0, sum_const_zero]
    exact mul_nonneg (by norm_num) (sum_nonneg fun t _ => hf t)
  refine by_fibre univ (fun a : K => a^2 * c) f hf ?_
  intro t
  let S := univ.filter (fun a : K => a^2 * c = t)
  have hs : S.card ≤ 2 := by
    rcases S.eq_empty_or_nonempty with he | ⟨b,hb⟩
    · simp [he]
    have sub : S ⊆ ({b,-b} : Finset K) := by
      intro a ha
      have he : a^2 * c = b^2 * c := (mem_filter.mp ha).2.trans (mem_filter.mp hb).2.symm
      rw [mem_insert, mem_singleton]
      exact eq_or_eq_neg_of_sq_eq_sq _ _ (mul_right_cancel₀ hc he)
    exact (card_le_card sub).trans ((card_insert_le _ _).trans (by simp))
  exact_mod_cast hs

/-- A multiplicity bound on all two-coordinate fibres controls the sum
over the entire parallel class, uniformly in the chosen quadratic form. -/
theorem field_bound [DecidableEq K] (I : Finset ι) (w : ι → K × K) (v : K × K) (hv : v ≠ 0)
    (q : Form K) (f : K → ℝ) (hf : ∀ t, 0 ≤ f t) (h0 : f 0 = 0) {D : ℝ}
    (hD : 0 ≤ D) (hd : ∀ z, ((I.filter fun j => w j = z).card : ℝ) ≤ D) :
    (∑ j ∈ I with det (w j) v = 0, f (eval q (w j))) ≤
      D * (2 * ∑ t, f t) := by
  let S := I.filter (fun j => det (w j) v = 0)
  let g := fun j => coefficient v (w j)
  have he (j) (hj : j ∈ S) : w j = (g j * v.1, g j * v.2) :=
    along hv (mem_filter.mp hj).2
  have hm (t : K) : ((S.filter fun j => g j = t).card : ℝ) ≤ D := by
    apply le_trans _ (hd (t*v.1,t*v.2))
    apply Nat.cast_le.mpr
    apply card_le_card
    intro j hj
    obtain ⟨hs,ht⟩ := mem_filter.mp hj
    exact mem_filter.mpr ⟨(mem_filter.mp hs).1, by rw [he j hs, ht]⟩
  calc
    _ = ∑ j ∈ S, f ((g j)^2 * eval q v) := by
      refine sum_congr rfl fun j hj => ?_
      rw [he j hj, scalar_eval]
    _ ≤ D * ∑ a : K, f (a^2 * eval q v) :=
      by_fibre S g (fun a => f (a^2 * eval q v)) (fun _ => hf _) hm
    _ ≤ _ := mul_le_mul_of_nonneg_left (square_sum (eval q v) f hf h0) hD

/-- In a box with H at least p, the factor 18 is twice the uniform bound
on the number of representatives of any vector residue in units of (H/p)². -/
theorem large {p H : ℕ} [Fact p.Prime] (hp : p ≤ H) (I : Finset (ℤ × ℤ))
    (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H) (v : ZMod p × ZMod p) (hv : v ≠ 0)
    (q : Form (ZMod p)) (f : ZMod p → ℝ) (hf : ∀ t, 0 ≤ f t) (h0 : f 0 = 0) :
    (∑ j ∈ I with det ((j.1 : ZMod p),(j.2 : ZMod p)) v = 0,
      f (eval q ((j.1 : ZMod p),(j.2 : ZMod p)))) ≤
      18 * ((H : ℝ)/p)^2 * ∑ t, f t := by
  refine (field_bound I (fun j => ((j.1 : ZMod p),(j.2 : ZMod p))) v hv q f hf h0
    (D := 9*((H : ℝ)/p)^2) (by positivity) (fibre hp I hI)).trans_eq ?_
  ring

end NTL157.Partner

#print axioms NTL157.Partner.square_sum
#print axioms NTL157.Partner.field_bound
#print axioms NTL157.Partner.large
