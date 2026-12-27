import NTL157.ScaleTail
import NTL157.ScaleMargins

/-! Raw board inputs. The A, B and T fields of the input design are
ignored. The single per-pivot test compares an original slope mean with
the budget left after paying for all low directions. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Slack Finset NoThreeLine
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E]
    (a : Design n L M E) (r : Fin a.q → Table.Role)

def debit (x : Grid n) := a.plan.lowRisk x (fun j => (a.site j).b)

def room (x : Grid n) :=
  (Table.alpha (r (a.layout.role x)) - 5*gamma/8)*Real.log n - a.debit x

def funded : Design n L M E :=
  {a with A := a.debit, B := a.room r, T := fun _ => gamma/8*Real.log n}

structure Raw : Prop extends a.Parameters r where
  baseline : (tableMass - tol)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  tail : ∀ x ∈ a.sites, a.plan.Tail x (a.room r x)

variable {r} [Nonempty E]

theorem raw_profile (p : a.Raw r) (hl : 1 ≤ Real.log n) :
    (a.funded r).Profile r := by
  refine ⟨⟨p.grid,p.root,p.positive,p.density,p.roles,p.W,p.Y,p.Z,p.widths,p.peak,p.low⟩,
    p.baseline,fun _ _ => le_rfl,?_,fun _ _ => rfl,?_,?_⟩
  · intro x hx
    exact a.plan.tail_nonneg x (p.tail x hx)
  · intro x _
    change a.debit x + a.room r x ≤ (Table.alpha (r (a.layout.role x)) - 5*gamma/8)*Real.log n
    unfold room
    exact le_of_eq (by ring)
  · intro x hx
    apply (a.funded r).plan.tail_input x
    · change 0 < gamma/8*Real.log n
      exact mul_pos (by norm_num [gamma]) (lt_of_lt_of_le zero_lt_one hl)
    · exact p.tail x hx

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.raw_profile
