import NTL157.ScaleAggregate
import NTL157.ShiftBatch

/-! Subtract the long-range kernel sum before estimating the remainder.
On a bad phase a unit payment covers the entire pivot. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset
open scoped Classical

def clipped (δ x : ℝ) := min 1 (max 0 (1+x/δ))

theorem clipped_pay {δ x F : ℝ} (hd : 0 < δ) (hf : 0 ≤ F) (hx : x + δ ≤ F) :
    clipped δ x ≤ F/δ := by
  apply (min_le_right _ _).trans
  apply max_le (div_nonneg hf hd.le)
  rw [← div_self hd.ne',← add_div]
  exact div_le_div_of_nonneg_right (by linarith only [hx]) hd.le

namespace Batch
variable (b : Batch) {M V : ℕ} [Fact M.Prime]

def difference (z : ℤ) (θ : ZMod M) (R G : ℝ) :=
  (R - b.cost z θ) - (G - b.budget)

theorem pointwise (h : b.Checks M V) {δ : ℝ} (hd : 0 < δ)
    (z : ℤ) (θ : ZMod M) (R G : ℝ) :
    (if G < R then (1:ℝ) else 0) ≤
      clipped δ (b.difference z θ R G) + b.fee z θ := by
  have hp := b.fee_nn z θ
  have hc : 0 ≤ clipped δ (b.difference z θ R G) :=
    le_min zero_le_one (le_max_left _ _)
  split
  · rename_i hr
    rcases b.comparison h z θ with ok|bad
    · have hx : 0 ≤ b.difference z θ R G := by
        unfold difference
        linarith only [ok,hr]
      apply le_add_of_le_of_nonneg _ hp
      exact le_min le_rfl (le_trans (le_add_of_nonneg_right (div_nonneg hx hd.le)) (le_max_right _ _))
    · exact le_add_of_nonneg_of_le hc bad
  · exact add_nonneg hc hp

end Batch

end NTL157.Shift

#print axioms NTL157.Shift.clipped_pay
#print axioms NTL157.Shift.Batch.pointwise
