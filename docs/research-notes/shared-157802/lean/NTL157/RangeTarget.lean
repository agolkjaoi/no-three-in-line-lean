import NTL157.RangeTiled

/-! # D5 on the original board
Only the height-restricted unmarked predecessor risk appears in this target.
No numerical bound on a remainder or a tiling budget is an input. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine
open scoped Classical

namespace Design.Labels
variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E}
    (l : Labels a) (d : l.Phase F) (role : Fin a.q → Table.Role)

structure Board (G : Grid n → Cuts a.q) : Prop extends l.Ready d role where
  large : (10:ℝ)^100 ≤ Real.log n
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  risk : ∀ x ∈ a.sites, a.debit x + a.heightRisk x ((G x).limit n) ≤
    (Table.alpha (role (a.layout.role x)) - 3*Slack.gamma/4)*Real.log n

theorem checked (G : Grid n → Cuts a.q) (p : l.Board d role G)
    (s : Grid n → Shift.Batch) (hs : ∀ x ∈ a.sites, l.Tiled x (G x) (s x)) :
    l.Checked d role s (fun x => l.shorts x (G x).J) := by
  have hl : 1 ≤ Real.log n := le_trans (by norm_num) p.large
  have hn : 0 < n := by
    by_contra! hz
    have := Nat.eq_zero_of_le_zero hz
    norm_num [this] at hl
  refine ⟨p.toReady,le_trans (by norm_num) p.large,p.baseline,
    fun x hx => (hs x hx).checks,
    fun x hx => l.shorts_checks p.toReady (hs x hx).tests,
    fun x hx => (hs x hx).fits hn hl (p.risk x hx),
    fun x hx => l.shorts_allowance p.toReady (hs x hx).tests,
    fun x hx => (hs x hx).shifts,?_⟩
  exact l.domains_tail d p.toReady hl (fun x => l.shorts x (G x).J) s
    (fun x => a.gapPairs x (G x)) (fun x hx => (hs x hx).domains p.toReady)
    (a.gap_total p.toParameters hn p.large G fun x hx => (hs x hx).good)

end Design.Labels

def TilingInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (P M : ℕ) (_ : NeZero P) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n (2001*M*P) M E)
    (l : Design.Labels a) (F : Type) (_ : Fintype F) (d : l.Phase F)
    (r : Fin a.q → Table.Role) (G : Grid n → Design.Cuts a.q)
    (s : Grid n → Shift.Batch), l.Board d r G ∧ ∀ x ∈ a.sites, l.Tiled x (G x) (s x)

theorem target_of_tiling (h : TilingInputs) : Target157802 := by
  apply target_of_labels
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨P,M,nz,hp,E,fe,ne,a,l,F,ff,d,r,G,s,p,hs⟩ := g n hn
  exact ⟨P,M,nz,hp,E,fe,ne,a,l,F,ff,d,r,s,_,l.checked d r G p s hs⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.Labels.checked
#print axioms NTL157.GridLine.target_of_tiling
