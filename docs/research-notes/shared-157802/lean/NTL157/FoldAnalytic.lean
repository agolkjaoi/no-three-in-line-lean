import NTL157.FoldGeometry
import NTL157.FoldReduce

/-! Soundness at a pivot from geometric chord enclosures alone. A common
total may be used with all the roles or with a near-axis strip bound. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

def Strip (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (a : ℕ) : Prop :=
  ∀ w z, Pivot D v w z → ∀ t, l < t → t < r → shared z c t ≤ (a:ℝ)/ticks

variable {A D : Shape} {G : Rows} {g k m : ℕ} {w : Wts} {v : Table.Role} {z : ℝ × ℝ}
    {L R l r : ℝ} {c : Chart} {B : Vectors} {U : Ends}

theorem assembled_bin (hp : Pivot D v w z) (hlift : Lift A D G g)
    (hs : Segment L R l r k m) (ha : Roles A v c L R B) (hu : Total D v c l r U) :
    Bins (roleEnergy v (fixed.J actual z c)) l r
      (blend w (bill l r (measured v B G g m k U))) := by
  refine fine_cost hs.sub.2.1 w hp.simple _ ?_
  intro t hl hr
  obtain ⟨hx,hy⟩ := unit_range hl hr
  exact measure_bound v B G g m k hlift.positive hs.step U w hp.simple _ t _ hx hy
    (fun i => fixed.J_nn actual z c i t) (pull_roles hlift hs ha hp t hl hr)
    ((shared_le z hp.inside hp.supported c t).trans (hu w z hp t hl hr))

theorem capped_bin (hp : Pivot D v w z) (lt : l < r) {a : ℕ} (hc : Strip D v c l r a) :
    Bins (roleEnergy v (fixed.J actual z c)) l r ((r-l)*((a:ℝ)/ticks)^2) := by
  exact band_bin v _ lt (fun t _ _ i => fixed.J_nn actual z c i t)
    (fun t hl hr => (shared_le z hp.inside hp.supported c t).trans (hc w z hp t hl hr))

end NTL157.Fold

#print axioms NTL157.Fold.assembled_bin
#print axioms NTL157.Fold.capped_bin
