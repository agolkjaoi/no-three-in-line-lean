import NTL157.NodeRoot
import NTL157.NodeFace

/-! Choose the pivot time by the root orientation and role. Inside the
root a valid moving clock uses the same affine key on every descendant. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def rootClock (i : Grid 160) (s : Bool) (v : Table.Role) : AffineKey :=
  fieldKey (if v.val < 18 then fields.U else fields.S) i s

def rolePhase (v : Table.Role) : ℝ := if v.val < 18 then 0 else 1

variable {D : Shape} {v : Table.Role} {w : Wts} {z : ℝ × ℝ} {i : Grid 160} {s : Bool}

theorem pivot_clock (h : WithinRoot D i s) (hp : Fold.Pivot D v w z) :
    fixed.value z = evalKey (rootClock i s v) z := by
  obtain ⟨p,he⟩ := hp.supported
  let q := orderPieces.symm p
  have ht : holds (triFaces q.1 q.2.1) z := ((estate_spec p z).mp he).2.1
  have hm := closed_match (h z ⟨w,hp.simple,hp.point⟩) ht
  have hv : v = classOf q.1 q.2.1 q.2.2 :=
    hp.role.symm.trans (fixed.roles z hp.inside p he)
  have ha : fixed.value z = evalKey (clockKey fields q.1 q.2.1 q.2.2) z :=
    (fixed.times z hp.inside p he).symm
  simp only [ha,rootClock,hm.1,hm.2,hv,first_iff,clockKey]

theorem pivot_phase (hp : Fold.Pivot D v w z) : fixed.phase z = rolePhase v := by
  have he : fixed.phase z = 0 ∧ v.val < 18 ∨ fixed.phase z = 1 ∧ 18 ≤ v.val := by
    rcases Knot.pivot actual fields actual_aligned z hp.inside hp.supported with h|h
    · exact Or.inl ⟨h.2,hp.role ▸ h.1⟩
    · exact Or.inr ⟨h.2.1,hp.role ▸ h.1⟩
  rcases he with ⟨h,hv⟩|⟨h,hv⟩
  · exact h.trans (if_pos hv).symm
  · exact h.trans (if_neg (not_lt.mpr hv)).symm

theorem source_phase (p : Fin Knot.count) (x : ℝ × ℝ) :
    evalKey (fixed.v.phase p) x = rolePhase (fixed.v.role p) := by
  let q := orderPieces.symm p
  change evalKey (phaseKey q.2.2) x = rolePhase (classOf q.1 q.2.1 q.2.2)
  simp only [stage_eval,rolePhase,first_iff]

end NTL157.Node

#print axioms NTL157.Node.pivot_clock
#print axioms NTL157.Node.pivot_phase
#print axioms NTL157.Node.source_phase
