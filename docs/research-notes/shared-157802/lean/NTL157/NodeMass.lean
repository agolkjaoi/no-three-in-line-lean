import NTL157.NodeSample
import NTL157.NodeCells

/-! Signed corner loads after cancellation. The factor t multiplies the
weighted radial spans. The right side uses the four exact chart signs. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def polarity (c : Chart) : ℝ := if c.2 then -1 else 1

def coeffs (S : Finset (Grid 160)) (c : Chart) (j : Corner) :=
  polarity c * load S actual.g j

def mass (S : Finset (Grid 160)) (z : ℝ × ℝ) (c : Chart) (t : ℝ) :=
  ∑ i ∈ S, actual.g i * spanLength z c (pixel i) t

theorem rect_corners (z : ℝ × ℝ) (c : Chart) (t : ℝ) (i : Grid 160) :
    rect z c t i = polarity c * corners i (fun j => max 0 (atCorner z c t j)) := by
  simp only [rect,polarity,corners,atCorner,Nat.cast_add,Nat.cast_one]

theorem mass_le (S : Finset (Grid 160)) (z : ℝ × ℝ) (c : Chart) {t : ℝ} (ht : 0 < t) :
    t * mass S z c t ≤ ∑ j ∈ keys S, coeffs S c j * max 0 (atCorner z c t j) := by
  calc
    _ ≤ ∑ i ∈ S, actual.g i * rect z c t i := by
      rw [mass,mul_sum]
      refine sum_le_sum fun i _ => ?_
      rw [mul_left_comm]
      exact mul_le_mul_of_nonneg_left
        (rect_bound z c ht i (pixel i) (fun _ h => h)) (actual.nonneg i)
    _ = polarity c * ∑ i ∈ S, actual.g i *
        corners i (fun j => max 0 (atCorner z c t j)) := by
      rw [mul_sum]
      exact sum_congr rfl fun i _ => by rw [rect_corners,mul_left_comm]
    _ = _ := by rw [by_corner,mul_sum]; simp only [coeffs,mul_assoc]

theorem scaled_clip (x : ℝ) {a : ℝ} (ha : 0 < a) :
    a * max 0 x = max 0 (a*x) := by
  rcases le_total 0 x with h|h
  · rw [max_eq_right h,max_eq_right (mul_nonneg ha.le h)]
  · rw [max_eq_left h,max_eq_left (mul_nonpos_of_nonneg_of_nonpos ha.le h),mul_zero]

theorem mass_scaled (S : Finset (Grid 160)) {D : Shape} {z : ℝ × ℝ} {w : Wts}
    (hw : Simplex w) (he : D.atW w = z) (c : Chart) {l r t a : ℝ}
    (hl : l < t) (hr : t < r) (ht : 0 < t) (ha : 0 < a) :
    a * (t * mass S z c t) ≤ ∑ j ∈ keys S, coeffs S c j *
      max 0 (surface w (unitAt l r t) (sample D c l r a j)) := by
  apply (mul_le_mul_of_nonneg_left (mass_le S z c ht) ha.le).trans_eq
  rw [mul_sum]
  refine sum_congr rfl fun j _ => ?_
  rw [mul_left_comm,scaled_clip _ ha,sample_exact hw he c hl hr]

end NTL157.Node

#print axioms NTL157.Node.rect_corners
#print axioms NTL157.Node.mass_le
#print axioms NTL157.Node.scaled_clip
#print axioms NTL157.Node.mass_scaled
