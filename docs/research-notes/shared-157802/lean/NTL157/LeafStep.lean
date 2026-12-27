import NTL157.Score
import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Finset.Card

/-!
A complete list has distinct sites. Only one site may be exchanged
for an outcome at this trial. The discount can be any nonnegative
factor whose next value obeys the one-sided comparison.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset Score
open scoped Classical

variable {J : Type} [DecidableEq J] {F A : Finset J} {i : J}
    {c w : J → ℝ} {D p : ℝ} {v : Bool → J → ℝ} {E : Bool → ℝ}

def ratio (p : ℝ) (A : Finset J) (c : J → ℝ) (X : Bool) (x : J) :=
  if x ∈ A then factor p (c x) (if X then 1 else 0) else 1

def weighted (F : Finset J) (D : ℝ) (w : J → ℝ) : ℝ := D * ∏ x ∈ F, w x

omit [DecidableEq J] in
theorem weighted_nn (hd : 0 ≤ D) (hw : ∀ x ∈ F, 0 ≤ w x) :
    0 ≤ weighted F D w := mul_nonneg hd (prod_nonneg hw)

theorem weighted_step (sub : A ⊆ F) (X : Bool)
    (ne : 0 ≤ E X) (hv : ∀ x ∈ F, 0 ≤ v X x)
    (disc : E X ≤ D * discount p A.card)
    (hv' : ∀ x ∈ F, v X x ≤ w x * ratio p A c X x) :
    weighted F (E X) (v X) ≤ weighted F D w * growth p A c (if X then 1 else 0) := by
  have eq : F.filter (fun i => i ∈ A) = A := by
    ext x
    exact mem_filter.trans ⟨And.right,fun h => ⟨sub h,h⟩⟩
  calc
    _ ≤ D * discount p A.card * ∏ x ∈ F, w x * ratio p A c X x :=
      mul_le_mul disc (prod_le_prod hv hv') (prod_nonneg hv) (ne.trans disc)
    _ = _ := by
      rw [prod_mul_distrib]
      unfold ratio weighted growth
      rw [← prod_filter, eq]
      ring

theorem leaf_step (sub : A ⊆ F) (hp : 0 ≤ p) (hp1 : p < 1)
    (hc : ∀ x ∈ A, 0 ≤ c x ∧ c x ≤ 1)
    (hd : 0 ≤ D) (hw : ∀ x ∈ F, 0 ≤ w x)
    (ne : ∀ X, 0 ≤ E X) (hv : ∀ X, ∀ x ∈ F, 0 ≤ v X x)
    (disc : ∀ X, E X ≤ D * discount p A.card)
    (updates : ∀ X, ∀ x ∈ F, v X x ≤ w x * ratio p A c X x) :
    average p (weighted F (E false) (v false)) (weighted F (E true) (v true)) ≤
      weighted F D w :=
  product_step hp hp1 (weighted_nn hd hw) hc false
    (weighted_step sub false (ne _) (hv _) (disc _) (updates _))
    (weighted_step sub true (ne _) (hv _) (disc _) (updates _))

theorem leaf_step_marked (hi : i ∈ F) (sub : A ⊆ F.erase i) (hp : 0 ≤ p) (hp1 : p < 1)
    (hc : ∀ x ∈ A, 0 ≤ c x ∧ c x ≤ 1)
    (hd : 0 ≤ D) (hw : ∀ x ∈ F, 0 ≤ w x)
    (ne : ∀ X, 0 ≤ E X) (hv : ∀ X, ∀ x ∈ F, 0 ≤ v X x)
    (disc : ∀ X, E X ≤ D * discount p A.card)
    (updates : ∀ X, ∀ x ∈ F.erase i, v X x ≤ w x * ratio p A c X x)
    (before : w i = p) (miss : v false i = 0) (hit : v true i ≤ 1) :
    average p (weighted F (E false) (v false)) (weighted F (E true) (v true)) ≤
      weighted F D w := by
  have aux (f : J → ℝ) (a : ℝ) :
      weighted F a f = weighted (F.erase i) a f * f i := by
    rw [weighted,weighted,mul_assoc,prod_erase_mul _ _ hi]
  rw [aux w D,before]
  refine product_step hp hp1 (weighted_nn hd (fun x hx => hw x (mem_of_mem_erase hx))) hc
    true ?_ ?_
  · rw [aux,miss,mul_zero]
    exact le_rfl
  · have h : ∀ x ∈ F.erase i, 0 ≤ v true x := fun x hx => hv true x (mem_of_mem_erase hx)
    rw [aux]
    refine (mul_le_of_le_one_right (weighted_nn (ne true) h) hit).trans ?_
    exact weighted_step sub true (ne _) h (disc _) (updates _)

end NTL157.Sweep

#print axioms NTL157.Sweep.weighted_step
#print axioms NTL157.Sweep.leaf_step
#print axioms NTL157.Sweep.leaf_step_marked
