import NTL157.KnotLate
import NTL157.AngleBand

/-! Shared-price and total-only bins for the fixed design. In both cases
the total test uses a single span per triangle independently of role. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

def shared (z : ℝ × ℝ) (c : Chart) (t : ℝ) : ℝ :=
  if (fixed.role z).val < 18 then
    total actual (fun i s => smallZone fields i s (fixed.value z)) z c t
  else total actual (fun i s => largeZone fields i s (fixed.value z)) z c t

variable (z : ℝ × ℝ) (hz : interior z) (hr : ∃ r, estate fixed.v r z)
    (c : Chart) {l r a b : ℝ}
include hz hr

theorem shared_le (t : ℝ) : (∑ i, fixed.J actual z c i t) ≤ shared z c t := by
  unfold shared
  split
  · exact actual_early z hz hr ‹_› c t
  · exact actual_late z hz hr (le_of_not_gt ‹_›) c t

theorem shared_total_bin (lt : l < r)
    (h : ∀ t, l < t → t < r → shared z c t ≤ a+b*t) :
    Bins (roleEnergy (fixed.role z) (fixed.J actual z c)) l r
      (squareCost l r (a+b*l) (a+b*r)) :=
  total_bin _ _ lt (fun t _ _ i => fixed.J_nn actual z c i t)
    (fun t hl ht => (shared_le z hz hr c t).trans (h t hl ht))

theorem shared_price_bin (q : Prices (fixed.role z)) (U : ℝ → ℝ) (V : Table.Role → ℝ → ℝ)
    (lt : l < r)
    (hzero : ∀ t, l < t → t < r → ∀ i ∉ q.E, fixed.J actual z c i t = 0)
    (htotal : ∀ t, l < t → t < r → shared z c t ≤ U t)
    (hchord : ∀ t, l < t → t < r → ∀ i ∈ q.E, fixed.J actual z c i t ≤ V i t)
    (haff : ∀ t, l < t → t < r → q.quote (U t) (fun i => V i t) ≤ a+b*t) :
    Bins (roleEnergy (fixed.role z) (fixed.J actual z c)) l r
      (squareCost l r (a+b*l) (a+b*r)) :=
  q.bin _ U V lt (fun t _ _ i _ => fixed.J_nn actual z c i t) hzero
    (fun t hl ht => (shared_le z hz hr c t).trans (htotal t hl ht)) hchord haff

end NTL157.Knot

#print axioms NTL157.Knot.shared_le
#print axioms NTL157.Knot.shared_total_bin
#print axioms NTL157.Knot.shared_price_bin
