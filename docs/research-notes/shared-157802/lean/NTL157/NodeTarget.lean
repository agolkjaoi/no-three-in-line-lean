import NTL157.NodeDirect
import NTL157.NodeShared
import NTL157.FoldTarget

/-! Local cell witnesses feed the two cost methods. Only the final
subdivision leaves are subjected to the unit threshold. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

inductive Score : Shape → Table.Role → Wts → Prop
  | priced {D : Shape} {v : Table.Role} {d : ℕ} {q : Chart → Values}
      (hd : 0 < d) (h : ∀ c, Shared D v c d 0 1 (q c)) :
      Score D v (fun i => normal v (amount d (∑ c, q c i)))
  | direct {D : Shape} {v : Table.Role} {d n : ℕ} {q : Chart → Counts}
      (hd : 0 < d) (h : ∀ c, Direct D v c d 0 1 (q c))
      (cap : ∀ i j, i ≤ j → (∑ c, q c i j) ≤ n) :
      Score D v (fun _ => normal v (directAmount d n))
  | widen {D : Shape} {v : Table.Role} {p q : Wts} (h : Score D v p) (high : ∀ i, p i ≤ q i) :
      Score D v q
  | restrict {D : Shape} {v : Table.Role} {p : Wts} (h : Score D v p) (j : Fin 4) :
      Score (child D j) v (childCoord p j)

theorem score_report {D : Shape} {v : Table.Role} {p : Wts} (h : Score D v p) :
    Report D v p := by
  induction h with
  | @priced D v d q hd h => exact Report.priced (q := q) hd (fun c => shared_mesh (h c))
  | direct _ h cap => exact direct_pass h cap
  | widen _ high ih => exact Report.widen ih high
  | restrict _ j ih => exact Report.restrict ih j

inductive Witness (i : Grid 160) (s : Bool) : Shape → Prop
  | leaf {D} (h : ∀ j, mask D (fieldKey fields.T i s) j →
      ∃ p : Wts, Score D (classOf i s j) p ∧ ∀ a, p a ≤ 1) : Witness i s D
  | split {D} (four : ∀ j, Witness i s (child D j)) : Witness i s D

theorem checked {i : Grid 160} {s : Bool} {D : Shape} (h : Witness i s D) :
    Fold.Checked i s D := by
  induction h with
  | leaf h =>
    apply Fold.Checked.leaf
    intro j hj
    obtain ⟨p,he,ht⟩ := h j hj
    exact ⟨p,score_report he,ht⟩
  | split _ ih => exact Fold.Checked.split ih

def Certificates : Prop := ∀ i s, InHalf i s → Witness i s (baseShape i s)

theorem endpoints (h : Certificates) : Fold.Inputs :=
  fun i s hs => checked (h i s hs)

theorem target_of_cells (h : Certificates) : Target157802 :=
  target_of_endpoints (endpoints h)

end NTL157.Node

#print axioms NTL157.Node.score_report
#print axioms NTL157.Node.checked
#print axioms NTL157.Node.endpoints
#print axioms NTL157.Node.target_of_cells
