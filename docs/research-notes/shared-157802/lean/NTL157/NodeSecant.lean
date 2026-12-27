import NTL157.NodeBase

/-! A reciprocal with positive numerator lies below its endpoint secant.
The proof uses cross multiplication only. The zero numerator and a
vanishing denominator endpoint are handled separately by the tangent. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

variable {a b p x y u : ℝ}

theorem mix_ge {x' y' : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1) (hx : x ≤ x') (hy : y ≤ y') :
    mix u x y ≤ mix u x' y' :=
  add_le_add (mul_le_mul_of_nonneg_left hx (sub_nonneg.mpr hu'))
    (mul_le_mul_of_nonneg_left hy hu)

theorem mix_pos (ha : 0 ≤ a) (hb : 0 ≤ b) (hs : 0 < a+b) (hu : 0 < u) (hu' : u < 1) :
    0 < mix u a b := by
  have h := sub_pos.mpr hu'
  unfold mix
  rcases ha.eq_or_lt with he|he
  · have hb' : 0 < b := by linarith only [he,hs]
    exact add_pos_of_nonneg_of_pos (mul_nonneg h.le ha) (mul_pos hu hb')
  · exact add_pos_of_pos_of_nonneg (mul_pos h he) (mul_nonneg hu.le hb)

theorem secant_cross (ha : 0 < a) (hb : 0 < b) (hp : 0 ≤ p)
    (hx : p ≤ a*x) (hy : p ≤ b*y) : 2*p ≤ a*y+b*x := by
  apply le_of_mul_le_mul_left _ (mul_pos ha hb)
  calc
    a*b*(2*p) ≤ (a^2+b^2)*p := by
      linarith only [mul_nonneg (sq_nonneg (a-b)) hp]
    _ ≤ a^2*(b*y)+b^2*(a*x) := by
      rw [add_mul]
      exact add_le_add (mul_le_mul_of_nonneg_left hy (sq_nonneg a))
        (mul_le_mul_of_nonneg_left hx (sq_nonneg b))
    _ = _ := by ring

theorem secant (ha : 0 < a) (hb : 0 < b) (hp : 0 ≤ p)
    (hx : p ≤ a*x) (hy : p ≤ b*y) (hu : 0 ≤ u) (hu' : u ≤ 1) :
    p ≤ mix u a b * mix u x y := by
  have hc := secant_cross ha hb hp hx hy
  calc
    p = (1-u)^2*p + u^2*p + (1-u)*u*(2*p) := by ring
    _ ≤ (1-u)^2*(a*x) + u^2*(b*y) + (1-u)*u*(a*y+b*x) :=
      add_le_add (add_le_add (mul_le_mul_of_nonneg_left hx (sq_nonneg _))
        (mul_le_mul_of_nonneg_left hy (sq_nonneg _)))
        (mul_le_mul_of_nonneg_left hc (mul_nonneg (sub_nonneg.mpr hu') hu))
    _ = _ := by unfold mix; ring

end NTL157.Node

#print axioms NTL157.Node.mix_ge
#print axioms NTL157.Node.mix_pos
#print axioms NTL157.Node.secant_cross
#print axioms NTL157.Node.secant
