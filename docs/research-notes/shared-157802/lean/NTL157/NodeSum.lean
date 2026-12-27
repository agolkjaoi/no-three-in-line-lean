import NTL157.NodeBase

/-! A finite nonnegative sum of chord spans admits a single sheet.
A zero coefficient never requires an enclosure. Round only after the sum. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

variable {ι : Type} (S : Finset ι) (g : ι → ℝ) (E : ι → Sheet)

def weightedSheet : Sheet := fun a e => ∑ j ∈ S, g j * E j a e

theorem weighted_surface (w : Wts) (u : ℝ) :
    ∑ j ∈ S, g j * surface w u (E j) = surface w u (weightedSheet S g E) := by
  unfold surface blend weightedSheet
  simp only [mul_sum]
  rw [sum_comm]
  refine sum_congr rfl fun a _ => ?_
  simp only [mix,mul_sum,mul_add,← sum_add_distrib]
  exact sum_congr rfl fun j _ => by ring

theorem surface_ticks (w : Wts) (hw : Simplex w) {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1)
    {A : Sheet} {B : Ends} (h : ∀ a e, A a e ≤ (B a e : ℝ)/Fold.ticks) :
    surface w u A ≤ fine w u B / Fold.ticks := by
  refine (surface_mono w hw hu hu' (B := fun a e => (B a e : ℝ)/Fold.ticks) h).trans_eq ?_
  rw [surface_mix,fine_eval]

variable {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {B : Ends}

theorem weighted_boxes (R : ι → ℝ × ℝ → Set (ℝ × ℝ)) (hg : ∀ j, 0 ≤ g j)
    (hb : ∀ j ∈ S, 0 < g j → Box D v c l r (R j) (E j))
    (he : ∀ a e, weightedSheet S g E a e ≤ (B a e : ℝ)/Fold.ticks)
    (w : Wts) (z : ℝ × ℝ) (hp : Fold.Pivot D v w z) (t : ℝ) (hl : l < t) (hr : t < r) :
    ∑ j ∈ S, g j * spanLength z c (R j z) t ≤ fine w (unitAt l r t) B / Fold.ticks := by
  obtain ⟨hu,hu'⟩ := unit_range hl hr
  refine le_trans ?_ (surface_ticks w hp.simple hu hu' he)
  rw [← weighted_surface]
  refine sum_le_sum fun j hj => ?_
  rcases (hg j).eq_or_lt with hz|hz
  · rw [← hz,zero_mul,zero_mul]
  · exact mul_le_mul_of_nonneg_left (hb j hj hz w z hp t hl hr) hz.le

end NTL157.Node

#print axioms NTL157.Node.weighted_surface
#print axioms NTL157.Node.surface_ticks
#print axioms NTL157.Node.weighted_boxes
