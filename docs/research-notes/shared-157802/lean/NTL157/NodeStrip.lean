import NTL157.NodeMixed
import NTL157.NodeStop
import NTL157.NodeCells

/-! A slab is indexed by the main coordinate of a chart. Either sign gives
radial speed one in that coordinate. All the open source triangles in a
slab are disjoint, so the sum of their spans is at most one pixel width. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def slab (c : Chart) (q : Tri) : Fin 160 := if c.1 then q.1.1 else q.1.2

def slabRegion (c : Chart) (i : Fin 160) : Set (ℝ × ℝ) :=
  {p | p.1 ∈ Set.Icc (0:ℝ) 1 ∧ p.2 ∈ Set.Icc (0:ℝ) 1 ∧
    (i.val:ℝ) ≤ 160*(if c.1 then p.1 else p.2) ∧
    160*(if c.1 then p.1 else p.2) < (i.val:ℝ)+1}

def openTri (q : Tri) : Set (ℝ × ℝ) := {p | holds (triFaces q.1 q.2) p}

theorem tri_boxed (q : Tri) : boxed (openTri q) :=
  fun p hp => pixel_boxed q.1 p (tri_cell _ _ p hp)

theorem shared_sub_tri (v : Table.Role) (q : Tri) (z : ℝ × ℝ) :
    sharedZone v q z ⊆ openTri q := by
  intro p hp
  unfold sharedZone at hp
  split at hp <;> exact hp.2.2.1

theorem tri_in_slab (c : Chart) (q : Tri) :
    openTri q ⊆ slabRegion c (slab c q) := by
  intro p hp
  have ⟨hx,hy⟩ := tri_boxed q p hp
  have he := tri_cell q.1 q.2 p hp
  refine ⟨hx,hy,?_⟩
  unfold slab
  split
  · exact ⟨he.1,he.2.1⟩
  · exact he.2.2

theorem slab_width (z : ℝ × ℝ) (c : Chart) (t : ℝ) (i : Fin 160) :
    spanLength z c (slabRegion c i) t ≤ 1/160 := by
  refine spanLength_le z c t (by norm_num) ?_
  intro a b ha hb
  have h := ha.2.2
  have g := hb.2.2
  rcases c with ⟨x,y⟩
  cases x <;> cases y <;> norm_num [rayAt] at h g <;> linarith only [h,g]

theorem slab_span (z : ℝ × ℝ) (c : Chart) (t : ℝ) (i : Fin 160)
    (J : Finset Tri) (h : ∀ q ∈ J, slab c q = i) :
    ∑ q ∈ J, spanLength z c (openTri q) t ≤ 1/160 := by
  have hs' (q : Tri) (he : slab c q = i) : openTri q ⊆ slabRegion c i :=
    he ▸ tri_in_slab c q
  have hs (q : ↥J) : openTri q.val ⊆ slabRegion c i :=
    hs' q.val (h q.val q.property)
  calc
    _ = ∑ q : ↥J, spanLength z c (openTri q.val) t :=
      (sum_attach J (fun q => spanLength z c (openTri q) t)).symm
    _ ≤ spanLength z c (slabRegion c i) t := by
      refine sum_span z c t (fun q : ↥J => openTri q.val) _ (fun _ h => ⟨h.1,h.2.1⟩)
        (fun _ => faces_convex _) hs ?_
      intro j k h p hj hk
      obtain ⟨he,he'⟩ := tri_unique j.val.1 k.val.1 j.val.2 k.val.2 p hj hk
      exact h (Subtype.ext (Prod.ext he he'))
    _ ≤ _ := slab_width z c t i

end NTL157.Node

#print axioms NTL157.Node.tri_boxed
#print axioms NTL157.Node.shared_sub_tri
#print axioms NTL157.Node.tri_in_slab
#print axioms NTL157.Node.slab_width
#print axioms NTL157.Node.slab_span
