import NTL157.ScaleRaw

/-! Restricting the support keeps the original layout and windows.
Each earlier set shrinks, so the original means and the low debit can
only decrease. Low line loads continue to count the entire board. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Plane Finset NoThreeLine
open scoped Classical

theorem pair_subset {J : Type} {s t : Finset J} (st : s ⊆ t) (f : J → ℝ)
    (hf : ∀ x, 0 ≤ f x) : Pairs.risk s f ≤ Pairs.risk t f := by
  let g := fun x y => if x = y then (0:ℝ) else f x * f y
  have hg (x y : J) : 0 ≤ g x y := by
    unfold g
    split
    · exact le_rfl
    · exact mul_nonneg (hf x) (hf y)
  refine div_le_div_of_nonneg_right ?_ (by norm_num)
  calc
    (∑ x ∈ s, ∑ y ∈ s, g x y) ≤ ∑ x ∈ s, ∑ y ∈ t, g x y :=
      sum_le_sum fun x _ => sum_le_sum_of_subset_of_nonneg st (fun y _ _ => hg x y)
    _ ≤ ∑ x ∈ t, ∑ y ∈ t, g x y :=
      sum_le_sum_of_subset_of_nonneg st fun x _ _ => sum_nonneg fun y _ => hg x y

variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    (P : Grid n → Prop)

def trim : Design n L M E :=
  {a with sites := a.sites.filter P, inj := a.inj.mono (fun _ h => (mem_filter.mp h).1)}

theorem prev_trim (x : Grid n) (i : Dir) : (a.trim P).prev x i ⊆ a.prev x i := by
  intro z hz
  obtain ⟨hs,hm,hr⟩ := ((a.trim P).mem_prev).mp hz
  exact a.mem_prev.mpr ⟨hs,(mem_filter.mp hm).1,hr⟩

variable [NeZero L]

theorem debit_trim (x : Grid n) : (a.trim P).debit x ≤ a.debit x := by
  refine sum_le_sum fun i _ => ?_
  exact pair_subset (a.prev_trim P x i) _ fun z => (a.site z).nonneg

theorem original_trim (x : Grid n) (u : ZMod L) (z : E) :
    (a.trim P).plan.originalMean x u z ≤ a.plan.originalMean x u z := by
  refine sum_le_sum fun i _ => div_le_div_of_nonneg_right (sum_le_sum fun v _ => ?_)
    (Nat.cast_nonneg _)
  refine pair_subset (a.prev_trim P x i) _ ?_
  intro j
  unfold Site.along
  split
  · exact mul_nonneg (a.site j).nonneg (a.site j).gain_nonneg
  · exact le_rfl

variable [Fintype E]

theorem tail_trim (r : Fin a.q → Table.Role) (x : Grid n)
    (h : a.plan.Tail x (a.room r x)) :
    (a.trim P).plan.Tail x ((a.trim P).room r x) := by
  have hr : a.room r x ≤ (a.trim P).room r x := sub_le_sub_left (a.debit_trim P x) _
  unfold Plane.Plan.Tail at h ⊢
  refine le_trans ?_ h
  refine sum_le_sum fun u _ => sum_le_sum fun z _ => ?_
  have hm := a.original_trim P x u z
  dsimp only
  split
  · rename_i hlt
    rw [if_pos (lt_of_le_of_lt hr (lt_of_lt_of_le hlt hm))]
  · split <;> norm_num

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.pair_subset
#print axioms NTL157.GridLine.Design.prev_trim
#print axioms NTL157.GridLine.Design.debit_trim
#print axioms NTL157.GridLine.Design.original_trim
#print axioms NTL157.GridLine.Design.tail_trim
