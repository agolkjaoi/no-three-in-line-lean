import NTL157.NodeMass
import NTL157.NodeHingeSum

/-! The bulk pass only needs six finite comparisons per angular bin and
a set of whole pixels. The scaling factor d may include density ticks. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def body (S : Finset (Grid 160)) (D : Shape) (c : Chart) (l r scale : ℝ)
    (active : Corner → Bool) : Sheet :=
  hingeSum (keys S) (coeffs S c) active (sample D c l r scale)

structure Step (l r n : ℝ) (k : ℕ) : Prop where
  nonzero : 0 < k
  resolution : 0 < n
  left : n*l = k
  right : n*r = (k:ℝ)+1

variable {l r t n d : ℝ} {k : ℕ}

theorem Step.unit (h : Step l r n k) (hl : l < t) (hr : t < r) :
    (k:ℝ) + unitAt l r t = n*t := by
  have hd := (sub_pos.mpr (hl.trans hr)).ne'
  have he : n*(r-l) = 1 := by rw [mul_sub,h.right,h.left]; ring
  have hu : unitAt l r t = n*(t-l) := by
    apply (div_eq_iff hd).mpr
    calc
      t-l = n*(r-l)*(t-l) := by rw [he,one_mul]
      _ = _ := by ring
  rw [hu,mul_sub,h.left]
  ring

theorem bulk_bin (S : Finset (Grid 160)) {D : Shape} {w : Wts} {z : ℝ × ℝ}
    (hw : Simplex w) (he : D.atW w = z) (c : Chart)
    (h : Step l r n k) (hd : 0 < d) (active : Corner → Bool) (V : Ends)
    (hx : ∀ i, body S D c l r (n*d) active i 0 ≤ (k:ℝ) * V i 0)
    (hy : ∀ i, body S D c l r (n*d) active i 1 ≤ ((k:ℝ)+1) * V i 1)
    (hl : l < t) (hr : t < r) :
    mass S z c t ≤ surface w (unitAt l r t) (bulkSheet k V d) := by
  obtain ⟨hu,hu'⟩ := unit_range hl hr
  have hk : 0 < (k:ℝ) := by exact_mod_cast h.nonzero
  have hp := add_pos_of_pos_of_nonneg hk hu
  have ht : 0 < t := by
    have ha : 0 < n*t := (h.unit hl hr) ▸ hp
    exact pos_of_mul_pos_right ha h.resolution.le
  rw [bulk_surface]
  apply (le_div_iff₀ hd).mpr
  refine le_trans ?_ (hinge_integer (keys S) (coeffs S c) active
    (sample D c l r (n*d)) w hw h.nonzero hu hu' V hx hy)
  apply (le_div_iff₀ hp).mpr
  rw [h.unit hl hr]
  refine le_trans (le_of_eq ?_) (mass_scaled S hw he c hl hr ht (mul_pos h.resolution hd))
  ring

end NTL157.Node

#print axioms NTL157.Node.Step.unit
#print axioms NTL157.Node.bulk_bin
