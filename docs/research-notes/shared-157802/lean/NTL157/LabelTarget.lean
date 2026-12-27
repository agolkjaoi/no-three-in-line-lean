import NTL157.LabelLocal
import NTL157.LabelTail

/-! # D4 on the original board

There is no local pair comparison in this target. The remaining high-line
estimate uses only deterministic signed-tick and phase kernels over the
original predecessor pairs, with no scan of the quadratic draws. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open NoThreeLine Finset
open scoped Classical
namespace Design.Labels
variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    [Fintype E] [Nonempty E] [Fintype F] {a : Design n (2001*M*P) M E}
    (l : Labels a) (d : l.Phase F) (role : Fin a.q → Table.Role)

structure Checked (b : Grid n → Shift.Batch) (s : Grid n → Short.Batch) : Prop
    extends l.Ready d role where
  large : (10:ℝ)^46 ≤ Real.log n
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  checks : ∀ x ∈ a.sites, (b x).Checks M (a.site x).radius
  tests : ∀ x ∈ a.sites, (s x).Checks M (a.site x).radius
  fits : ∀ x ∈ a.sites, (b x).budget + Partner.margin n ≤ a.room role x
  short : ∀ x ∈ a.sites, (s x).allowance M (a.site x).radius ≤ tol^2/432
  shifts : ∀ x ∈ a.sites, (b x).allowance ≤ tol^2/432
  tail : (∑ x ∈ a.sites, (a.site x).b *
    (l.remainderMean (s x) (b x) x / Partner.margin n)) ≤ tol^2/96*n

theorem proxied {b : Grid n → Shift.Batch} {s : Grid n → Short.Batch}
    (h : l.Checked d role b s) :
    a.Proxied role d.split b s (fun x => l.prices x (s x)) := by
  refine ⟨h.toParameters,h.large,h.toReady.grows,h.baseline,h.checks,h.tests,
    h.fits,h.short,h.shifts,fun x _ _ hj => l.every_group d h.toReady (s x) hj,?_⟩
  have hl : 1 ≤ Real.log n := le_trans (by norm_num) h.large
  exact le_trans (sum_le_sum fun x _ => mul_le_mul_of_nonneg_left
    (div_le_div_of_nonneg_right (l.tail_le (s x) (b x) x) (Partner.margin_pos hl).le)
      (a.site x).nonneg) h.tail

end Design.Labels

def LabelInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (P M : ℕ) (_ : NeZero P) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n (2001*M*P) M E)
    (l : Design.Labels a) (F : Type) (_ : Fintype F) (d : l.Phase F)
    (r : Fin a.q → Table.Role) (b : Grid n → Shift.Batch)
    (s : Grid n → Short.Batch), l.Checked d r b s

theorem target_of_labels (h : LabelInputs) : Target157802 := by
  apply target_of_proxy
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨P,M,nz,hp,E,fe,ne,a,l,F,ff,d,r,b,s,p⟩ := g n hn
  exact ⟨2001*M*P,M,inferInstance,hp,E,fe,ne,a,r,F,ff,d.split,b,s,_,
    l.proxied d r p⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.Labels.proxied
#print axioms NTL157.GridLine.target_of_labels
