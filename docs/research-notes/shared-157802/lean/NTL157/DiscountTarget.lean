import NTL157.PatchTarget
import NTL157.RoleCases

/-! # Manuscript interface
Part A supplies a symmetric height cutoff from the table. It need
not supply a bound for all high directions. Only the lower bound on B+1
is needed to pass from the geometric inequality to the finite D5 proof. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open NoThreeLine Finset
open scoped Classical

namespace Design.Labels
variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E}
    (l : Labels a) (d : l.Phase F) (role : Fin a.q → Table.Role)

def exponent {q : ℕ} (r : Fin q → Table.Role) (v : Fin q) (t : Fin q × Fin q) : ℝ :=
  (Table.discount (r v) (r t.1) (r t.2) : ℝ) / Table.F

structure Discounted (G : Fin a.q → Cuts a.q) : Prop extends l.Ready d role where
  large : (10:ℝ)^100 ≤ Real.log n
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  second : ∀ v t, (n:ℝ)^(exponent role v t) ≤ ((G v).B t:ℝ)+1
  risk : ∀ x ∈ a.sites, a.debit x +
    a.heightRisk x (fun t => (n:ℝ)^(1 - exponent role (a.layout.role x) t)) ≤
    (Table.alpha (role (a.layout.role x)) - 7*Slack.gamma/8)*Real.log n

theorem board {G : Fin a.q → Cuts a.q} (h : l.Discounted d role G) :
    l.Board d role (fun x => G (a.layout.role x)) := by
  have hl := h.large
  have hn : 0 < n := by
    by_contra! hz
    norm_num [Nat.eq_zero_of_le_zero hz] at hl
  refine ⟨h.toReady,hl,h.baseline,?_⟩
  intro x hx
  have hh := a.heightRisk_powers x hn (exponent role (a.layout.role x))
    (g := G (a.layout.role x)) (h.second _)
  refine (add_le_add le_rfl hh).trans ((h.risk x hx).trans ?_)
  apply mul_le_mul_of_nonneg_right _ (le_trans (by norm_num) hl)
  unfold Slack.gamma
  linarith

end Design.Labels

def DiscountInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (P M : ℕ) (_ : NeZero P) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n (2001*M*P) M E)
    (l : Design.Labels a) (F : Type) (_ : Fintype F) (d : l.Phase F)
    (r : Fin a.q → Table.Role) (u : ℕ) (v : a.Patches u)
    (G : Fin a.q → Design.Cuts a.q) (H : Fin a.q → Design.Motion a.q),
    l.Discounted d r G ∧ v.Exact ∧ Design.Motion.PerRole l G H u

theorem target_of_discount (h : DiscountInputs) : Target157802 := by
  apply target_of_patches
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨P,M,nz,hp,E,fe,ne,a,l,F,ff,d,r,u,v,G,H,p,hv,hm⟩ := g n hn
  exact ⟨P,M,nz,hp,E,fe,ne,a,l,F,ff,d,r,u,v,G,H,l.board d r p,hv,hm⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.Labels.board
#print axioms NTL157.GridLine.target_of_discount
