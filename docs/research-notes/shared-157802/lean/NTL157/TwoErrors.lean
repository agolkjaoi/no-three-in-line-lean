import NTL157.Slope
import Mathlib.Algebra.Order.Chebyshev
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Positivity

/-!
Two errors per low direction, with a single rejection test.
No independence assumptions between roles, directions, or subsets.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.TwoErrors
open Finset
open scoped Classical

variable {I J R : Type} [Fintype J] [Fintype R]

theorem divide (S : Finset I) (f : I → ℝ) (d : ℝ) :
    (∑ i ∈ S, f i)/d = ∑ i ∈ S, f i/d := by
  simp only [div_eq_mul_inv, sum_mul]

theorem roles (f : R → J → ℝ) {d A : ℝ} (hd : 0 < d)
    (h : ∀ r, (∑ v, (f r v)^2)/d ≤ A) :
    (∑ v, (∑ r, f r v)^2)/d ≤ (Fintype.card R:ℝ)^2*A := by
  calc
    _ ≤ (∑ v, (Fintype.card R:ℝ)*∑ r, (f r v)^2)/d := by
      refine div_le_div_of_nonneg_right (sum_le_sum fun v _ => ?_) hd.le
      simpa only [card_univ] using
        (sq_sum_le_card_mul_sum_sq (s := univ) (f := fun r => f r v))
    _ = (Fintype.card R:ℝ) * ∑ r, (∑ v, (f r v)^2)/d := by
      rw [← mul_sum, sum_comm, ← divide, mul_div_assoc]
    _ ≤ (Fintype.card R:ℝ) * ∑ _r : R, A :=
      mul_le_mul_of_nonneg_left (sum_le_sum fun r _ => h r) (by positivity)
    _ = _ := by rw [sum_const, card_univ, nsmul_eq_mul, sq, mul_assoc]

/-- false denotes the earlier subset. true denotes the full segment
with the pivot omitted. -/
def energy (f : Bool → ℝ) := (f false)^2 + (f true)^2
def total (S : Finset I) (f : I → Bool → ℝ) := ∑ i ∈ S, energy (f i)
def bad (U : ℝ) (S : Finset I) (f : I → Bool → ℝ) := 1 < 4*U^2*total S f

theorem joint (f : Bool → J → ℝ) {d A : ℝ}
    (h : ∀ b, (∑ v, (f b v)^2)/d ≤ A) :
    (∑ v, energy (fun b => f b v))/d ≤ 2*A := by
  simp only [energy, sum_add_distrib, add_div, two_mul]
  exact add_le_add (h false) (h true)

theorem tail (S : Finset I) (g : J → I → Bool → ℝ) (U : ℝ) {d : ℝ} (hd : 0 < d) :
    (∑ v, if bad U S (g v) then (1:ℝ) else 0)/d ≤
      4*U^2 * (∑ i ∈ S, (∑ v, energy (g v i))/d) := by
  rw [← divide, sum_comm (s := S), ← mul_div_assoc, mul_sum]
  refine div_le_div_of_nonneg_right (sum_le_sum fun v _ => ?_) hd.le
  split
  · rename_i hv
    exact hv.le
  · exact mul_nonneg (by positivity) (sum_nonneg fun _ _ =>
      add_nonneg (sq_nonneg _) (sq_nonneg _))

theorem earlier {U : ℝ} (hU : 0 < U) {S : Finset I} {f : I → Bool → ℝ}
    (h : ¬bad U S f) : (∑ i ∈ S, (f i false)^2) ≤ 1/(4*U^2) := by
  apply le_trans (b := total S f)
  · exact sum_le_sum fun i _ => le_add_of_nonneg_right (sq_nonneg (f i true))
  · rw [le_div_iff₀ (by positivity), mul_comm]
    exact le_of_not_gt h

theorem full {U : ℝ} (hU : 0 < U) {S : Finset I} {f : I → Bool → ℝ}
    (h : ¬bad U S f) {i : I} (hi : i ∈ S) : f i true ≤ 1/(2*U) := by
  have hn : (f i true)^2 ≤ total S f := by
    refine (le_add_of_nonneg_left (sq_nonneg (f i false))).trans ?_
    exact single_le_sum (f := fun j => energy (f j)) (fun _ _ =>
      add_nonneg (sq_nonneg _) (sq_nonneg _)) hi
  have hh : 4*U^2 * total S f ≤ 1 := le_of_not_gt h
  have hs : (f i true * (2*U))^2 ≤ 1 := by
    rw [mul_pow, mul_comm]
    exact le_trans (mul_le_mul_of_nonneg_left hn (sq_nonneg _)) (by
      norm_num [mul_pow]; exact hh)
  rw [le_div_iff₀ (by positivity)]
  nlinarith [sq_nonneg (f i true * (2*U) - 1)]

end NTL157.TwoErrors

#print axioms NTL157.TwoErrors.roles
#print axioms NTL157.TwoErrors.joint
#print axioms NTL157.TwoErrors.tail
#print axioms NTL157.TwoErrors.earlier
#print axioms NTL157.TwoErrors.full
