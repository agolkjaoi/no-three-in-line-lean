import NTL157.NodeChart
import NTL157.NodeCorners
import NTL157.NodeSlope

/-! A corner supplies an affine function of the pivot for a fixed slope.
Its bilinear interpolation from six samples is exact before clipping. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def cornerKey (c : Chart) (t x y : ℝ) : AffineKey :=
  let s : ℝ := if c.2 then -1 else 1
  ⟨if c.1 then -t else s, if c.1 then s else -t, t*coordX c x y-coordY c x y⟩

theorem eval_corner (z : ℝ × ℝ) (c : Chart) (t x y : ℝ) :
    evalKey (cornerKey c t x y) z = knot z c t x y := by
  rcases c with ⟨b,s⟩
  cases b <;> norm_num [evalKey,cornerKey,coordX,coordY,knot] <;> ring

def atCorner (z : ℝ × ℝ) (c : Chart) (t : ℝ) (j : Corner) :=
  knot z c t ((j.1:ℝ)/160) ((j.2:ℝ)/160)

def sample (D : Shape) (c : Chart) (l r scale : ℝ) (j : Corner) : Sheet :=
  fun i e => scale * atCorner (D.vertex i) c (if e.val = 0 then l else r) j

theorem corner_blend (D : Shape) (c : Chart) (t : ℝ) (j : Corner)
    (w : Wts) (hw : Simplex w) :
    blend w (fun i => atCorner (D.vertex i) c t j) = atCorner (D.atW w) c t j := by
  unfold atCorner
  simp only [← eval_corner]
  exact (eval_atW D _ w hw.2).symm

theorem sample_exact {D : Shape} {z : ℝ × ℝ} {w : Wts} (hw : Simplex w) (he : D.atW w = z)
    (c : Chart) {l r t : ℝ} (hl : l < t) (hr : t < r) (a : ℝ) (j : Corner) :
    surface w (unitAt l r t) (sample D c l r a j) = a * atCorner z c t j := by
  rw [surface_mix]
  change mix _ (blend w (fun i => a*atCorner (D.vertex i) c l j))
    (blend w (fun i => a*atCorner (D.vertex i) c r j)) = _
  rw [scale_blend,scale_blend,corner_blend D c l j w hw,corner_blend D c r j w hw,he]
  have hd : r-l ≠ 0 := (sub_pos.mpr (hl.trans hr)).ne'
  unfold mix unitAt atCorner knot
  field_simp
  ring

end NTL157.Node

#print axioms NTL157.Node.eval_corner
#print axioms NTL157.Node.corner_blend
#print axioms NTL157.Node.sample_exact
