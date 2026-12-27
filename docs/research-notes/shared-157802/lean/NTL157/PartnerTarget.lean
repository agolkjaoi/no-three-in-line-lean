import NTL157.PartnerBundle
import NTL157.ShortTarget

/-! The shared-form part of the remainder can now be supplied by
deterministic displacement, weight and width tests. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open NoThreeLine Finset
open scoped Classical
namespace Design
variable {n L M : ℕ} [NeZero L] [Fact M.Prime] {E F : Type}
    [Fintype E] [Fintype F] [Nonempty E] (a : Design n L M E)
    (r : Fin a.q → Table.Role) (e : E ≃ ZMod M × F)

structure Bundled (b : Grid n → Shift.Batch) (d : Grid n → Short.Batch)
    (δ : ℝ) (g : Grid n → Partner.Bundle L E) : Prop extends a.Parameters r where
  width : 0 < δ
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  checks : ∀ x ∈ a.sites, (b x).Checks M (a.site x).radius
  tests : ∀ x ∈ a.sites, (d x).Checks M (a.site x).radius
  forms : ∀ x ∈ a.sites, (g x).Checks (a.site x) e
  fits : ∀ x ∈ a.sites, (b x).budget + δ ≤ a.room r x
  compare : ∀ x ∈ a.sites, ∀ u ∈ (a.site x).window, ∀ t,
    (d x).Clear ((a.site x).signed u) (e t).1 →
    a.plan.originalMean x u t ≤ (b x).cost ((a.site x).signed u) (e t).1 + (g x).total u t
  cost : (∑ x ∈ a.sites, (a.site x).b *
    ((g x).budget (a.site x) / δ + (d x).allowance M (a.site x).radius + (b x).allowance))
      ≤ tol^2/12*n

theorem separated_of_bundled {b : Grid n → Shift.Batch} {d : Grid n → Short.Batch}
    {δ : ℝ} {g : Grid n → Partner.Bundle L E} (h : a.Bundled r e b d δ g) :
    a.Separated r e b d δ (fun x => (g x).total) := by
  have hbox := fun x hx => (g x).total_bound (a.site x) e (h.forms x hx)
  refine ⟨h.toParameters,h.width,h.baseline,h.checks,?_,le_trans ?_ h.cost⟩
  · exact fun x hx => ⟨h.tests x hx,h.fits x hx,(hbox x hx).1,h.compare x hx⟩
  · exact sum_le_sum fun x hx => mul_le_mul_of_nonneg_left
      (add_le_add (add_le_add (div_le_div_of_nonneg_right (hbox x hx).2 h.width.le)
        le_rfl) le_rfl) (a.site x).nonneg

end Design

def BundledInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (r : Fin a.q → Table.Role) (F : Type) (_ : Fintype F) (e : E ≃ ZMod M × F)
    (b : Grid n → Shift.Batch) (d : Grid n → Short.Batch)
    (δ : ℝ) (f : Grid n → Partner.Bundle L E), a.Bundled r e b d δ f

theorem target_of_bundled (h : BundledInputs) : Target157802 := by
  apply target_of_separated
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨L,M,nz,hp,E,fe,ne,a,r,F,ff,e,b,d,δ,f,p⟩ := g n hn
  exact ⟨L,M,nz,hp,E,fe,ne,a,r,F,ff,e,b,d,δ,(fun x => (f x).total),a.separated_of_bundled r e p⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.separated_of_bundled
#print axioms NTL157.GridLine.target_of_bundled
