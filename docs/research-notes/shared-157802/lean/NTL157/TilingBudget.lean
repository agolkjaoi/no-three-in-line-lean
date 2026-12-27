import NTL157.TilingMatch

/-! # D5. Each tile pays its original weight plus explicit padding

Each code is used at most once. The tiling may omit any number of
predecessor pairs, since all their original weights are nonnegative.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {l : Labels a} {x : Grid n}
    {s : Shift.Batch} {W : Fin s.k → Dir}

namespace Tiling
variable (h : l.Tiling x s W) (hs : s.Checks M (a.site x).radius)
include h hs

theorem weight (j : Fin s.k) :
    (∑ c ∈ s.tile W j, a.pairWeight x c) = (s.piece j).weight * (s.piece j).s.card := by
  rw [s.sum_tile W hs]
  have he (i : Shift.Index) (hi : i ∈ (s.piece j).s) :
      a.pairWeight x ((s.piece j).signedCode (W j) i) = (s.piece j).weight :=
    (h.match_data j _ (mem_image_of_mem _ hi)).weight
  rw [sum_congr rfl he,sum_const,nsmul_eq_mul,mul_comm]

theorem budget :
    s.budget = (∑ c ∈ s.tiles W, a.pairWeight x c) + s.padding := by
  rw [Shift.Batch.budget,Shift.Batch.padding,Shift.Batch.tiles,
    sum_biUnion h.disjoint,← sum_add_distrib]
  refine sum_congr rfl fun j _ => ?_
  rw [h.weight hs,Shift.Piece.budget,mul_add]

theorem budget_le :
    s.budget ≤ (∑ c ∈ a.codes x, a.pairWeight x c) + s.padding := by
  rw [h.budget hs]
  exact add_le_add (sum_le_sum_of_subset_of_nonneg h.actual (fun _ _ _ =>
    a.pairWeight_nn _ _)) le_rfl

theorem budget_high [NeZero P] :
    s.budget ≤ a.plan.highRisk x (fun j => (a.site j).b) + s.padding := by
  rw [a.high_risk_codes]
  exact h.budget_le hs

end Tiling

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.Tiling.weight
#print axioms NTL157.GridLine.Design.Labels.Tiling.budget
#print axioms NTL157.GridLine.Design.Labels.Tiling.budget_le
#print axioms NTL157.GridLine.Design.Labels.Tiling.budget_high
