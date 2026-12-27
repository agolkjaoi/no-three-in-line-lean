import NTL157.MirrorSplit
import NTL157.MirrorMask
import NTL157.MirrorFixed

/-! A split node inherits every point from a child. A leaf only needs
prices for bands admitted by the affine vertex tests. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

def Leaf (i : Grid 160) (s : Bool) (D : Shape) : Prop :=
  ∀ j, mask D (fieldKey fields.T i s) j →
    ∃ q : Fin 3 → Fin 3 → ℝ, (D.tile (classOf i s j) q).encloses fixed actual ∧
      (D.tile (classOf i s j) q).passes

inductive Covered (i : Grid 160) (s : Bool) : Shape → Prop
  | leaf {D} (test : Leaf i s D) : Covered i s D
  | split {D} (four : ∀ j, Covered i s (child D j)) : Covered i s D

theorem find_leaf {i : Grid 160} {s : Bool} {D : Shape} (hc : Covered i s D)
    (z : ℝ × ℝ) (hz : D.has z) : ∃ A, Leaf i s A ∧ A.has z := by
  induction hc with
  | leaf h => exact ⟨_,h,hz⟩
  | @split D _ ih =>
    obtain ⟨k,hw⟩ := split_cover D z hz
    exact ih k hw

theorem covered_price {i : Grid 160} {s : Bool} {D : Shape} (hc : Covered i s D)
    (z : ℝ × ℝ) (hz : interior z) (hr : ∃ r, estate fixed.v r z) (hd : D.has z)
    (j : Fin 4) (hw : window j (evalKey (fieldKey fields.T i s) z))
    (hv : fixed.role z = classOf i s j) : Budget (fixed.role z) (fixed.J actual z) := by
  obtain ⟨A,hA,ha⟩ := find_leaf hc z hd
  obtain ⟨q,he,hp⟩ := hA j (mask_cover A _ j z ha hw)
  obtain ⟨b,⟨hb,hs⟩,heq⟩ := ha
  obtain ⟨C,hh,ht⟩ := he b hb hs z heq hz hr hv
  rw [hv]
  exact ⟨C,hh,ht.trans (triangle_six hb hs q hp)⟩

end NTL157.Mirror

#print axioms NTL157.Mirror.find_leaf
#print axioms NTL157.Mirror.covered_price
