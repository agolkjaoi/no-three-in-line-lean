import NTL157.FoldNormalize
import NTL157.FoldPlain

/-! All three routes produce a plane of normalized scores. Upper envelopes
across roles can be taken before descending to a child. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

inductive Report : Shape → Table.Role → Wts → Prop
  | priced {D : Shape} {v : Table.Role} {d : ℕ} {q : Chart → Values}
      (hd : 0 < d) (h : ∀ c, Mesh D v c d 0 1 (q c)) :
      Report D v (fun i => normal v (amount d (∑ c, q c i)))
  | direct {D : Shape} {v : Table.Role} {q : Chart → Matrix3} {u : ℝ}
      (h : ∀ c, Plain D v c 0 1 (q c)) (cap : six q u) :
      Report D v (fun _ => normal v u)
  | widen {D : Shape} {v : Table.Role} {p q : Wts} (h : Report D v p) (upper : ∀ i, p i ≤ q i) :
      Report D v q
  | restrict {D : Shape} {v : Table.Role} {p : Wts} (h : Report D v p) (j : Fin 4) :
      Report (child D j) v (childCoord p j)

theorem report_plane {D : Shape} {v : Table.Role} {p : Wts} (h : Report D v p) :
    Plane D v (raw v p) := by
  induction h with
  | @priced D v d q _ hm =>
    rw [raw_normal v (fun i => amount d (∑ c, q c i))]
    exact mesh_plane D v d q hm
  | @direct D v q u hm cap =>
    rw [raw_normal v (fun _ => u)]
    exact plain_plane D v q u hm cap
  | widen _ upper ih => exact plane_mono _ _ _ _ ih (raw_le _ _ _ upper)
  | restrict _ j ih =>
    rw [raw_child]
    exact plane_child _ _ _ ih j

theorem report_tile {D : Shape} {v : Table.Role} {p : Wts}
    (h : Report D v p) (ht : ∀ i, p i ≤ 1) :
    ∃ q : Matrix3, (D.tile v q).encloses fixed actual ∧ (D.tile v q).passes :=
  plane_tile D v _ (report_plane h) (raw_pass v p ht)

end NTL157.Fold

#print axioms NTL157.Fold.report_plane
#print axioms NTL157.Fold.report_tile
