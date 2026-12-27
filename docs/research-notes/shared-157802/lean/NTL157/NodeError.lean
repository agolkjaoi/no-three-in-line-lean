import NTL157.NodeBase

/-! The bulk calculation bounds a numerator first and divides by the
varying slope. One nonnegative correction at both ends of each vertex row
suffices, even when a numerator is negative. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def corrected (V : Sheet) (er : Wts) : Sheet := fun a e => V a e + er a

theorem divide_row {k u x y a b er : ℝ} (hk : 0 < k) (hu : 0 ≤ u) (hu' : u ≤ 1)
    (hx : x ≤ k*a) (hy : y ≤ (k+1)*b) (he : 0 ≤ er) (hd : b-a ≤ 4*k*er) :
    mix u x y ≤ (k+u) * mix u (a+er) (b+er) := by
  have h₁ := sub_nonneg.mpr hu'
  have h₂ : 4*(u*(1-u)) ≤ 1 := by nlinarith only [sq_nonneg (1-2*u)]
  have h₃ : u*(1-u)*(b-a) ≤ (k+u)*er := by
    calc
      _ ≤ u*(1-u)*(4*k*er) := mul_le_mul_of_nonneg_left hd (mul_nonneg hu h₁)
      _ = 4*(u*(1-u))*(k*er) := by ring
      _ ≤ 1*(k*er) := mul_le_mul_of_nonneg_right h₂ (mul_nonneg hk.le he)
      _ ≤ (k+u)*er := by
        rw [one_mul]
        exact mul_le_mul_of_nonneg_right (le_add_of_nonneg_right hu) he
  calc
    _ ≤ mix u (k*a) ((k+1)*b) :=
      add_le_add (mul_le_mul_of_nonneg_left hx h₁) (mul_le_mul_of_nonneg_left hy hu)
    _ = (k+u)*mix u a b + u*(1-u)*(b-a) := by unfold mix; ring
    _ ≤ (k+u)*mix u a b + (k+u)*er := add_le_add le_rfl h₃
    _ = _ := by unfold mix; ring

theorem divide_surface (w : Wts) (hw : Simplex w) {k u : ℝ} (hk : 0 < k)
    (hu : 0 ≤ u) (hu' : u ≤ 1) (A V : Sheet) (er : Wts)
    (hx : ∀ i, A i 0 ≤ k*V i 0) (hy : ∀ i, A i 1 ≤ (k+1)*V i 1)
    (he : ∀ i, 0 ≤ er i) (hd : ∀ i, V i 1 - V i 0 ≤ 4*k*er i) :
    surface w u A / (k+u) ≤ surface w u (corrected V er) := by
  apply (div_le_iff₀ (add_pos_of_pos_of_nonneg hk hu)).mpr
  unfold surface blend corrected
  rw [sum_mul]
  refine sum_le_sum fun i _ => ?_
  rw [mul_assoc,mul_comm _ (k+u)]
  exact mul_le_mul_of_nonneg_left (divide_row hk hu hu' (hx i) (hy i) (he i) (hd i)) (hw.1 i)

/-- Natural subtraction turns a nonpositive difference into zero. -/
def roundError (k x y : ℕ) := Fold.up (y-x) (4*k)

theorem roundError_gap {k : ℕ} (hk : 0 < k) (x y : ℕ) :
    (y:ℝ) - x ≤ 4*(k:ℝ)*roundError k x y := by
  have hu : y-x ≤ 4*k*roundError k x y := by
    rw [mul_comm]
    exact up_mul_bound _ _ (by omega)
  have h : y ≤ 4*k*roundError k x y + x := by omega
  exact sub_le_iff_le_add.mpr (by exact_mod_cast h)

def correctedInt (k : ℕ) (V : Ends) : Sheet :=
  corrected (fun i e => (V i e : ℝ)) (fun i => (roundError k (V i 0) (V i 1) : ℝ))

theorem divide_integer (w : Wts) (hw : Simplex w) {k : ℕ} {u : ℝ} (hk : 0 < k)
    (hu : 0 ≤ u) (hu' : u ≤ 1) (A : Sheet) (V : Ends)
    (hx : ∀ i, A i 0 ≤ (k:ℝ)*V i 0) (hy : ∀ i, A i 1 ≤ ((k:ℝ)+1)*V i 1) :
    surface w u A / ((k:ℝ)+u) ≤ surface w u (correctedInt k V) :=
  divide_surface w hw (by exact_mod_cast hk : (0:ℝ) < k) hu hu' A
    (fun i e => (V i e : ℝ)) (fun i => (roundError k (V i 0) (V i 1) : ℝ))
    hx hy (fun _ => Nat.cast_nonneg _) (fun _ => roundError_gap hk _ _)

end NTL157.Node

#print axioms NTL157.Node.divide_row
#print axioms NTL157.Node.divide_surface
#print axioms NTL157.Node.roundError_gap
#print axioms NTL157.Node.divide_integer
