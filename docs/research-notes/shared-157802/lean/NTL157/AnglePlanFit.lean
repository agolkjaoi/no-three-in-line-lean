import NTL157.AnglePlan

/-! The lifted schedule reads each face and affine key at the cell
centre. The half-open pixel convention gives a unique table entry,
including on a pixel edge. Each omitted wall remains one proper line. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Tune NoThreeLine GridLine.Design Finset
open scoped Classical

variable {u n w : ℕ}

theorem lift_region (v : Pieces u) (i : Fin u) (x : Grid n) :
    (liftPieces n v).region i x ↔ estate v i (mid x) := by
  rw [← lift_faces (Nat.zero_lt_of_lt x.1.isLt)]
  simp only [mid,cutFace,extendKey_centre,Pieces.region,Face.holds,and_comm]

theorem lift_centre (f : AffineKey) (x : Grid n) :
    (liftKey n f).val x = evalKey f (mid x) := by
  rw [← extendKey_centre, lift_eval (Nat.zero_lt_of_lt x.1.isLt)]
  rfl

private theorem unique_slot {z : ℝ} {i j : Fin 160}
    (a : (i.val:ℝ) ≤ z) (b : z < (i.val:ℝ)+1)
    (c : (j.val:ℝ) ≤ z) (d : z < (j.val:ℝ)+1) : i = j := by
  have hl : i.val < j.val+1 := by exact_mod_cast a.trans_lt d
  have hr : j.val < i.val+1 := by exact_mod_cast c.trans_lt b
  exact Fin.ext (by omega)

theorem Plan.fits (P : Plan u) (n : ℕ) : (liftPieces n P.v).Fits (P.picture n) := by
  refine ⟨?_,?_,?_,?_,?_,?_⟩
  · intro x
    simp only [lift_region,Plan.picture,mem_filter,mem_univ,true_and]
  · intro x i j hi hj
    exact P.unique _ (mid_interior x) i j ((lift_region _ _ _).mp hi) ((lift_region _ _ _).mp hj)
  · intro i x hi
    exact P.roles _ (mid_interior x) i ((lift_region _ _ _).mp hi)
  · intro i x hi
    obtain ⟨a,b,c,d⟩ := inCell_pixel x
    obtain ⟨e,f,g,h⟩ := P.cells _ (mid_interior x) i ((lift_region _ _ _).mp hi)
    exact Prod.ext (unique_slot a b e f) (unique_slot c d g h)
  · intro i x hi
    exact (lift_centre _ x).trans (P.stages _ (mid_interior x) i ((lift_region _ _ _).mp hi))
  · intro i x hi
    exact (lift_centre _ x).trans (P.times _ (mid_interior x) i ((lift_region _ _ _).mp hi))

theorem Plan.cover (P : Plan u) (a : Density) (d : Fin w → Wall) (h : P.full a d)
    (n : ℕ) : ∃ d' : Fin w → Wall, a.Covered (P.picture n).sites d' := by
  refine ⟨fun i => ⟨(d i).X,(d i).Y,(n:ℝ)*(d i).Z-((d i).X+(d i).Y)/2,
    (d i).proper⟩,?_⟩
  intro x hx hp
  rcases h _ (mid_interior x) (pixel2 x) (inCell_pixel x) hp with hs | ⟨i,hi⟩
  · exact (hx (mem_filter.mpr ⟨mem_univ _,hs⟩)).elim
  · refine ⟨i,?_⟩
    have hn : 0 < (n:ℝ) := Nat.cast_pos.mpr (Nat.zero_lt_of_lt x.1.isLt)
    simp only [mid,centre] at hi
    field_simp at hi
    simp only [Wall.onGrid]
    linarith only [hi]

end NTL157.Angle

#print axioms NTL157.Angle.lift_region
#print axioms NTL157.Angle.lift_centre
#print axioms NTL157.Angle.Plan.fits
#print axioms NTL157.Angle.Plan.cover
