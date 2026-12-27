import NTL157.NodeTangent
import NTL157.NodeRound

/-! Link the signed integer row to the real interpolation. Each vertex may
use a different case. The denominator is shared by all three vertices. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

theorem evalnode_roof {p a b cap x y : ℤ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hs : 0 < a+b) (hc : 0 ≤ cap) (hpos : 0 < p → 0 < a ∧ 0 < b)
    (hxy : evalnode p a b cap = (x,y)) : Roof a b p x y := by
  obtain ⟨h₁,h₂⟩ := evalnode_spec ha hb hs hc hpos hxy
  rcases lt_or_ge 0 p with hp|hp
  · exact Roof.sec (by exact_mod_cast (hpos hp).1) (by exact_mod_cast (hpos hp).2)
      (by exact_mod_cast hp.le) (h₁ hp).1 (h₁ hp).2
  · obtain ⟨z,hz,ht,hx,hy⟩ := h₂ hp
    exact Roof.tan (z := (z:ℝ)) (by exact_mod_cast hz) ht hx hy

theorem roof_blend {a b u : ℝ} {p : Wts} {E : Sheet} {w : Wts}
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hs : 0 < a+b)
    (h : ∀ i, Roof a b (p i) (E i 0) (E i 1))
    (hw : Simplex w) (hu : 0 ≤ u) (hu' : u ≤ 1) :
    blend w p ≤ mix u a b * surface w u E := by
  unfold surface blend
  rw [mul_sum]
  refine sum_le_sum fun i _ => ?_
  rw [mul_left_comm]
  exact mul_le_mul_of_nonneg_left (roof_sound ha hb hs (h i) hu hu') (hw.1 i)

theorem strict_unit {l t r : ℝ} (hl : l < t) (hr : t < r) :
    0 < unitAt l r t ∧ unitAt l r t < 1 := by
  have h := sub_pos.mpr (hl.trans hr)
  exact ⟨div_pos (sub_pos.mpr hl) h,(div_lt_one h).mpr (sub_lt_sub_right hr _)⟩

theorem scale_blend (w p : Wts) (k : ℝ) :
    blend w (fun i => k*p i) = k*blend w p := by
  unfold blend
  rw [mul_sum]
  exact sum_congr rfl fun i _ => mul_left_comm _ _ _

end NTL157.Node

#print axioms NTL157.Node.evalnode_roof
#print axioms NTL157.Node.roof_blend
#print axioms NTL157.Node.strict_unit
#print axioms NTL157.Node.scale_blend
