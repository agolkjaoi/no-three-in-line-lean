import NTL157.NodeBase

/-! A supported point cannot belong to two closed base triangles.
The piece of the fixed plan containing it has strict edges. This lets
us select its clock on every descendant of a base triangle. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def WithinRoot (D : Shape) (i : Grid 160) (s : Bool) : Prop :=
  ∀ z, D.has z → (baseShape i s).has z

theorem within_base (i : Grid 160) (s : Bool) : WithinRoot (baseShape i s) i s :=
  fun _ h => h

theorem within_child {D : Shape} {i : Grid 160} {s : Bool} (h : WithinRoot D i s) (j : Fin 4) :
    WithinRoot (child D j) i s := by
  rintro z ⟨w,hw,rfl⟩
  refine h _ ⟨_,lift_simplex w hw _ (child_row_simplex j),lift_point _ _ _ _ ?_⟩
  intro a
  exact Prod.ext (child_row_blend D.x j a) (child_row_blend D.y j a)

theorem closed_base {i : Grid 160} {s : Bool} {z : ℝ × ℝ} (h : (baseShape i s).has z) :
    (i.1.val:ℝ) ≤ 160*z.1 ∧ 160*z.1 ≤ (i.1.val:ℝ)+1 ∧
    (i.2.val:ℝ) ≤ 160*z.2 ∧ 160*z.2 ≤ (i.2.val:ℝ)+1 ∧
    (if s then 160*z.1-i.1.val ≤ 160*z.2-i.2.val
     else 160*z.2-i.2.val ≤ 160*z.1-i.1.val) := by
  obtain ⟨w,⟨hw,hs⟩,rfl⟩ := h
  rw [Fin.sum_univ_three] at hs
  have h0 : w 0 = 1-w 1-w 2 := by linarith only [hs]
  have hsum : w 1+w 2 ≤ 1 := by linarith only [hs,hw 0]
  cases s <;> norm_num [Shape.atW,baseShape,blend_three,three,h0] <;>
    (repeat' apply And.intro) <;> linarith only [hsum,hw 1,hw 2]

private theorem match_index {i j : Fin 160} {x : ℝ}
    (hi : (i.val:ℝ) ≤ x) (hi' : x ≤ (i.val:ℝ)+1)
    (hj : (j.val:ℝ) < x) (hj' : x < (j.val:ℝ)+1) : i = j := by
  have h₁ : i.val < j.val + 1 := by exact_mod_cast hi.trans_lt hj'
  have h₂ : j.val < i.val + 1 := by exact_mod_cast hj.trans_le hi'
  exact Fin.ext (by omega)

theorem closed_match {i j : Grid 160} {s t : Bool} {z : ℝ × ℝ}
    (hi : (baseShape i s).has z) (hj : holds (triFaces j t) z) : i = j ∧ s = t := by
  obtain ⟨hx,hx',hy,hy',hd⟩ := closed_base hi
  obtain ⟨hxj,hxj',hyj,hyj',hdj⟩ := (tri_spec j t z).mp hj
  have he : i = j := Prod.ext (match_index hx hx' hxj hxj') (match_index hy hy' hyj hyj')
  subst j
  refine ⟨rfl,?_⟩
  cases s <;> cases t <;> simp at hd hdj ⊢ <;> linarith only [hd,hdj]

end NTL157.Node

#print axioms NTL157.Node.within_base
#print axioms NTL157.Node.within_child
#print axioms NTL157.Node.closed_base
#print axioms NTL157.Node.closed_match
