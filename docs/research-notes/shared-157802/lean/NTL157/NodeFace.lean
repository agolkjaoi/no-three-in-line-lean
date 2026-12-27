import NTL157.NodeBase

/-! A moving affine face along a chart ray. Its directional coefficient is
affine in the slope. Its slack at the pivot is affine in the barycentric
weights, including when the threshold itself is a clock on the pivot. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def gradient (f : AffineKey) (c : Chart) (t : ℝ) : ℝ :=
  f.X * (if c.2 then -1 else 1) * (if c.1 then 1 else t) + f.Y * (if c.1 then t else 1)

def slack (D : Shape) (f cap : AffineKey) : Wts :=
  fun i => evalKey cap (D.vertex i) - evalKey f (D.vertex i)

theorem gradient_eval (f : AffineKey) (z : ℝ × ℝ) (c : Chart) (t s : ℝ) :
    evalKey f (rayAt z c t s) = evalKey f z + gradient f c t * s := by
  simp only [evalKey,rayAt,gradient]
  ring

theorem slope_mix (f : AffineKey) (c : Chart) {l t r : ℝ} (hl : l < t) (hr : t < r) :
    mix (unitAt l r t) (gradient f c l) (gradient f c r) = gradient f c t := by
  have ha : mix (unitAt l r t) l r = t := by
    have h : r - l ≠ 0 := (sub_pos.mpr (hl.trans hr)).ne'
    unfold unitAt mix
    field_simp
    ring
  calc
    _ = gradient f c (mix (unitAt l r t) l r) := by
      rcases c with ⟨a,b⟩
      cases a <;> cases b <;> norm_num [mix,gradient] <;> ring
    _ = _ := by rw [ha]

theorem slack_eval {D : Shape} {w : Wts} {z : ℝ × ℝ} (hw : Simplex w) (hz : D.atW w = z)
    (f cap : AffineKey) :
    blend w (slack D f cap) = evalKey cap z - evalKey f z := by
  rw [← hz,eval_atW D cap w hw.2,eval_atW D f w hw.2]
  simp only [blend,slack,mul_sub,sum_sub_distrib]

theorem face_bound {D : Shape} {w : Wts} {z : ℝ × ℝ} (hw : Simplex w) (hz : D.atW w = z)
    (f cap : AffineKey) (c : Chart) {l t r : ℝ} (hl : l < t) (hr : t < r) (s : ℝ)
    (h : evalKey f (rayAt z c t s) ≤ evalKey cap z) :
    mix (unitAt l r t) (gradient f c l) (gradient f c r) * s ≤ blend w (slack D f cap) := by
  rw [slope_mix f c hl hr,slack_eval hw hz]
  rw [gradient_eval] at h
  exact le_sub_iff_add_le'.mpr h

end NTL157.Node

#print axioms NTL157.Node.gradient_eval
#print axioms NTL157.Node.slope_mix
#print axioms NTL157.Node.slack_eval
#print axioms NTL157.Node.face_bound
