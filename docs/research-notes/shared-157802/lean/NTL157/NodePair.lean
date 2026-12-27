import NTL157.NodeCut
import NTL157.NodeSide

/-! Two sides bound the difference of arbitrary radial parameters.
The resulting chord estimate includes empty or half-open intervals. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

variable {D : Shape} {v : Table.Role} {c : Chart} {U : Moving} {τ L R l r t : ℝ}
    {X Y : Signed} {w : Wts} {z : ℝ × ℝ} {k m : ℕ}

theorem pair_bound (S : Side D v c L R U τ (-1) X) (T : Side D v c L R U τ 1 Y)
    (ht : 0 < τ) (hp : Fold.Pivot D v w z) (hl : L < t) (hr : t < R)
    (a b : ℝ) (ha : rayAt z c t a ∈ U z) (hb : rayAt z c t b ∈ U z) :
    b-a ≤ surface w (unitAt L R t) (unscale (joined X Y) τ) := by
  have hx := side_bound S ht (by norm_num) hp hl hr a ha
  have hy := side_bound T ht (by norm_num) hp hl hr b hb
  rw [← surface_joined]
  exact le_trans (le_of_eq (by ring : b-a = -1*a+1*b)) (add_le_add hx hy)

theorem pair_cut (S : Side D v c L R U τ (-1) X) (T : Side D v c L R U τ 1 Y)
    (ht : 0 < τ) (seg : Segment L R l r k m) :
    Box D v c l r U (cutSheet (joined X Y) k m τ) := by
  intro w z hp t hl hr
  obtain ⟨hu,hu'⟩ := unit_range hl hr
  refine spanLength_le z c t (cut_nonneg _ _ _ ht hp.simple hu hu') ?_
  intro a b ha hb
  have hd := pair_bound S T ht hp (seg.sub.1.trans_lt hl) (hr.trans_le seg.sub.2.2) a b ha hb
  rw [unit_sub seg] at hd
  exact hd.trans (cut_majorant _ seg.step ht hp.simple hu hu')

theorem pair_skip (S : Side D v c L R U τ (-1) X) (T : Side D v c L R U τ 1 Y)
    (ht : 0 < τ) (seg : Segment L R l r k m) (h : ∀ i e, joined X Y i e ≤ 0) :
    Box D v c l r U (fun _ _ => 0) := by
  have he : cutSheet (joined X Y) k m τ = fun _ _ => 0 := by
    funext i e
    have he' : k+e.val ≤ m := by have := seg.step; omega
    rw [cutSheet,clip_skip (h i 0) (h i 1) he' (by have := seg.step; omega)]
    simp
  rw [← he]
  exact pair_cut S T ht seg

end NTL157.Node

#print axioms NTL157.Node.pair_bound
#print axioms NTL157.Node.pair_cut
#print axioms NTL157.Node.pair_skip
