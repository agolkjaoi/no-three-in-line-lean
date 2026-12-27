import NTL157.NodeRect

/-! Move the four chart directions to a line of positive slope. A reflection
of the transverse coordinate exchanges its two boundary heights. Only
one chart reverses the radial parameter, accounted for before taking the
supremum of the lengths. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def coordX (c : Chart) (x y : ℝ) := if c.1 then x else y
def coordY (c : Chart) (x y : ℝ) := (if c.2 then -1 else 1) * (if c.1 then y else x)

def knot (z : ℝ × ℝ) (c : Chart) (t x y : ℝ) :=
  coordY c z.1 z.2 - coordY c x y + t * (coordX c x y - coordX c z.1 z.2)

def rect (z : ℝ × ℝ) (c : Chart) (t : ℝ) (i : Grid 160) : ℝ :=
  let x := (i.1.val:ℝ)/160
  let X := ((i.1.val:ℝ)+1)/160
  let y := (i.2.val:ℝ)/160
  let Y := ((i.2.val:ℝ)+1)/160
  (if c.2 then -1 else 1) *
    (max 0 (knot z c t X y) + max 0 (knot z c t x Y) -
     max 0 (knot z c t x y) - max 0 (knot z c t X Y))

def lowerX (c : Chart) (i : Grid 160) :=
  coordX c ((i.1.val:ℝ)/160) ((i.2.val:ℝ)/160)
def upperX (c : Chart) (i : Grid 160) :=
  coordX c (((i.1.val:ℝ)+1)/160) (((i.2.val:ℝ)+1)/160)
def lowerY (c : Chart) (i : Grid 160) :=
  if c.2 then coordY c (((i.1.val:ℝ)+1)/160) (((i.2.val:ℝ)+1)/160)
  else coordY c ((i.1.val:ℝ)/160) ((i.2.val:ℝ)/160)
def upperY (c : Chart) (i : Grid 160) :=
  if c.2 then coordY c ((i.1.val:ℝ)/160) ((i.2.val:ℝ)/160)
  else coordY c (((i.1.val:ℝ)+1)/160) (((i.2.val:ℝ)+1)/160)

theorem rect_ribbon (z : ℝ × ℝ) (c : Chart) (t : ℝ) (i : Grid 160) :
    rect z c t i =
      ribbon (coordX c z.1 z.2) (coordY c z.1 z.2) t
        (lowerX c i) (upperX c i) (lowerY c i) (upperY c i) := by
  rw [ribbon_hinges]
  rcases c with ⟨a,b⟩
  cases a <;> cases b <;>
    norm_num [rect,knot,lowerX,upperX,lowerY,upperY,coordX,coordY] <;> ring

theorem rect_nn (z : ℝ × ℝ) (c : Chart) {t : ℝ} (ht : 0 ≤ t) (i : Grid 160) :
    0 ≤ rect z c t i := by
  rw [rect_ribbon]
  apply ribbon_nn ht
  · rcases c with ⟨a,b⟩
    cases a <;> norm_num [lowerX,upperX,coordX] <;> linarith
  · rcases c with ⟨a,b⟩
    cases a <;> cases b <;> norm_num [lowerY,upperY,coordY] <;> linarith

theorem rect_ray (z : ℝ × ℝ) (c : Chart) (t s : ℝ) (i : Grid 160)
    (h : inCell i (rayAt z c t s).1 (rayAt z c t s).2) :
    inRibbon (coordX c z.1 z.2) (coordY c z.1 z.2) t
      (lowerX c i) (upperX c i) (lowerY c i) (upperY c i)
      (if c.1 && c.2 then -s else s) := by
  rcases c with ⟨a,b⟩
  cases a <;> cases b <;>
    norm_num [rayAt,inCell,inRibbon,lowerX,upperX,lowerY,upperY,coordX,coordY] at h ⊢ <;>
    (repeat' apply And.intro) <;> linarith only [h]

theorem rect_bound (z : ℝ × ℝ) (c : Chart) {t : ℝ} (ht : 0 < t) (i : Grid 160)
    (P : Set (ℝ × ℝ)) (h : ∀ q ∈ P, inCell i q.1 q.2) :
    t * spanLength z c P t ≤ rect z c t i := by
  apply (le_div_iff₀' ht).mp
  refine spanLength_le z c t (div_nonneg (rect_nn z c ht.le i) ht.le) ?_
  intro u v hu hv
  apply (le_div_iff₀' ht).mpr
  rw [rect_ribbon]
  have a := rect_ray z c t u i (h _ hu)
  have b := rect_ray z c t v i (h _ hv)
  split_ifs at a b
  · have hb := ribbon_bound ht.le b a
    rw [neg_sub_neg] at hb
    exact hb
  · exact ribbon_bound ht.le a b

end NTL157.Node

#print axioms NTL157.Node.rect_ribbon
#print axioms NTL157.Node.rect_nn
#print axioms NTL157.Node.rect_ray
#print axioms NTL157.Node.rect_bound
