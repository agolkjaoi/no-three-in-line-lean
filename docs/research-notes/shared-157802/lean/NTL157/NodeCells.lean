import NTL157.NodeCell

/-! Full-cell bounds for the two mixed aggregation passes. A role can use
any subset of predecessor pieces. The total pass may first forget the
clock cut and keep only the strict triangle boundaries. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

theorem faces_convex (fs : List Face) : Convex ℝ {p | holds fs p} := by
  have he (f : Face) (p : ℝ × ℝ) :
      cutFace 1 (liftFace 1 f) p ↔ evalKey f.key p < f.bound ∨
        (evalKey f.key p = f.bound ∧ f.strict = false) := by
    simp only [cutFace,liftFace,lift_eval (by decide : 0 < 1)]
  intro x hx y hy a b ha hb hab f hf
  exact (he _ _).mp (cutFace_convex 1 (liftFace 1 f)
    ((he f x).mpr (hx f hf)) ((he f y).mpr (hy f hf)) ha hb hab)

theorem role_cells (J : Finset (Fin Knot.count)) (S : Finset (Grid 160))
    (h : ∀ p ∈ J, 0 < actual.g (fixed.v.cell p) → fixed.v.cell p ∈ S)
    (z : ℝ × ℝ) (c : Chart) (t : ℝ) :
    (∑ p ∈ J, actual.g (fixed.v.cell p) * spanLength z c (fixed.zone z p) t) ≤
      ∑ i ∈ S, actual.g i * spanLength z c (pixel i) t := by
  refine cells_bound z c t actual J S fixed.v.cell (fixed.zone z) (fixed.zone z)
    h (fun _ => Set.Subset.rfl) (zone_convex fixed z) ?_ ?_
  · intro j p hp
    exact fixed.cells p (estate_inside j p hp.2.2.1) j hp.2.2.1
  · intro j k p hj hk
    exact fixed.unique p (estate_inside j p hj.2.2.1) j k hj.2.2.1 hk.2.2.1

theorem total_cells (v : Table.Role) (J : Finset Tri) (S : Finset (Grid 160))
    (h : ∀ q ∈ J, 0 < actual.g q.1 → q.1 ∈ S)
    (z : ℝ × ℝ) (c : Chart) (t : ℝ) :
    (∑ q ∈ J, actual.g q.1 * spanLength z c (sharedZone v q z) t) ≤
      ∑ i ∈ S, actual.g i * spanLength z c (pixel i) t := by
  refine cells_bound z c t actual J S Prod.fst (fun q => sharedZone v q z)
    (fun q => {p | holds (triFaces q.1 q.2) p}) h ?_ (fun _ => faces_convex _) ?_ ?_
  · intro q p hp
    unfold sharedZone at hp
    split at hp <;> exact hp.2.2.1
  · intro q p hp
    exact tri_cell _ _ p hp
  · intro j k p hj hk
    obtain ⟨he,he'⟩ := tri_unique j.1 k.1 j.2 k.2 p hj hk
    exact Prod.ext he he'

end NTL157.Node

#print axioms NTL157.Node.faces_convex
#print axioms NTL157.Node.role_cells
#print axioms NTL157.Node.total_cells
