import NTL157.MirrorShape

/-! Barycentric coordinates on both orientations of a source triangle.
All coordinates of the triangle are measured in the unit square. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

def three (a b c : ℝ) (i : Fin 3) := if i.val = 0 then a else if i.val = 1 then b else c

def baseShape (i : Grid 160) (s : Bool) : Shape :=
  let x := (i.1.val:ℝ)
  let y := (i.2.val:ℝ)
  ⟨three (x/160) ((if s then x else x+1)/160) ((x+1)/160),
   three (y/160) ((if s then y+1 else y)/160) ((y+1)/160)⟩

private theorem simple_three (a b c : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hc : 0 ≤ c) (h : a+b+c = 1) : Simplex (three a b c) := by
  constructor
  · intro i
    unfold three
    split
    · exact ha
    · split <;> assumption
  · rw [Fin.sum_univ_three]
    exact h

theorem base_has (i : Grid 160) (s : Bool) (z : ℝ × ℝ) (ht : holds (triFaces i s) z) :
    (baseShape i s).has z := by
  obtain ⟨hx,hx',hy,hy',hd⟩ := (tri_spec i s z).mp ht
  let u := 160*z.1-i.1.val
  let v := 160*z.2-i.2.val
  cases s with
  | false =>
    simp only [Bool.false_eq_true,if_false] at hd
    refine ⟨three (1-u) (u-v) v,simple_three _ _ _ (by unfold u; linarith only [hx'])
      (sub_nonneg.mpr hd.le) (sub_nonneg.mpr hy.le) (by ring),?_⟩
    apply Prod.ext <;> norm_num [Shape.atW,baseShape,blend_three,three,u,v] <;> ring
  | true =>
    simp only [if_true] at hd
    refine ⟨three (1-v) (v-u) u,simple_three _ _ _ (by unfold v; linarith only [hy'])
      (sub_nonneg.mpr hd.le) (sub_nonneg.mpr hx.le) (by ring),?_⟩
    apply Prod.ext <;> norm_num [Shape.atW,baseShape,blend_three,three,u,v] <;> ring

end NTL157.Mirror

#print axioms NTL157.Mirror.base_has
