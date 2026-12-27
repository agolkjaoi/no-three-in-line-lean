import NTL157.KnotPlan
import NTL157.KnotClock
import NTL157.KnotBands
import NTL157.KnotFaces

/-! A finite family with deliberately empty pieces. Each pixel receives
two triangles and four clock bands. We avoid enumerating the nonempty
slices. A zero pixel is represented by an impossible face. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle GridLine.Design

abbrev PieceId := Grid 160 × Bool × Fin 4
def orderPieces := Fintype.equivFin PieceId
abbrev count := Fintype.card PieceId

def faces (a : Density) (F : Fields) (i : Grid 160) (s : Bool) (j : Fin 4) : List Face :=
  if 0 < a.g i then triFaces i s ++ bandFaces (fieldKey F.T i s) j
  else [⟨⟨0,0,0⟩,0,true⟩]

def pieces (a : Density) (F : Fields) : Pieces count where
  sides r := let i := orderPieces.symm r; faces a F i.1 i.2.1 i.2.2
  cell r := (orderPieces.symm r).1
  role r := let i := orderPieces.symm r; classOf i.1 i.2.1 i.2.2
  phase r := phaseKey (orderPieces.symm r).2.2
  value r := let i := orderPieces.symm r; clockKey F i.1 i.2.1 i.2.2

variable (a : Density) (F : Fields)

theorem in_piece (r : Fin count) (z : ℝ × ℝ) :
    let i := orderPieces.symm r
    estate (pieces a F) r z ↔ 0 < a.g i.1 ∧ holds (triFaces i.1 i.2.1) z ∧
      bh (bandFaces (fieldKey F.T i.1 i.2.1) i.2.2) z := by
  let i := orderPieces.symm r
  change holds (faces a F i.1 i.2.1 i.2.2) z ↔ _
  by_cases he : 0 < a.g i.1
  · rw [faces,if_pos he,holds_append]
    exact ⟨fun h => ⟨he,h⟩,fun h => h.2⟩
  · rw [faces,if_neg he]
    have h : ¬ holds [⟨⟨0,0,0⟩,0,true⟩] z := by simp [holds,evalKey]
    exact iff_of_false h fun e => he e.1

theorem unique_piece (z : ℝ × ℝ) (_ : interior z) (p q : Fin count)
    (hp : estate (pieces a F) p z) (hq : estate (pieces a F) q z) : p = q := by
  obtain ⟨_,ht,hb⟩ := (in_piece a F p z).mp hp
  obtain ⟨_,ht',hb'⟩ := (in_piece a F q z).mp hq
  obtain ⟨hi,hs⟩ := tri_unique _ _ _ _ z ht ht'
  rw [hi,hs] at hb
  exact orderPieces.symm.injective (Prod.ext hi (Prod.ext hs (band_unique _ _ _ _ hb hb')))

theorem piece_cell (z : ℝ × ℝ) (_ : interior z) (p : Fin count)
    (hp : estate (pieces a F) p z) :
    inCell ((pieces a F).cell p) z.1 z.2 :=
  tri_cell _ _ _ ((in_piece a F p z).mp hp).2.1

def schedule : Plan count := makePlan (pieces a F) (unique_piece a F) (piece_cell a F)

theorem covered_slice (i : Grid 160) (s : Bool) (j : Fin 4) (z : ℝ × ℝ)
    (hp : 0 < a.g i) (ht : holds (triFaces i s) z)
    (hb : bh (bandFaces (fieldKey F.T i s) j) z) :
    estate (schedule a F).v (orderPieces (i,s,j)) z := by
  apply (in_piece a F _ z).mpr
  simp only [Equiv.symm_apply_apply]
  exact ⟨hp,ht,hb⟩

end NTL157.Knot

#print axioms NTL157.Knot.in_piece
#print axioms NTL157.Knot.unique_piece
#print axioms NTL157.Knot.piece_cell
#print axioms NTL157.Knot.covered_slice
