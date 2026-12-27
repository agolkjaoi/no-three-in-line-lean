import NTL157.NodeSum
import NTL157.NodeError

/-! Bulk knots in one nonzero slope bin. Positive knots can be clipped
at every endpoint. For each negative knot, use either the whole affine
sheet or zero, with one decision shared by the triangle and bin. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def hingeCap (c : ℝ) (active : Bool) (E : Sheet) : Sheet :=
  if 0 ≤ c then fun i e => max 0 (E i e)
  else if active then E else fun _ _ => 0

theorem hinge_cap_le (w : Wts) (hw : Simplex w) {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1)
    (c : ℝ) (active : Bool) (E : Sheet) :
    c * max 0 (surface w u E) ≤ c * surface w u (hingeCap c active E) := by
  have hz : surface w u (fun _ _ => 0) = 0 := by simp [surface,blend,mix]
  unfold hingeCap
  split
  next hc =>
    apply mul_le_mul_of_nonneg_left _ hc
    apply max_le
    · exact hz.symm.trans_le (surface_mono w hw hu hu' (fun i e => le_max_left _ _))
    · exact surface_mono w hw hu hu' (fun i e => le_max_right _ _)
  next hc =>
    apply mul_le_mul_of_nonpos_left _ (le_of_not_ge hc)
    split
    · exact le_max_right _ _
    · exact hz.trans_le (le_max_left _ _)

variable {ι : Type} (S : Finset ι) (c : ι → ℝ) (active : ι → Bool) (E : ι → Sheet)

def hingeSum : Sheet := weightedSheet S c (fun j => hingeCap (c j) (active j) (E j))

theorem hinge_sum_le (w : Wts) (hw : Simplex w) {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1) :
    ∑ j ∈ S, c j * max 0 (surface w u (E j)) ≤ surface w u (hingeSum S c active E) := by
  rw [hingeSum,← weighted_surface]
  exact sum_le_sum fun j _ => hinge_cap_le w hw hu hu' (c j) (active j) (E j)

theorem hinge_divide (w : Wts) (hw : Simplex w) {k u : ℝ} (hk : 0 < k)
    (hu : 0 ≤ u) (hu' : u ≤ 1) (V : Sheet) (er : Wts)
    (hx : ∀ i, hingeSum S c active E i 0 ≤ k*V i 0)
    (hy : ∀ i, hingeSum S c active E i 1 ≤ (k+1)*V i 1)
    (he : ∀ i, 0 ≤ er i) (hd : ∀ i, V i 1 - V i 0 ≤ 4*k*er i) :
    (∑ j ∈ S, c j * max 0 (surface w u (E j))) / (k+u) ≤ surface w u (corrected V er) :=
  (div_le_div_of_nonneg_right (hinge_sum_le S c active E w hw hu hu') (add_nonneg hk.le hu)).trans
    (divide_surface w hw hk hu hu' _ V er hx hy he hd)

theorem hinge_integer (w : Wts) (hw : Simplex w) {k : ℕ} {u : ℝ} (hk : 0 < k)
    (hu : 0 ≤ u) (hu' : u ≤ 1) (V : Ends)
    (hx : ∀ i, hingeSum S c active E i 0 ≤ (k:ℝ)*V i 0)
    (hy : ∀ i, hingeSum S c active E i 1 ≤ ((k:ℝ)+1)*V i 1) :
    (∑ j ∈ S, c j * max 0 (surface w u (E j))) / ((k:ℝ)+u) ≤
      surface w u (correctedInt k V) :=
  (div_le_div_of_nonneg_right (hinge_sum_le S c active E w hw hu hu')
    (add_nonneg (Nat.cast_nonneg k) hu)).trans (divide_integer w hw hk hu hu' _ V hx hy)

end NTL157.Node

#print axioms NTL157.Node.hinge_cap_le
#print axioms NTL157.Node.hinge_sum_le
#print axioms NTL157.Node.hinge_divide
#print axioms NTL157.Node.hinge_integer
