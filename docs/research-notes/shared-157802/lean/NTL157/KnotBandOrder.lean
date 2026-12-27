import NTL157.KnotBands
import NTL157.KnotClock

/-! For a late pivot one common S threshold covers both phases
when T and S agree on the early region. An early pivot sees only
predecessors in the first band, ordered by U. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open NoThreeLine Angle

variable (F : Fields) (i : Grid 160) (s : Bool) (j : Fin 4) (z : ℝ × ℝ) (a v : ℝ)

theorem late_precedes (h : bh (bandFaces (fieldKey F.T i s) j) z)
    (hs : evalKey (fieldKey F.T i s) z < cut 0 ↔ evalKey (fieldKey F.S i s) z < cut 0)
    (ha : a = 1) (hv : cut 0 ≤ v)
    (he : evalKey (phaseKey j) z < a ∨
      (evalKey (phaseKey j) z = a ∧ evalKey (clockKey F i s j) z ≤ v)) :
    evalKey (fieldKey F.S i s) z ≤ v := by
  by_cases hj : j.val = 0
  · exact (hs.mp ((band_early _ _ _ h).mp hj)).le.trans hv
  · simpa [stage_eval,ha,hj,clockKey] using he

theorem early_precedes (h : bh (bandFaces (fieldKey F.T i s) j) z)
    (ha : a = 0)
    (he : evalKey (phaseKey j) z < a ∨
      (evalKey (phaseKey j) z = a ∧ evalKey (clockKey F i s j) z ≤ v)) :
    j.val = 0 ∧ evalKey (fieldKey F.U i s) z ≤ v := by
  by_cases ht : evalKey (fieldKey F.T i s) z < cut 0
  · have hj := (band_early _ _ _ h).mpr ht
    exact ⟨hj,by simpa [stage_eval,ha,hj,clockKey] using he⟩
  · have hj := mt (band_early _ _ _ h).mp ht
    norm_num [stage_eval,ha,hj] at he

end NTL157.Knot

#print axioms NTL157.Knot.late_precedes
#print axioms NTL157.Knot.early_precedes
