import NTL157.AngleBins

/-! Quadratic Bernstein bounds over a triangular pivot cell. The three
diagonal and three unordered off-diagonal tests control the whole cell.
The scalar coefficients may have either sign. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Finset

def blend (w a : Fin 3 → ℝ) : ℝ := ∑ i, w i * a i

variable {w : Fin 3 → ℝ} {B : ℝ}

theorem triangle_bound (hw : ∀ i, 0 ≤ w i) (hs : ∑ i, w i = 1)
    (Q : Fin 3 → Fin 3 → ℝ) (h : ∀ i j, Q i j + Q j i ≤ 2*B) :
    ∑ i, ∑ j, w i * w j * Q i j ≤ B := by
  have ht : (∑ i, ∑ j, w i * w j * Q j i) = ∑ i, ∑ j, w i * w j * Q i j := by
    rw [sum_comm]
    refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
    rw [mul_comm (w j)]
  have hh : (∑ i, ∑ j, w i * w j * (Q i j + Q j i)) ≤ 2*B := by
    calc
      _ ≤ ∑ i, ∑ j, w i * w j * (2*B) := by
        exact sum_le_sum fun i _ => sum_le_sum fun j _ =>
          mul_le_mul_of_nonneg_left (h i j) (mul_nonneg (hw i) (hw j))
      _ = _ := by simp only [← sum_mul, ← mul_sum, hs, mul_one, one_mul]
  simp only [mul_add, sum_add_distrib] at hh
  rw [ht] at hh
  linarith only [hh]

theorem triangle_six (hw : ∀ i, 0 ≤ w i) (hs : ∑ i, w i = 1)
    (Q : Fin 3 → Fin 3 → ℝ) (h : ∀ i j, i ≤ j → Q i j + Q j i ≤ 2*B) :
    ∑ i, ∑ j, w i * w j * Q i j ≤ B := by
  apply triangle_bound hw hs Q
  intro i j
  rcases le_total i j with hle|hle
  · exact h i j hle
  · rw [add_comm]
    exact h j i hle

variable {ι : Type*} (T : Finset ι) (L : ι → ℝ) (a b : ι → Fin 3 → ℝ)

theorem blend_expand (w : Fin 3 → ℝ) :
    (∑ k ∈ T, L k * blend w (a k) * blend w (b k)) =
      ∑ i, ∑ j, w i * w j * (∑ k ∈ T, L k * (a k i * b k j)) := by
  conv_rhs => rw [sum_comm]
  simp only [blend,mul_sum,sum_mul]
  rw [sum_comm (s := T)]
  refine sum_congr rfl fun i _ => ?_
  rw [sum_comm (s := T)]
  refine sum_congr rfl fun j _ => sum_congr rfl fun k _ => ?_
  ring

theorem bernstein_six (hw : ∀ i, 0 ≤ w i) (hs : ∑ i, w i = 1)
    (h : ∀ i j, i ≤ j → ∑ k ∈ T, L k * (a k i * b k j + a k j * b k i) ≤ 2*B) :
    ∑ k ∈ T, L k * blend w (a k) * blend w (b k) ≤ B := by
  rw [blend_expand T L a b w]
  apply triangle_six hw hs (fun i j => ∑ k ∈ T, L k * (a k i * b k j))
  intro i j hij
  simpa only [mul_add, sum_add_distrib] using h i j hij

theorem bernstein_sum (hw : ∀ i, 0 ≤ w i) (hs : ∑ i, w i = 1)
    (h : ∀ i j, ∑ k ∈ T, L k * (a k i * b k j + a k j * b k i) ≤ 2*B) :
    ∑ k ∈ T, L k * blend w (a k) * blend w (b k) ≤ B :=
  bernstein_six T L a b hw hs (fun i j _ => h i j)

end NTL157.Angle

#print axioms NTL157.Angle.triangle_bound
#print axioms NTL157.Angle.triangle_six
#print axioms NTL157.Angle.blend_expand
#print axioms NTL157.Angle.bernstein_six
#print axioms NTL157.Angle.bernstein_sum
