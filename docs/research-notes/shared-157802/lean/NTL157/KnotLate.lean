import NTL157.KnotTotal

/-! Recover the correct outer envelope from the role of a supported pivot.
In particular, no independent bound on the late pivot time is required. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

theorem first_iff (i : Grid 160) (s : Bool) (j : Fin 4) :
    (classOf i s j).val < 18 ↔ j.val = 0 := by
  by_cases hj : j.val = 0
  · simp only [classOf,iff_true_intro hj,iff_true]
    exact lt_of_le_of_lt (List.length_filter_le _ _) (by decide)
  · simp only [classOf,if_neg hj]
    omega

theorem pivot (a : Density) (F : Fields) (hf : Aligned F) (z : ℝ × ℝ)
    (hz : interior z) (hr : ∃ r, estate (schedule a F).v r z) :
    ((schedule a F).role z).val < 18 ∧ (schedule a F).phase z = 0 ∨
    18 ≤ ((schedule a F).role z).val ∧ (schedule a F).phase z = 1 ∧
      cut 0 ≤ (schedule a F).value z := by
  obtain ⟨r,hr⟩ := hr
  let p := orderPieces.symm r
  obtain ⟨_,ht,hb⟩ := (in_piece a F r z).mp hr
  have hc : (schedule a F).role z = classOf p.1 p.2.1 p.2.2 :=
    (schedule a F).roles z hz r hr
  have hs : (schedule a F).phase z = evalKey (phaseKey p.2.2) z :=
    ((schedule a F).stages z hz r hr).symm
  rw [hc,hs,stage_eval]
  by_cases hj : p.2.2.val = 0
  · exact Or.inl ⟨(first_iff _ _ _).mpr hj,if_pos hj⟩
  refine Or.inr ⟨le_of_not_gt (mt (first_iff _ _ _).mp hj),if_neg hj,?_⟩
  have hv : (schedule a F).value z = evalKey (clockKey F p.1 p.2.1 p.2.2) z :=
    ((schedule a F).times z hz r hr).symm
  rw [hv,clockKey,if_neg hj]
  exact le_of_not_gt (mt (hf _ _ _ ht).mpr (mt (band_early _ _ _ hb).mpr hj))

variable (z : ℝ × ℝ) (hz : interior z) (hr : ∃ r, estate fixed.v r z)
include hz hr

theorem actual_late (h : 18 ≤ (fixed.role z).val) (c : Chart) (t : ℝ) :
    (∑ r, fixed.J actual z c r t) ≤
      total actual (fun i s => largeZone fields i s (fixed.value z)) z c t := by
  rcases pivot actual fields actual_aligned z hz hr with h'|⟨_,ha,hv⟩
  · exact (not_lt.mpr h h'.1).elim
  · exact large_total actual fields z c t actual_aligned ha hv

theorem actual_early (h : (fixed.role z).val < 18) (c : Chart) (t : ℝ) :
    (∑ r, fixed.J actual z c r t) ≤
      total actual (fun i s => smallZone fields i s (fixed.value z)) z c t := by
  rcases pivot actual fields actual_aligned z hz hr with ⟨_,ha⟩|h'
  · exact small_total actual fields z c t ha
  · exact (not_lt.mpr h'.1 h).elim

end NTL157.Knot

#print axioms NTL157.Knot.first_iff
#print axioms NTL157.Knot.pivot
#print axioms NTL157.Knot.actual_late
#print axioms NTL157.Knot.actual_early
