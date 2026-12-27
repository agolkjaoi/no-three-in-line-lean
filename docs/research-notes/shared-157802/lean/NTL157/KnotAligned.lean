import NTL157.KnotCornerTest
import NTL157.KnotAlign

/-! The encoded check implies the real corner alternative for every
cell, hence the shared threshold test on the two open triangles. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical


theorem corner_sound (F : Fields) (h : testCorners F = true) : Corners F := by
  intro i
  unfold testCorners at h
  have ht := allBelow_sound _ _ (allBelow_sound _ _ h _ i.1.isLt) _ i.2.isLt
  rcases Bool.or_eq_true_iff.mp ht with he|he
  · left
    intro dx dy hx hy
    have hh := allFour_sound _ _ _ he dx dy hx hy
    rw [sameTicks,beq_iff_eq] at hh
    exact congrArg (fun m : ℕ => (m:ℝ)-2^48) hh
  · right
    intro dx dy hx hy
    have hh := allFour_sound _ _ _ he dx dy hx hy
    simp only [bothHigh,Bool.and_eq_true_iff,decide_eq_true_eq] at hh
    exact ⟨high_tick _ _ _ hh.1,high_tick _ _ _ hh.2⟩

theorem actual_corners : Corners fields := corner_sound fields table_test

theorem actual_aligned : Aligned fields := align fields actual_corners

end NTL157.Knot

#print axioms NTL157.Knot.corner_sound
#print axioms NTL157.Knot.actual_corners
#print axioms NTL157.Knot.actual_aligned
