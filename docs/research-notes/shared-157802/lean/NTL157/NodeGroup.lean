import NTL157.NodeSum

/-! Split a span sum into individually bounded pieces and one aggregate.
The latter may exploit cancellation before forming an upper sheet. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

theorem surface_add (w : Wts) (u : ℝ) (A B : Sheet) :
    surface w u (fun a e => A a e + B a e) = surface w u A + surface w u B := by
  unfold surface blend
  rw [← sum_add_distrib]
  refine sum_congr rfl fun i _ => ?_
  unfold mix
  ring

variable {ι : Type} [DecidableEq ι]

def GroupBound (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ)
    (I S : Finset ι) (g : ι → ℝ) (R : ι → ℝ × ℝ → Set (ℝ × ℝ)) (P : Sheet) : Prop :=
  ∀ w z, Fold.Pivot D v w z → ∀ t, l < t → t < r →
    ∑ j ∈ I.filter (fun j => j ∉ S), g j * spanLength z c (R j z) t ≤
      surface w (unitAt l r t) P

variable {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {B : Ends}

theorem mixed_boxes (I S : Finset ι) (g : ι → ℝ) (E : ι → Sheet)
    (R : ι → ℝ × ℝ → Set (ℝ × ℝ)) (P : Sheet) (hg : ∀ j, 0 ≤ g j)
    (h : ∀ j ∈ S, 0 < g j → Box D v c l r (R j) (E j))
    (hb : GroupBound D v c l r I S g R P)
    (he : ∀ a e, weightedSheet (I.filter fun j => j ∈ S) g E a e + P a e ≤
      (B a e : ℝ) / Fold.ticks)
    (w : Wts) (z : ℝ × ℝ) (hp : Fold.Pivot D v w z) (t : ℝ) (hl : l < t) (hr : t < r) :
    ∑ j ∈ I, g j * spanLength z c (R j z) t ≤ fine w (unitAt l r t) B / Fold.ticks := by
  obtain ⟨hu,hu'⟩ := unit_range hl hr
  let A := weightedSheet (I.filter fun j => j ∈ S) g E
  refine le_trans ?_ (surface_ticks w hp.simple hu hu' (A := fun a e => A a e + P a e) he)
  rw [surface_add,← sum_filter_add_sum_filter_not I (fun j => j ∈ S)]
  refine add_le_add ?_ (hb w z hp t hl hr)
  dsimp only [A]
  rw [← weighted_surface]
  refine sum_le_sum fun j hj => ?_
  rcases (hg j).eq_or_lt with hz|hz
  · rw [← hz,zero_mul,zero_mul]
  · exact mul_le_mul_of_nonneg_left (h j (mem_filter.mp hj).2 hz w z hp t hl hr) hz.le

end NTL157.Node

#print axioms NTL157.Node.surface_add
#print axioms NTL157.Node.mixed_boxes
