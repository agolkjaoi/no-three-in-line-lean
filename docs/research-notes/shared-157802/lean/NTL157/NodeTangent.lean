import NTL157.NodeSecant

/-! A nonpositive numerator uses a midpoint tangent, raised independently
at both ends. The product proof survives a pole at either endpoint. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

variable {a b p x y z u : ℝ}

theorem paired_product (a b u : ℝ) :
    4*mix u a b * mix u b a ≤ (a+b)^2 := by
  have he : mix u a b + mix u b a = a+b := by unfold mix; ring
  rw [← he]
  linarith only [sq_nonneg (mix u a b - mix u b a)]

theorem tangent (ha : 0 ≤ a) (hb : 0 ≤ b) (hs : 0 < a+b)
    (hz : z ≤ 0) (hp : 2*p ≤ (a+b)*z)
    (hx : 2*z*b ≤ (a+b)*x) (hy : 2*z*a ≤ (a+b)*y)
    (hu : 0 ≤ u) (hu' : u ≤ 1) :
    p ≤ mix u a b * mix u x y := by
  have he : 2*z*mix u b a ≤ (a+b)*mix u x y := by
    calc
      _ = mix u (2*z*b) (2*z*a) := by unfold mix; ring
      _ ≤ mix u ((a+b)*x) ((a+b)*y) := mix_ge hu hu' hx hy
      _ = _ := by unfold mix; ring
  have hd : 0 ≤ mix u a b :=
    add_nonneg (mul_nonneg (sub_nonneg.mpr hu') ha) (mul_nonneg hu hb)
  apply le_of_mul_le_mul_left _ (show 0 < 2*(a+b) by positivity)
  calc
    2*(a+b)*p = (a+b)*(2*p) := by ring
    _ ≤ (a+b)*((a+b)*z) := mul_le_mul_of_nonneg_left hp hs.le
    _ = (a+b)^2*z := by ring
    _ ≤ 4*mix u a b * mix u b a*z :=
      mul_le_mul_of_nonpos_right (paired_product a b u) hz
    _ = 2*mix u a b*(2*z*mix u b a) := by ring
    _ ≤ 2*mix u a b*((a+b)*mix u x y) :=
      mul_le_mul_of_nonneg_left he (by positivity)
    _ = _ := by ring

inductive Roof (a b p x y : ℝ) : Prop
  | sec (ha : 0 < a) (hb : 0 < b) (hp : 0 ≤ p) (hx : p ≤ a*x) (hy : p ≤ b*y)
  | tan {z : ℝ} (hz : z ≤ 0) (hp : 2*p ≤ (a+b)*z)
      (hx : 2*z*b ≤ (a+b)*x) (hy : 2*z*a ≤ (a+b)*y)
  | flat (he : a = b) (hx : p ≤ a*x) (hy : p ≤ b*y)

theorem roof_sound (ha : 0 ≤ a) (hb : 0 ≤ b) (hs : 0 < a+b) (h : Roof a b p x y)
    (hu : 0 ≤ u) (hu' : u ≤ 1) :
    p ≤ mix u a b * mix u x y := by
  cases h with
  | sec h₁ h₂ h₃ h₄ h₅ => exact secant h₁ h₂ h₃ h₄ h₅ hu hu'
  | tan hz hp hx hy => exact tangent ha hb hs hz hp hx hy hu hu'
  | flat he hx hy =>
    subst b
    calc
      p = mix u p p := by unfold mix; ring
      _ ≤ mix u (a*x) (a*y) := mix_ge hu hu' hx hy
      _ = _ := by unfold mix; ring

end NTL157.Node

#print axioms NTL157.Node.paired_product
#print axioms NTL157.Node.tangent
#print axioms NTL157.Node.roof_sound
