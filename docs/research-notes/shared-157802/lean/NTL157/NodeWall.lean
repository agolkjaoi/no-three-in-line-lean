import NTL157.NodeClock
import NTL157.NodeAggregate

/-! Valid walls of an individual predecessor region and of the shared
envelope. Static faces include strict ones by weakening the comparison.
The moving clock is used only within a phase for the individual pass. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def Wall (D : Shape) (v : Table.Role) (region : ℝ × ℝ → Set (ℝ × ℝ)) (f cap : AffineKey) : Prop :=
  ∀ w z, Fold.Pivot D v w z → ∀ q ∈ region z, evalKey f q ≤ evalKey cap z

def constCap (x : ℝ) : AffineKey := ⟨0,0,x⟩

theorem const_eval (x : ℝ) (z : ℝ × ℝ) : evalKey (constCap x) z = x := by
  simp [constCap,evalKey]

variable {D : Shape} {v : Table.Role} {i : Grid 160} {s : Bool}

theorem zone_face (p : Fin Knot.count) (f : Face) (hf : f ∈ fixed.v.sides p) :
    Wall D v (fun z => fixed.zone z p) f.key (constCap f.bound) := by
  intro w z hp x hx
  rw [const_eval]
  exact (hx.2.2.1 f hf).elim le_of_lt fun h => h.1.le

theorem zone_time (h : WithinRoot D i s) (p : Fin Knot.count)
    (he : rolePhase (fixed.v.role p) = rolePhase v) :
    Wall D v (fun z => fixed.zone z p) (fixed.v.value p) (rootClock i s v) := by
  intro w z hp x hx
  rw [← pivot_clock h hp]
  have hs := hx.2.2.2
  rw [source_phase,pivot_phase hp,he] at hs
  exact hs.elim (fun h' => (lt_irrefl _ h').elim) fun h' =>
    h'.2.elim le_of_lt fun e => e.1.le

theorem zone_empty (p : Fin Knot.count) (he : rolePhase v < rolePhase (fixed.v.role p))
    {w : Wts} {z : ℝ × ℝ} (hp : Fold.Pivot D v w z) : fixed.zone z p = ∅ := by
  apply Set.eq_empty_of_forall_notMem
  intro x hx
  have hs := hx.2.2.2
  rw [source_phase,pivot_phase hp] at hs
  exact (not_le.mpr he) (hs.elim le_of_lt fun h' => h'.1.le)

theorem shared_face (q : Tri) (f : Face) (hf : f ∈ triFaces q.1 q.2) :
    Wall D v (sharedZone v q) f.key (constCap f.bound) := by
  intro w z hp x hx
  rw [const_eval]
  have ht : holds (triFaces q.1 q.2) x := by
    unfold sharedZone at hx
    split at hx <;> exact hx.2.2.1
  exact (ht f hf).elim le_of_lt fun h => h.1.le

theorem shared_time (h : WithinRoot D i s) (q : Tri) :
    Wall D v (sharedZone v q) (rootClock q.1 q.2 v) (rootClock i s v) := by
  intro w z hp x hx
  rw [← pivot_clock h hp]
  unfold sharedZone at hx
  unfold rootClock
  split at hx
  · rw [if_pos ‹v.val < 18›]
    exact hx.2.2.2.2
  · rw [if_neg ‹¬ v.val < 18›]
    exact hx.2.2.2

end NTL157.Node

#print axioms NTL157.Node.const_eval
#print axioms NTL157.Node.zone_face
#print axioms NTL157.Node.zone_time
#print axioms NTL157.Node.zone_empty
#print axioms NTL157.Node.shared_face
#print axioms NTL157.Node.shared_time
