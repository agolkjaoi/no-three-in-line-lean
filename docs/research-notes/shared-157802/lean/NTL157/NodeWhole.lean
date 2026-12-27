import NTL157.NodeBulk
import NTL157.NodeSingle

/-! A whole-pixel group admits either signed corner compression or
an individual bound per pixel. The latter also works adjacent to an axis. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

inductive Whole (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (S : Finset (Grid 160)) :
    Sheet → Prop
  | corners {n d : ℝ} {k : ℕ} (h : Step l r n k) (hd : 0 < d)
      (active : Corner → Bool) (V : Ends)
      (hx : ∀ i, body S D c l r (n*d) active i 0 ≤ (k:ℝ)*V i 0)
      (hy : ∀ i, body S D c l r (n*d) active i 1 ≤ ((k:ℝ)+1)*V i 1) :
      Whole D v c l r S (bulkSheet k V d)
  | near {E : Grid 160 → Sheet} (h : ∀ i ∈ S, 0 < actual.g i →
      Single D v c l r (fun _ => pixel i) (E i)) :
      Whole D v c l r S (weightedSheet S actual.g E)

variable {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {S : Finset (Grid 160)}
    {P : Sheet}

theorem whole_bound (h : Whole D v c l r S P)
    (w : Wts) (z : ℝ × ℝ) (hp : Fold.Pivot D v w z) (t : ℝ) (hl : l < t) (hr : t < r) :
    mass S z c t ≤ surface w (unitAt l r t) P := by
  cases h with
  | corners hs hd a V hx hy => exact bulk_bin S hp.simple hp.point c hs hd a V hx hy hl hr
  | near hh =>
    rw [← weighted_surface]
    unfold mass
    refine sum_le_sum fun i hi => ?_
    rcases (actual.nonneg i).eq_or_lt with hz|hz
    · rw [← hz,zero_mul,zero_mul]
    · exact mul_le_mul_of_nonneg_left (single_box (hh i hi hz) w z hp t hl hr) hz.le

theorem no_pixels (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) :
    Whole D v c l r ∅ (fun _ _ => 0) := by
  have he : weightedSheet (∅ : Finset (Grid 160)) actual.g (fun _ _ _ => 0) =
      (fun _ _ => 0) := by funext i e; simp [weightedSheet]
  rw [← he]
  exact Whole.near (fun i hi => (notMem_empty i hi).elim)

end NTL157.Node

#print axioms NTL157.Node.whole_bound
#print axioms NTL157.Node.no_pixels
