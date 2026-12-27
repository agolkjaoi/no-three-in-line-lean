import NTL157.Covered
import NTL157.LowPlan

/-!
D3 to D6. Count alarms on exactly the passing samples of the actual
plan. The split into low and high failures is pointwise.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane.Plan
open Finset NoThreeLine LowRole
open scoped Classical

variable {n L M q : ℕ} [NeZero L] [Fact M.Prime] {E I : Type} [Fintype E]
    (p : Plan n L E (ZMod M) I) (x : Grid n) (rest : I → Finset (Grid n))
    {C W U Y Z ε : ℝ} {height : I → ℕ}

/-- Events not already charged by the low test. -/
def remainder (U : ℝ) (u : ZMod L) (e : E) (V : Four.Point M) :=
  let o := ((p.site x).atPivot p.lift).symm (u,e,V)
  p.alarm x o ∧ ¬p.lowFailure x rest U o

def lineCost (q : ℕ) (C W Y Z U : ℝ) :=
  LowRole.constant q C W / U + Four.constant Y Z / U

theorem incident (layout : Layout p.site p.lift n q C (W*U^112))
    (lines : p.LowLines x rest U height)
    (hs : n < M) (herr : 8*n^2 ≤ M) (hc : 0 < C)
    (hw : 0 ≤ W) (hy : 0 ≤ Y) (hz : 0 ≤ Z)
    (hu : 3 ≤ U) (size : U^128 = (n:ℝ)) (u : ZMod L)
    (high : Four.Covered n M U Y Z (p.remainder x rest U u)) :
    (∑ r : E × Four.Point M, if (p.spec x).low (u,r) then (1:ℝ) else 0) ≤
      (Fintype.card (E × Four.Point M):ℝ) * lineCost q C W Y Z U := by
  rw [lineCost, mul_add]
  apply le_trans _ (add_le_add (p.low_outer x rest layout lines hs herr hc hw hu size u)
    (Four.covered_sum high herr hu size hy hz))
  rw [← sum_add_distrib]
  refine sum_le_sum fun r _ => ?_
  simp only [spec, remainder]
  split_ifs <;> first | norm_num; done | tauto

/-- The line field of Plan.Bounds, obtained without a frequency premise. -/
theorem line_of_cover (layout : Layout p.site p.lift n q C (W*U^112))
    (lines : p.LowLines x rest U height)
    (hs : n < M) (herr : 8*n^2 ≤ M) (hc : 0 < C)
    (hw : 0 ≤ W) (hy : 0 ≤ Y) (hz : 0 ≤ Z)
    (hu : 3 ≤ U) (size : U^128 = (n:ℝ))
    (high : ∀ u ∈ (p.site x).window, Four.Covered n M U Y Z (p.remainder x rest U u))
    (limit : lineCost q C W Y Z U ≤ ε/6) :
    (p.spec x).rare (p.spec x).low ε := by
  unfold Local.rare
  apply le_trans (b := ∑ _u ∈ (p.site x).window,
    (Fintype.card (E × Four.Point M):ℝ) * (ε/6))
  · refine sum_le_sum fun u hu' => ?_
    exact (p.incident x rest layout lines hs herr hc hw hy hz hu size u (high u hu')).trans
      (mul_le_mul_of_nonneg_left limit (Nat.cast_nonneg _))
  · rw [sum_const, nsmul_eq_mul, ← mul_assoc]
    exact le_rfl

end NTL157.Plane.Plan

#print axioms NTL157.Plane.Plan.incident
#print axioms NTL157.Plane.Plan.line_of_cover
