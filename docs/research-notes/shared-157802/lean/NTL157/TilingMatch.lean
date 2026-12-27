import NTL157.LabelRange
import NTL157.TilingIndex

/-! # D5. Exact comparison at a single pair

Match the two endpoint radii and the four phase coefficients with one
rule. Its translation and sieve parameters need not be read from the
code. The sign convention of the piece restores the signed numerator.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {l : Labels a} {x : Grid n}
    {s : Shift.Batch} {W : Fin s.k → Dir}

structure Matches (l : Labels a) (x : Grid n) (p : Shift.Piece) (d : Shift.Rule)
    (c : Code) : Prop where
  weight : a.pairWeight x c = p.weight
  near : 2001 * a.layout.p (a.tag x c).2.2.1 * a.layout.k (a.tag x c).2.2.1 = p.a
  far : 2001 * a.layout.p (a.tag x c).2.2.2 * a.layout.k (a.tag x c).2.2.2 = p.b
  rule : (l.phases x (a.tag x c)).rule M d.Q d.A d.r = d

/-- Data on actual finite sets only. Coverage of a desired subset is
separate, so a tiling can also contain skipped and omitted pairs. -/
structure Tiling (l : Labels a) (x : Grid n) (s : Shift.Batch) (W : Fin s.k → Dir) : Prop where
  actual : s.tiles W ⊆ a.codes x
  disjoint : Set.PairwiseDisjoint (↑(univ : Finset (Fin s.k))) (s.tile W)
  match_data : ∀ j c, c ∈ s.tile W j → l.Matches x (s.piece j) (s.rule (s.key j)) c

namespace Matches
variable {p : Shift.Piece} {d : Shift.Rule} {v : Dir} {i : Shift.Index}
    (h : l.Matches x p d (p.signedCode v i))
include h

theorem price (hi : 0 < i.1) (z : ℤ) (θ : ZMod M) :
    l.mainKernel x (a.tag x (p.signedCode v i)) z θ =
      Shift.price M d.B p.a p.b (d.first z θ)
        (if p.neg then -(d.second z θ) else d.second z θ) i := by
  have hB : d.B = 2001 := (congrArg Shift.Rule.B h.rule).symm
  have hi' : (i.1.natAbs:ℤ) = i.1 := by omega
  rw [mainKernel,h.near,h.far,Short.Triple.phase_eq _ d.Q d.A d.r,h.rule,
    Shift.price,hB,Nat.mul_comm M]
  by_cases hn : p.neg = true <;>
    simp only [tag,Shift.Piece.signedCode,hn,if_true,Bool.false_eq_true,if_false,
      hi',Int.natAbs_neg,neg_mul,mul_neg]

theorem term_le (hi : 0 < i.1) (b : Short.Batch) (z : ℤ) (θ : ZMod M) :
    l.term b x (p.signedCode v i) z θ ≤
      p.weight * Shift.price M d.B p.a p.b (d.first z θ)
        (if p.neg then -(d.second z θ) else d.second z θ) i := by
  rw [term,← h.weight,← h.price hi z θ]
  refine mul_le_mul_of_nonneg_left ?_ (a.pairWeight_nn _ _)
  unfold kernel
  split
  · unfold mainKernel Kernel.D
    positivity
  · exact le_rfl

end Matches

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.Matches.price
#print axioms NTL157.GridLine.Design.Labels.Matches.term_le
