import NTL157.MirrorField
import NTL157.MirrorBand

/-! The nonconstant threshold cuts leave open pieces. Transposition
swaps the two triangles of each diagonal pixel, so no diagonal point remains. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

theorem tri_open (i : Grid 160) (s : Bool) :
    IsOpen {z | holds (triFaces i s) z} := by
  cases s <;> simp only [tri_spec,Bool.false_eq_true,if_false,if_true,Set.setOf_and] <;>
    repeat' first | apply IsOpen.inter | apply isOpen_lt | fun_prop

theorem tri_inside (i : Grid 160) (s : Bool) (z : ℝ × ℝ) (ht : holds (triFaces i s) z) :
    interior z := by
  obtain ⟨hx,hx',hy,hy',_⟩ := (tri_spec i s z).mp ht
  have inside (j : Fin 160) (x : ℝ) (h : (j.val:ℝ) < 160*x) (g : 160*x < (j.val:ℝ)+1) :
      0 < x ∧ x < 1 := by
    have he : (j.val:ℝ)+1 ≤ 160 := by exact_mod_cast j.isLt
    constructor <;> linarith only [h,g,he,Nat.cast_nonneg (α := ℝ) j.val]
  exact ⟨(inside _ _ hx hx').1,(inside _ _ hx hx').2,inside _ _ hy hy'⟩

theorem tri_ne (i : Grid 160) (s : Bool) (z : ℝ × ℝ) (ht : holds (triFaces i s) z) :
    z.1 ≠ z.2 := by
  intro he
  have he' : z.swap = z := Prod.ext he.symm he
  have h := (tri_swap i s z).mpr ht
  rw [he'] at h
  have hh := (tri_unique _ _ _ _ z ht h).2
  cases s <;> contradiction

theorem estate_spec (r : Fin count) (z : ℝ × ℝ) :
    let i := orderPieces.symm r
    estate fixed.v r z ↔ 0 < actual.g i.1 ∧ holds (triFaces i.1 i.2.1) z ∧
      window i.2.2 (evalKey (fieldKey fields.T i.1 i.2.1) z) := by
  exact (in_piece actual fields r z).trans
    (and_congr_right fun _ => and_congr_right fun _ =>
      band_iff _ (field_nonflat fields.T (.inl rfl) _ _) _ _)

theorem estate_open (r : Fin count) : IsOpen {w | estate fixed.v r w} := by
  let i := orderPieces.symm r
  by_cases he : 0 < actual.g i.1
  · simp only [estate_spec,show 0 < actual.g (orderPieces.symm r).1 from he,true_and]
    exact (tri_open _ _).inter (window_open _ _)
  · simp only [estate_spec,show ¬0 < actual.g (orderPieces.symm r).1 from he,false_and,
      Set.setOf_false]
    exact isOpen_empty

theorem estate_inside (r : Fin count) (w : ℝ × ℝ) (h : estate fixed.v r w) : interior w :=
  tri_inside _ _ _ ((estate_spec r w).mp h).2.1

theorem estate_ne (r : Fin count) (w : ℝ × ℝ) (h : estate fixed.v r w) : w.1 ≠ w.2 :=
  tri_ne _ _ _ ((estate_spec r w).mp h).2.1

end NTL157.Mirror

#print axioms NTL157.Mirror.tri_open
#print axioms NTL157.Mirror.tri_inside
#print axioms NTL157.Mirror.tri_ne
#print axioms NTL157.Mirror.estate_spec
#print axioms NTL157.Mirror.estate_open
#print axioms NTL157.Mirror.estate_inside
#print axioms NTL157.Mirror.estate_ne
