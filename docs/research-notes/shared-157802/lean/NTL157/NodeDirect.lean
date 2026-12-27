import NTL157.NodePlan
import NTL157.FoldSum

/-! A direct chart can be assembled from individual or grouped cell
certificates. Only the final six joint numerators need comparisons. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

inductive Direct (D : Shape) (v : Table.Role) (c : Chart) (d : ℕ) : ℝ → ℝ → Counts → Prop
  | leaf {l r : ℝ} {h : ℕ} {B : Vectors} (lt : l < r) (len : r-l = (h:ℝ)/d)
      (roles : Individual D v c l r B) : Direct D v c d l r (fun i j => h * entry v B i j)
  | split {l x r : ℝ} {A B : Counts} (left : Direct D v c d l x A) (right : Direct D v c d x r B) :
      Direct D v c d l r (fun i j => A i j + B i j)

theorem direct_tally {D : Shape} {v : Table.Role} {c : Chart} {d : ℕ} {l r : ℝ} {p : Counts}
    (h : Direct D v c d l r p) : Tally D v c d l r p := by
  induction h with
  | leaf lt len roles => exact Tally.leaf lt len (individual_roles roles)
  | split _ _ left right => exact Tally.split left right

theorem direct_pass {D : Shape} {v : Table.Role} {d n : ℕ} {q : Chart → Counts}
    (h : ∀ c, Direct D v c d 0 1 (q c)) (hmax : ∀ i j, i ≤ j → (∑ c, q c i j) ≤ n) :
    Report D v (fun _ => normal v (directAmount d n)) :=
  direct_report (q := q) (fun c => direct_tally (h c)) hmax

end NTL157.Node

#print axioms NTL157.Node.direct_tally
#print axioms NTL157.Node.direct_pass
