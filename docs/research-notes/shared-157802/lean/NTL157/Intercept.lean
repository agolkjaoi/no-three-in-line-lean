import Mathlib.Algebra.BigOperators.Group.Finset.Sigma
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Data.Fintype.Prod
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
D1 and D2. Put all the randomness other than the intercept in R.
Translate the intercept as a function of R. Every pivot can use its own
change of variables in an estimate over the same original sample space.
-/
set_option autoImplicit false
noncomputable section

namespace NTL157.Intercept
open Finset
open scoped Classical

variable {U R : Type*} [AddGroup U]

def recenter (off : R → U) : (U × R) ≃ (U × R) where
  toFun o := (o.1 + off o.2, o.2)
  invFun o := (o.1 - off o.2, o.2)
  left_inv := fun _ => Prod.ext (add_sub_cancel_right _ _) rfl
  right_inv := fun _ => Prod.ext (sub_add_cancel _ _) rfl

@[simp] lemma recenter_fst (off : R → U) (o : U × R) :
    (recenter off o).1 = o.1 + off o.2 := rfl

@[simp] lemma recenter_snd (off : R → U) (o : U × R) :
    (recenter off o).2 = o.2 := rfl

def raw (A : Finset U) (off : R → U) (b gain : ℝ) (o : U × R) : ℝ :=
  if (recenter off o).1 ∈ A then b * gain else 0

theorem raw_nonneg {A : Finset U} {off : R → U} {b gain : ℝ}
    (hb : 0 ≤ b) (hg : 0 ≤ gain) (o : U × R) :
    0 ≤ raw A off b gain o := by
  unfold raw
  split
  · exact mul_nonneg hb hg
  · exact le_rfl

variable [Fintype U] [Fintype R]

def uniform (_o : U × R) : ℝ :=
  1 / ((Fintype.card U : ℝ) * Fintype.card R)

omit [AddGroup U] in
theorem uniform_nonneg (o : U × R) : 0 ≤ uniform o :=
  div_nonneg zero_le_one (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))

omit [AddGroup U] in
theorem uniform_total [Nonempty U] [Nonempty R] :
    ∑ o : U × R, uniform o = 1 := by
  have hu : 0 < (Fintype.card U : ℝ) := by exact_mod_cast Fintype.card_pos
  have hr : 0 < (Fintype.card R : ℝ) := by exact_mod_cast Fintype.card_pos
  simp only [uniform, sum_const, card_univ, Fintype.card_prod, nsmul_eq_mul, Nat.cast_mul]
  field_simp

/-- The expectation identity for arbitrary observables in the new coordinates. -/
theorem reweight (A : Finset U) (off : R → U) (b gain : ℝ) (f : U × R → ℝ) :
    ∑ o : U × R, uniform o * raw A off b gain o * f (recenter off o) =
      (1 / ((Fintype.card U : ℝ) * Fintype.card R) * (b * gain)) *
      ∑ u ∈ A, ∑ r : R, f (u, r) := by
  let c : ℝ := 1 / ((Fintype.card U : ℝ) * Fintype.card R) * (b * gain)
  let g (x : U × R) := if x.1 ∈ A then c * f x else 0
  calc
    _ = ∑ o : U × R, g (recenter off o) := by
      refine sum_congr rfl fun o _ => ?_
      unfold g c raw uniform
      split <;> simp
    _ = ∑ x : U × R, g x := Equiv.sum_comp (recenter off) g
    _ = _ := by
      rw [Fintype.sum_prod_type]
      calc
        _ = ∑ u : U, if u ∈ A then c * ∑ r : R, f (u,r) else 0 := by
          refine sum_congr rfl fun u _ => ?_
          by_cases h : u ∈ A <;> simp [g, h, mul_sum]
        _ = _ := by rw [← sum_filter, filter_mem_eq_inter, univ_inter, ← mul_sum]

variable [Nonempty R]

theorem unbiased (A : Finset U) (off : R → U) (b gain : ℝ)
    (hgain : (A.card : ℝ) * gain = Fintype.card U) :
    ∑ o : U × R, uniform o * raw A off b gain o = b := by
  have hu : 0 < (Fintype.card U : ℝ) := by exact_mod_cast Fintype.card_pos
  have hr : 0 < (Fintype.card R : ℝ) := by exact_mod_cast Fintype.card_pos
  have h := reweight A off b gain (fun _ => 1)
  simp only [mul_one, sum_const, nsmul_eq_mul, card_univ] at h
  rw [h]
  field_simp
  linarith only [congrArg (fun x : ℝ => b * x) hgain]

/-- Bound an alarm by counting only in the passing coordinates. -/
theorem charge (A : Finset U) (off : R → U) {b gain τ : ℝ}
    (hb : 0 ≤ b) (hg : 0 ≤ gain)
    (hgain : (A.card : ℝ) * gain = Fintype.card U)
    (bad : U × R → Prop)
    (hc : (∑ u ∈ A, ∑ r : R, if bad (u,r) then (1:ℝ) else 0) ≤
      (A.card : ℝ) * Fintype.card R * τ) :
    (∑ o : U × R, uniform o *
      (if bad (recenter off o) then raw A off b gain o else 0)) ≤ τ * b := by
  let c := 1 / ((Fintype.card U : ℝ) * Fintype.card R) * (b * gain)
  have hn : 0 ≤ c := mul_nonneg
    (div_nonneg zero_le_one (mul_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _))) (mul_nonneg hb hg)
  have eq : c * ((A.card : ℝ) * Fintype.card R) = b := by
    have h := reweight A off b gain (fun _ => 1)
    simp only [mul_one, sum_const, nsmul_eq_mul, card_univ, unbiased A off b gain hgain] at h
    exact h.symm
  calc
    _ = ∑ o : U × R, uniform o * raw A off b gain o *
        (if bad (recenter off o) then (1:ℝ) else 0) := by
        refine sum_congr rfl fun o _ => ?_
        split <;> simp
    _ = _ := reweight A off b gain (fun x => if bad x then 1 else 0)
    _ ≤ _ := by
      apply (mul_le_mul_of_nonneg_left hc hn).trans
      rw [← mul_assoc, eq, mul_comm]

end NTL157.Intercept

#print axioms NTL157.Intercept.reweight
#print axioms NTL157.Intercept.unbiased
#print axioms NTL157.Intercept.charge
