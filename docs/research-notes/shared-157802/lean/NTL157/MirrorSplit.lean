import NTL157.MirrorShape
import Mathlib.Tactic.FinCases

/-! Midpoint subdivision with the same vertex order as the external
triangle tree. Closed barycentric simplices cover all boundaries. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Angle Finset

def coord3 (a b c : ℝ) (i : Fin 3) : ℝ :=
  if i.val = 0 then a else if i.val = 1 then b else c

def childCoord (p : Fin 3 → ℝ) (j : Fin 4) : Fin 3 → ℝ :=
  let a := p 0
  let b := p 1
  let c := p 2
  let d := (a+b)/2
  let e := (b+c)/2
  let f := (c+a)/2
  if j.val = 0 then coord3 a d f else
  if j.val = 1 then coord3 d b e else
  if j.val = 2 then coord3 f e c else coord3 d e f

def child (D : Shape) (j : Fin 4) : Shape := ⟨childCoord D.x j, childCoord D.y j⟩

/-- The candidate local coordinates are linear in the parent coordinates.
They always reconstruct the point. Their signs select a containing child. -/
def childWeights (w : Fin 3 → ℝ) (j : Fin 4) : Fin 3 → ℝ :=
  let a := w 0
  let b := w 1
  let c := w 2
  if j.val = 0 then coord3 (a-b-c) (2*b) (2*c) else
  if j.val = 1 then coord3 (2*a) (b-c-a) (2*c) else
  if j.val = 2 then coord3 (2*a) (2*b) (c-a-b) else
    coord3 (a+b-c) (b+c-a) (c+a-b)

theorem child_blend (p w : Fin 3 → ℝ) (j : Fin 4) :
    blend (childWeights w j) (childCoord p j) = blend w p := by
  rw [blend_three,blend_three]
  fin_cases j <;> norm_num [childWeights,childCoord,coord3] <;> ring

private theorem simplex3 {a b c : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c)
    (h : a+b+c = 1) : Simplex (coord3 a b c) := by
  constructor
  · intro i
    unfold coord3
    split
    · exact ha
    · split
      · exact hb
      · exact hc
  · rw [Fin.sum_univ_three]
    exact h

theorem child_simplex (w : Fin 3 → ℝ) (hw : Simplex w) :
    ∃ j, Simplex (childWeights w j) := by
  have hs : w 0 + w 1 + w 2 = 1 := by
    have he := hw.2
    rw [Fin.sum_univ_three] at he
    exact he
  have h0 := hw.1 0
  have h1 := hw.1 1
  have h2 := hw.1 2
  by_cases ha : 1 ≤ 2*w 0
  · refine ⟨0,?_⟩
    change Simplex (coord3 (w 0-w 1-w 2) (2*w 1) (2*w 2))
    apply simplex3 <;> linarith
  by_cases hb : 1 ≤ 2*w 1
  · refine ⟨1,?_⟩
    change Simplex (coord3 (2*w 0) (w 1-w 2-w 0) (2*w 2))
    apply simplex3 <;> linarith
  by_cases hc : 1 ≤ 2*w 2
  · refine ⟨2,?_⟩
    change Simplex (coord3 (2*w 0) (2*w 1) (w 2-w 0-w 1))
    apply simplex3 <;> linarith
  refine ⟨3,?_⟩
  change Simplex (coord3 (w 0+w 1-w 2) (w 1+w 2-w 0) (w 2+w 0-w 1))
  apply simplex3 <;> linarith

theorem split_cover (D : Shape) (z : ℝ × ℝ) (h : D.has z) :
    ∃ j, (child D j).has z := by
  obtain ⟨w,hw,rfl⟩ := h
  obtain ⟨j,hj⟩ := child_simplex w hw
  exact ⟨j,childWeights w j,hj,Prod.ext (child_blend D.x w j) (child_blend D.y w j)⟩

end NTL157.Mirror

#print axioms NTL157.Mirror.child_blend
#print axioms NTL157.Mirror.child_simplex
#print axioms NTL157.Mirror.split_cover
