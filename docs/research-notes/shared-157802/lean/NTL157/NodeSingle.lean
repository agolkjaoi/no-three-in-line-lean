import NTL157.NodeStop

/-! The local alternatives for a cell handled by the face method.
The first two constructors accept a coalesced interval of any length. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

inductive Single (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (U : Moving) : Sheet → Prop
  | pair {L R τ : ℝ} {k m : ℕ} {X Y : Signed} (lo : Side D v c L R U τ (-1) X)
      (hi : Side D v c L R U τ 1 Y) (ht : 0 < τ) (h : Segment L R l r k m) :
      Single D v c l r U (cutSheet (joined X Y) k m τ)
  | skip {L R τ : ℝ} {k m : ℕ} {X Y : Signed} (lo : Side D v c L R U τ (-1) X)
      (hi : Side D v c L R U τ 1 Y) (ht : 0 < τ) (h : Segment L R l r k m)
      (hz : ∀ i e, joined X Y i e ≤ 0) :
      Single D v c l r U (fun _ _ => 0)
  | empty (h : ∀ w z, Fold.Pivot D v w z → U z = ∅) :
      Single D v c l r U (fun _ _ => 0)
  | parallel (f cap : AffineKey) (hw : Wall D v U f cap)
      (hl : gradient f c l = 0) (hr : gradient f c r = 0) (hn : ∀ i, slack D f cap i < 0) :
      Single D v c l r U (fun _ _ => 0)
  | cell (i : Grid 160) (hi : ∀ w z, Fold.Pivot D v w z → ∀ q ∈ U z, inCell i q.1 q.2) :
      Single D v c l r U (fun _ _ => 1/160)

variable {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {U : Moving} {E : Sheet}

theorem single_box (h : Single D v c l r U E) : Box D v c l r U E := by
  cases h with
  | pair lo hi ht hs => exact pair_cut lo hi ht hs
  | skip lo hi ht hs hz => exact pair_skip lo hi ht hs hz
  | empty h =>
    apply vacant
    intro w z hp t hl hr s
    rw [h w z hp]
    exact Set.notMem_empty _
  | parallel f cap hw hl hr hn => exact parallel_skip f cap hw hl hr hn
  | cell i hi => exact wide i hi

theorem one_segment (h : l < r) : Segment l r l r 0 1 := by
  exact ⟨by decide,⟨le_rfl,h,le_rfl⟩,by simp [mix,Fold.pos],by simp [mix,Fold.pos]⟩

theorem later_piece (p : Fin Knot.count) (he : rolePhase v < rolePhase (fixed.v.role p)) :
    Single D v c l r (fun z => fixed.zone z p) (fun _ _ => 0) :=
  Single.empty fun _ _ hp => zone_empty p he hp

end NTL157.Node

#print axioms NTL157.Node.single_box
#print axioms NTL157.Node.one_segment
#print axioms NTL157.Node.later_piece
