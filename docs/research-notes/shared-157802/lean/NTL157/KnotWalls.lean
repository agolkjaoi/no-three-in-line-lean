import NTL157.KnotPieces

/-! A redundant finite list of proper walls. We do not need to compare
the equations in different cells, or to decide which cuts are active. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

abbrev WallId := Grid 160 × (Fin 3 ⊕ Bool × Fin 3)

def border (i : Grid 160) (j : Fin 3) : Wall :=
  if j.val = 0 then ⟨160,0,i.1.val,Or.inl (by norm_num)⟩
  else if j.val = 1 then ⟨0,160,i.2.val,Or.inr (by norm_num)⟩
  else ⟨160,-160,(i.1.val:ℝ)-i.2.val,Or.inl (by norm_num)⟩

def boundaries (F : Fields) (i : WallId) : Wall :=
  match i.2 with
  | .inl j => border i.1 j
  | .inr (s,j) => cutWall (fieldKey F.T i.1 s) j

theorem full (a : Density) (F : Fields) :
    ∃ d : Fin (Fintype.card WallId) → Wall, (schedule a F).full a d := by
  apply wall_cover _ _ (boundaries F)
  intro z _ i hi hp
  rcases tri_cover i z hi with ⟨s,hs⟩ | (hx | hy | hd)
  · rcases band_cover (fieldKey F.T i s) z with ⟨j,hj⟩ | ⟨j,hj⟩
    · exact Or.inl ⟨_,covered_slice a F i s j z hp hs hj⟩
    · exact Or.inr ⟨(i,.inr (s,j)),hj⟩
  · exact Or.inr ⟨(i,.inl 0),by simpa [boundaries,border] using hx⟩
  · exact Or.inr ⟨(i,.inl 1),by simpa [boundaries,border] using hy⟩
  · refine Or.inr ⟨(i,.inl 2),?_⟩
    norm_num [boundaries,border]
    linarith only [hd]

end NTL157.Knot

#print axioms NTL157.Knot.full
