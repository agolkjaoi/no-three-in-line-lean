import NTL157.LabelPrice

/-! A deterministic remainder on the signed tick and phase.
It includes every original pair outside the discarded groups, without
testing exception eligibility or conditioning on a successful draw. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable (d : l.Phase F) {j : Tag a.q}

variable (b : Short.Batch) (s : Shift.Batch)

def gapCost (x : Grid n) (z : ℤ) (θ : ZMod M) :=
  max 0 (a.fullEstimate x (l.kernel x b) z θ - s.cost z θ)

def remainderMean (x : Grid n) :=
  (∑ z ∈ Cyclic.ticks (a.site x).radius, ∑ θ, l.gapCost b s x z θ) /
    (2*((a.site x).radius:ℝ)*M)

variable [Fintype E]

theorem tail_le (x : Grid n) : a.tailMean b s (l.prices x b) x ≤ l.remainderMean b s x := by
  unfold tailMean remainderMean
  refine div_le_div_of_nonneg_right (sum_le_sum fun z _ =>
    sum_le_sum fun θ _ => ?_) (by positivity)
  unfold tailAt gapCost
  split
  · exact max_le_max le_rfl (sub_le_sub (a.estimate_le x (l.kernel x b) z θ
      (fun j => l.kernel_nn x b j z θ)) le_rfl)
  · exact le_max_left _ _

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.tail_le
