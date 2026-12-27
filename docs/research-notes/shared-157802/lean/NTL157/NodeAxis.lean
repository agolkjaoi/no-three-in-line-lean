import NTL157.NodeBounds
import NTL157.NodeStripSum
import NTL157.NodeMin

/-! A finite strip test for the three late roles. One set of slab caps
may be shared across several consecutive bins. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

inductive Axis (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (b : ℕ) : Prop
  | test {i : Grid 160} {s : Bool} {H L R : ℝ} (root : WithinRoot D i s)
      (late : 18 ≤ v.val) (lo : L ≤ l) (hi : r ≤ R)
      (clock : ∀ a, evalKey (rootClock i s v) (D.vertex a) ≤ H)
      (M : Fin 160 → ℝ) (hn : ∀ j, 0 ≤ M j)
      (test : ∀ p, Hit D c L R p → minS p < H → actual.g p ≤ M (majorIndex c p))
      (cost : (∑ j, M j) / 160 ≤ (b:ℝ)/Fold.ticks)

theorem axis_strip {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {b : ℕ}
    (h : Axis D v c l r b) : Fold.Strip D v c l r b := by
  cases h with
  | test root late lo hi clock M hn check cost =>
    refine strip_bound M hn cost ?_
    intro w z hp t hl hr q s hs
    exact check q.1 (shared_hit hp (lo.trans_lt hl) (hr.trans_le hi) hs)
      (shared_min late root hp clock hs)

end NTL157.Node

#print axioms NTL157.Node.axis_strip
