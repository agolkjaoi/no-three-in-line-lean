import NTL157.FoldCost
import NTL157.AngleDirect

/-! The direct bin uses bilinear integration of both interpolated role
chords. Keep every ordered pair of pivot vertices as well as every
ordered pair of role indices to retain the mixed terms. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Angle Finset

abbrev Matrix3 := Fin 3 → Fin 3 → ℝ

def matrixValue (w : Wts) (Q : Matrix3) := ∑ i, ∑ j, w i*w j*Q i j

def directBill (v : Table.Role) (l r : ℝ) (B : Vectors) : Matrix3 :=
  fun a b => ∑ i, ∑ j, Table.coeff v i j * productCost l r
    ((B i a 0:ℝ)/ticks) ((B i a 1:ℝ)/ticks)
    ((B j b 0:ℝ)/ticks) ((B j b 1:ℝ)/ticks)

theorem matrix_sum {ι : Type} (s : Finset ι) (w : Wts) (Q : ι → Matrix3) :
    matrixValue w (fun a b => ∑ i ∈ s, Q i a b) = ∑ i ∈ s, matrixValue w (Q i) := by
  unfold matrixValue
  simp only [mul_sum]
  rw [sum_comm (s := s)]
  exact sum_congr rfl fun a _ => sum_comm

theorem matrix_scale (w : Wts) (p : ℝ) (Q : Matrix3) :
    matrixValue w (fun a b => p*Q a b) = p * matrixValue w Q := by
  simp only [matrixValue,mul_sum,mul_left_comm p]

theorem product_blend (l r : ℝ) (w x y u v : Wts) :
    productCost l r (blend w x) (blend w y) (blend w u) (blend w v) =
      matrixValue w (fun a b => productCost l r (x a) (y a) (u b) (v b)) := by
  have left (c d : ℝ) :
      productCost l r (blend w x) (blend w y) c d =
        ∑ a, w a * productCost l r (x a) (y a) c d := by
    simp only [productCost,blend,div_eq_mul_inv,sum_mul,mul_sum,← sum_add_distrib]
    exact sum_congr rfl fun a _ => by ring
  rw [left]
  refine sum_congr rfl fun a _ => ?_
  simp only [productCost,blend,div_eq_mul_inv,sum_mul,mul_sum,← sum_add_distrib]
  exact sum_congr rfl fun b _ => by ring

theorem direct_bill_eq (v : Table.Role) (l r : ℝ) (w : Wts) (B : Vectors) :
    matrixValue w (directBill v l r B) =
      ∑ i, ∑ j, Table.coeff v i j * productCost l r
        (blend w fun a => (B i a 0:ℝ)/ticks) (blend w fun a => (B i a 1:ℝ)/ticks)
        (blend w fun b => (B j b 0:ℝ)/ticks) (blend w fun b => (B j b 1:ℝ)/ticks) := by
  unfold directBill
  simp only [matrix_sum,matrix_scale,product_blend]

theorem direct_cost (v : Table.Role) (J : Table.Role → ℝ → ℝ) (l r : ℝ) (lt : l < r)
    (w : Wts) (B : Vectors) (hn : ∀ t, l < t → t < r → ∀ i, 0 ≤ J i t)
    (hJ : ∀ t, l < t → t < r → ∀ i, J i t ≤ fine w (unitAt l r t) (B i) / ticks) :
    Bins (roleEnergy v J) l r (matrixValue w (directBill v l r B)) := by
  let L (i : Table.Role) := blend w (fun a => (B i a 0:ℝ)/ticks)
  let R (i : Table.Role) := blend w (fun a => (B i a 1:ℝ)/ticks)
  let m (i : Table.Role) := (R i-L i)/(r-l)
  let d (i : Table.Role) := L i-m i*l
  have he (i : Table.Role) (t : ℝ) : mix (unitAt l r t) (L i) (R i) = d i+m i*t := by
    unfold mix unitAt d m
    ring
  have hl (i) : d i+m i*l = L i := by unfold d; ring
  have hr (i) : d i+m i*r = R i := by
    rw [← he]
    have h : r-l ≠ 0 := (sub_pos.mpr lt).ne'
    simp [mix,unitAt,div_self h]
  refine direct_bin v J d m lt hn ?_ ?_
  · intro t ht ht' i
    rw [← he]
    exact (hJ t ht ht' i).trans_eq (fine_eval _ _ _)
  · apply le_of_eq
    rw [direct_bill_eq]
    simp only [directCost,hl,hr,L,R]

end NTL157.Fold

#print axioms NTL157.Fold.matrix_sum
#print axioms NTL157.Fold.matrix_scale
#print axioms NTL157.Fold.product_blend
#print axioms NTL157.Fold.direct_bill_eq
#print axioms NTL157.Fold.direct_cost
