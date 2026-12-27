import NTL157.ShiftClip

/-! A direct route from the residual charge on the original positions
to the grid target. This includes the simultaneous-shift argument. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Shift NoThreeLine Finset
open scoped Classical
namespace Design
variable {n L M : ℕ} [NeZero L] [Fact M.Prime] {E F : Type}
    [Fintype E] [Fintype F] [Nonempty E] (a : Design n L M E)
    (r : Fin a.q → Table.Role) (e : E ≃ ZMod M × F)

def remainder (b : Shift.Batch) (δ : ℝ) (x : Grid n) :=
  a.plan.outer x (fun u t => clipped δ
    (b.difference ((a.site x).signed u) (e t).1 (a.plan.originalMean x u t) (a.room r x))) /
      a.plan.size x

theorem subtract_batch (b : Shift.Batch) {δ : ℝ} (hd : 0 < δ) (x : Grid n)
    (h : b.Checks M (a.site x).radius) :
    a.failure r x ≤ a.remainder r e b δ x + b.allowance := by
  have hs : 0 ≤ a.plan.size x := by unfold Plane.Plan.size; positivity
  apply le_trans _ (add_le_add le_rfl (b.cost_on_site (a.site x) e h))
  unfold failure Plane.Plan.freq remainder
  change _ ≤ _ / a.plan.size x + _ / a.plan.size x
  rw [← add_div]
  apply div_le_div_of_nonneg_right _ hs
  unfold Plane.Plan.outer
  rw [show a.plan.site x = a.site x from rfl]
  simp only [← sum_add_distrib]
  exact sum_le_sum fun u _ => sum_le_sum fun t _ =>
    b.pointwise h hd ((a.site x).signed u) (e t).1 (a.plan.originalMean x u t) (a.room r x)

structure Shifted (b : Grid n → Shift.Batch) (δ : ℝ) : Prop extends a.Parameters r where
  width : 0 < δ
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  checks : ∀ x ∈ a.sites, (b x).Checks M (a.site x).radius
  cost : (∑ x ∈ a.sites, (a.site x).b *
    (a.remainder r e (b x) δ x + (b x).allowance)) ≤ tol^2/12*n

theorem aggregate_of_shifted {b : Grid n → Shift.Batch} {δ : ℝ} (h : a.Shifted r e b δ) :
    a.Aggregate r := by
  refine ⟨h.toParameters,h.baseline,le_trans ?_ h.cost⟩
  exact sum_le_sum fun x hx => mul_le_mul_of_nonneg_left
    (a.subtract_batch r e (b x) h.width x (h.checks x hx)) (a.site x).nonneg

end Design

def ShiftInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (r : Fin a.q → Table.Role) (F : Type) (_ : Fintype F) (e : E ≃ ZMod M × F)
    (b : Grid n → Shift.Batch) (δ : ℝ), a.Shifted r e b δ

theorem target_of_shifts (h : ShiftInputs) : Target157802 := by
  apply target_of_aggregate
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨L,M,nz,hp,E,fe,ne,a,r,F,ff,e,b,δ,p⟩ := g n hn
  exact ⟨L,M,nz,hp,E,fe,ne,a,r,a.aggregate_of_shifted r e p⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.subtract_batch
#print axioms NTL157.GridLine.Design.aggregate_of_shifted
#print axioms NTL157.GridLine.target_of_shifts
