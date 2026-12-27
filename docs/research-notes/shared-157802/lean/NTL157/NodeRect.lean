import NTL157.NodeBase

/-! The change of a clipped height across a rectangle is the sum of four
signed positive parts. For a line of positive slope it bounds the change
of height between any two members of any subset of the rectangle. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def rise (a b y : ℝ) := max 0 (y-a) - max 0 (y-b)

theorem rise_clamp {a b : ℝ} (h : a ≤ b) (y : ℝ) :
    rise a b y = min (b-a) (max 0 (y-a)) := by
  unfold rise
  rcases le_total y b with hy|hy
  · rw [max_eq_left (sub_nonpos.mpr hy),sub_zero]
    exact (min_eq_right (max_le (sub_nonneg.mpr h) (sub_le_sub_right hy a))).symm
  · rw [max_eq_right (sub_nonneg.mpr (h.trans hy)),max_eq_right (sub_nonneg.mpr hy)]
    rw [min_eq_left (by linarith only [hy] : b-a ≤ y-a)]
    ring

theorem rise_mono {a b u v : ℝ} (h : a ≤ b) (huv : u ≤ v) : rise a b u ≤ rise a b v := by
  rw [rise_clamp h,rise_clamp h]
  exact min_le_min le_rfl (max_le_max le_rfl (sub_le_sub_right huv a))

theorem rise_inside {a b y : ℝ} (h : a ≤ y ∧ y ≤ b) : rise a b y = y-a := by
  rw [rise,max_eq_right (sub_nonneg.mpr h.1),max_eq_left (sub_nonpos.mpr h.2),sub_zero]

def ribbon (x y t l r a b : ℝ) :=
  rise a b (y+t*(r-x)) - rise a b (y+t*(l-x))

theorem ribbon_hinges (x y t l r a b : ℝ) :
    ribbon x y t l r a b =
      max 0 (y-a+t*(r-x)) + max 0 (y-b+t*(l-x)) -
      max 0 (y-a+t*(l-x)) - max 0 (y-b+t*(r-x)) := by
  have he (q w : ℝ) : y+t*(q-x)-w = y-w+t*(q-x) := by ring
  simp only [ribbon,rise,he]
  ring

theorem ribbon_nn {x y t l r a b : ℝ} (ht : 0 ≤ t) (hlr : l ≤ r) (hab : a ≤ b) :
    0 ≤ ribbon x y t l r a b :=
  sub_nonneg.mpr (rise_mono hab (add_le_add_right
    (mul_le_mul_of_nonneg_left (sub_le_sub_right hlr x) ht) _))

def inRibbon (x y t l r a b s : ℝ) :=
  (l ≤ x+s ∧ x+s ≤ r) ∧ (a ≤ y+t*s ∧ y+t*s ≤ b)

theorem ribbon_bound {x y t l r a b u v : ℝ} (ht : 0 ≤ t)
    (hu : inRibbon x y t l r a b u) (hv : inRibbon x y t l r a b v) :
    t*(v-u) ≤ ribbon x y t l r a b := by
  have hab := hu.2.1.trans hu.2.2
  have hlo : l-x ≤ u := by linarith only [hu.1.1]
  have hhi : v ≤ r-x := by linarith only [hv.1.2]
  calc
    t*(v-u) = rise a b (y+t*v) - rise a b (y+t*u) := by
      rw [rise_inside hv.2,rise_inside hu.2]
      ring
    _ ≤ _ := sub_le_sub
      (rise_mono hab (add_le_add_right (mul_le_mul_of_nonneg_left hhi ht) _))
      (rise_mono hab (add_le_add_right (mul_le_mul_of_nonneg_left hlo ht) _))

end NTL157.Node

#print axioms NTL157.Node.rise_clamp
#print axioms NTL157.Node.rise_mono
#print axioms NTL157.Node.rise_inside
#print axioms NTL157.Node.ribbon_hinges
#print axioms NTL157.Node.ribbon_nn
#print axioms NTL157.Node.ribbon_bound
