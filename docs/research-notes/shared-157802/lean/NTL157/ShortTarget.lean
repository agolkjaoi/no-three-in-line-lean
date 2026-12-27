import NTL157.ShortBatch
import NTL157.ShiftTarget

/-! The remaining estimate is now a first moment on nonnegative errors.
For pointwise comparison all short-pair support tests may be taken to fail. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open NoThreeLine Finset
open scoped Classical
namespace Design
variable {n L M : ℕ} [NeZero L] [Fact M.Prime] {E F : Type}
    [Fintype E] [Fintype F] [Nonempty E] (a : Design n L M E)
    (r : Fin a.q → Table.Role) (e : E ≃ ZMod M × F)

def payment (f : ZMod L → E → ℝ) (δ : ℝ) (x : Grid n) :=
  a.plan.outer x f / a.plan.size x / δ

structure LocalBound (x : Grid n) (b : Shift.Batch) (d : Short.Batch)
    (δ : ℝ) (f : ZMod L → E → ℝ) : Prop where
  tests : d.Checks M (a.site x).radius
  fits : b.budget + δ ≤ a.room r x
  nonneg : ∀ u ∈ (a.site x).window, ∀ t, 0 ≤ f u t
  compare : ∀ u ∈ (a.site x).window, ∀ t, d.Clear ((a.site x).signed u) (e t).1 →
    a.plan.originalMean x u t ≤ b.cost ((a.site x).signed u) (e t).1 + f u t

theorem remainder_bound {x : Grid n} {b : Shift.Batch} {d : Short.Batch}
    {δ : ℝ} {f : ZMod L → E → ℝ} (hd : 0 < δ) (h : a.LocalBound r e x b d δ f) :
    a.remainder r e b δ x ≤ a.payment f δ x + d.allowance M (a.site x).radius := by
  have hs : 0 ≤ a.plan.size x := by unfold Plane.Plan.size; positivity
  apply le_trans _ (add_le_add le_rfl (d.cost_on_site (a.site x) e h.tests))
  unfold remainder payment
  rw [div_right_comm]
  change _ ≤ _ / a.plan.size x + _ / a.plan.size x
  rw [← add_div]
  apply div_le_div_of_nonneg_right _ hs
  unfold Plane.Plan.outer
  rw [show a.plan.site x = a.site x from rfl]
  rw [div_eq_mul_inv, sum_mul]
  simp_rw [sum_mul,← div_eq_mul_inv]
  simp only [← sum_add_distrib]
  refine sum_le_sum fun u hu => sum_le_sum fun t _ => d.charge h.tests
    ((a.site x).signed_spec hu).1 (e t).1 hd (h.nonneg u hu t) ?_
  intro hc
  unfold Shift.Batch.difference
  linarith only [h.fits,h.compare u hu t hc]

structure Separated (b : Grid n → Shift.Batch) (d : Grid n → Short.Batch)
    (δ : ℝ) (f : Grid n → ZMod L → E → ℝ) : Prop extends a.Parameters r where
  width : 0 < δ
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  checks : ∀ x ∈ a.sites, (b x).Checks M (a.site x).radius
  bounds : ∀ x ∈ a.sites, a.LocalBound r e x (b x) (d x) δ (f x)
  cost : (∑ x ∈ a.sites, (a.site x).b *
    (a.payment (f x) δ x + (d x).allowance M (a.site x).radius + (b x).allowance))
      ≤ tol^2/12*n

theorem shifted_of_separated {b : Grid n → Shift.Batch} {d : Grid n → Short.Batch}
    {δ : ℝ} {f : Grid n → ZMod L → E → ℝ} (h : a.Separated r e b d δ f) :
    a.Shifted r e b δ := by
  refine ⟨h.toParameters,h.width,h.baseline,h.checks,le_trans ?_ h.cost⟩
  exact sum_le_sum fun x hx => mul_le_mul_of_nonneg_left
    (add_le_add (a.remainder_bound r e h.width (h.bounds x hx)) le_rfl) (a.site x).nonneg

end Design

def SeparatedInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (r : Fin a.q → Table.Role) (F : Type) (_ : Fintype F) (e : E ≃ ZMod M × F)
    (b : Grid n → Shift.Batch) (d : Grid n → Short.Batch)
    (δ : ℝ) (f : Grid n → ZMod L → E → ℝ), a.Separated r e b d δ f

theorem target_of_separated (h : SeparatedInputs) : Target157802 := by
  apply target_of_shifts
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨L,M,nz,hp,E,fe,ne,a,r,F,ff,e,b,d,δ,f,p⟩ := g n hn
  exact ⟨L,M,nz,hp,E,fe,ne,a,r,F,ff,e,b,δ,a.shifted_of_separated r e p⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.remainder_bound
#print axioms NTL157.GridLine.Design.shifted_of_separated
#print axioms NTL157.GridLine.target_of_separated
