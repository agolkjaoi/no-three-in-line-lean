import NTL157.FoldRoute
import NTL157.MirrorTarget

/-! From local chord enclosures, finite score comparisons and subdivision
trees to the exact no-three-in-line target. The inputs remain explicit. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

def Evaluated (i : Grid 160) (s : Bool) (D : Shape) : Prop :=
  ∀ j, mask D (fieldKey fields.T i s) j →
    ∃ p : Wts, Report D (classOf i s j) p ∧ ∀ a, p a ≤ 1

inductive Checked (i : Grid 160) (s : Bool) : Shape → Prop
  | leaf {D} (test : Evaluated i s D) : Checked i s D
  | split {D} (four : ∀ j, Checked i s (child D j)) : Checked i s D

theorem evaluated_leaf {i : Grid 160} {s : Bool} {D : Shape} (h : Evaluated i s D) :
    Leaf i s D := by
  intro j hj
  obtain ⟨p,hr,ht⟩ := h j hj
  exact report_tile hr ht

theorem checked_covered {i : Grid 160} {s : Bool} {D : Shape} (h : Checked i s D) :
    Covered i s D := by
  induction h with
  | leaf test => exact Covered.leaf (evaluated_leaf test)
  | split _ ih => exact Covered.split ih

def Inputs : Prop :=
  ∀ i s, InHalf i s → Checked i s (baseShape i s)

theorem forest_of_endpoints (h : Inputs) : Forest :=
  fun i s hs => checked_covered (h i s hs)

theorem target_of_endpoints (h : Inputs) : Target157802 :=
  target_of_forest (forest_of_endpoints h)

end NTL157.Fold

#print axioms NTL157.Fold.evaluated_leaf
#print axioms NTL157.Fold.checked_covered
#print axioms NTL157.Fold.forest_of_endpoints
#print axioms NTL157.Fold.target_of_endpoints
