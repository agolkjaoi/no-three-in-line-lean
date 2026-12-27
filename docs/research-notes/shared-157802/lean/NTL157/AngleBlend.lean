import NTL157.AngleTriangle
import NTL157.AngleDual

/-! To combine shared bins with direct quadratic bins it is enough to
charge the vertex costs linearly. The inequality is the nonnegative
quadratic remainder at the barycentric mean of the two endpoints. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

variable {w : Fin 3 → ℝ} {l r : ℝ}

theorem square_blend (hw : ∀ i, 0 ≤ w i) (hs : ∑ i, w i = 1)
    (hl : l ≤ r) (a b : Fin 3 → ℝ) :
    squareCost l r (blend w a) (blend w b) ≤
      blend w (fun i => squareCost l r (a i) (b i)) := by
  let A := blend w a
  let B := blend w b
  let X := (r-l)*(2*A+B)/3
  let Y := (r-l)*(A+2*B)/3
  have rem (i : Fin 3) :
      squareCost l r A B + X*(a i-A) + Y*(b i-B) ≤ squareCost l r (a i) (b i) := by
    have hn : 0 ≤ (a i-A)^2 + (b i-B)^2 + (a i-A+(b i-B))^2 := by positivity
    have h := mul_nonneg (sub_nonneg.mpr hl) hn
    unfold squareCost X Y
    linarith only [h]
  have hz (f : Fin 3 → ℝ) : ∑ i, w i*(f i-blend w f) = 0 := by
    simp only [mul_sub,sum_sub_distrib,← sum_mul,hs,one_mul,blend,sub_self]
  have h := sum_le_sum (s := univ) fun i _ => mul_le_mul_of_nonneg_left (rem i) (hw i)
  simp only [mul_add,mul_left_comm (w _) X,mul_left_comm (w _) Y,sum_add_distrib,
    ← mul_sum,← sum_mul,hs,one_mul,A,B,hz,mul_zero,add_zero] at h
  exact h

theorem linear_as_pair (hs : ∑ i, w i = 1) (q : Fin 3 → ℝ) :
    blend w q = ∑ i, ∑ j, w i*w j*q i := by
  simp only [← sum_mul,← mul_sum,hs,mul_one,blend]

end NTL157.Angle

#print axioms NTL157.Angle.square_blend
#print axioms NTL157.Angle.linear_as_pair
