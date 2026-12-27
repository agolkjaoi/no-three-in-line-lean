import NTL157.NodePlan
import NTL157.NodeAxis
import NTL157.FoldMesh

/-! Choose the binned price calculation or a finite strip test. The
coarse enclosures can be computed on an ancestor of the pivot triangle. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

inductive Shared (D : Shape) (v : Table.Role) (c : Chart) (d : ℕ) : ℝ → ℝ → Values → Prop
  | priced {A : Shape} {G : Rows} {g m k h : ℕ} {L R l r : ℝ} {B : Vectors} {U : Ends}
      (len : r-l = (h:ℝ)/d) (lift : Lift A D G g) (seg : Segment L R l r k m)
      (roles : Individual A v c L R B) (tot : Common D v c l r U) :
      Shared D v c d l r (fun i => h * charge (measured v B G g m k U) i)
  | strip {l r : ℝ} {a h : ℕ} (lt : l < r) (len : r-l = (h:ℝ)/d) (hc : Axis D v c l r a) :
      Shared D v c d l r (fun _ => h * (3*a^2))
  | split {l x r : ℝ} {p q : Values} (first : Shared D v c d l x p) (second : Shared D v c d x r q) :
      Shared D v c d l r (fun i => p i+q i)

theorem shared_mesh {D : Shape} {v : Table.Role} {c : Chart} {d : ℕ} {l r : ℝ} {p : Values}
    (h : Shared D v c d l r p) : Mesh D v c d l r p := by
  induction h with
  | priced len lift seg roles tot =>
    exact Mesh.priced len lift seg (individual_roles roles) (common_total tot)
  | strip lt len hc => exact Mesh.strip lt len (axis_strip hc)
  | split _ _ left right => exact Mesh.split left right

end NTL157.Node

#print axioms NTL157.Node.shared_mesh
