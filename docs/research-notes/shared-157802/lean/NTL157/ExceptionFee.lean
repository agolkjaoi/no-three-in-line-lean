import NTL157.ExceptionGrid
import NTL157.ExceptionRate

/-! D4. Drop a code only when its full draw mean can be charged to a
divisibility test. No independence of codes or conditioning on Clear. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}

def fee (x : Grid n) (u : ZMod L) (t : E) : ℝ :=
  (∑ j, ∑ c ∈ a.paid x j, a.codeMean x u t c) + meshFee n

def reduced (x : Grid n) (u : ZMod L) (t : E) : ℝ :=
  ∑ c ∈ a.keep x, max 0 (a.codeMean x u t c - Exceptional.unit n * (4/(n:ℝ)^8))

theorem mesh_nonneg : 0 ≤ meshFee n := by
  have : 0 ≤ Stride.harm n := sum_nonneg fun _ _ => by positivity
  unfold meshFee
  positivity

theorem fee_nonneg (x : Grid n) (u : ZMod L) (t : E) : 0 ≤ a.fee x u t :=
  add_nonneg (sum_nonneg fun _ _ => sum_nonneg fun c _ => a.codeMean_nonneg x u t c)
    mesh_nonneg

theorem reduced_bound (x : Grid n) (u : ZMod L) (t : E) :
    a.plan.originalMean x u t ≤ a.reduced x u t + a.fee x u t := by
  let f := a.codeMean x u t
  let m := Exceptional.unit n * (4/(n:ℝ)^8)
  have hm : 0 ≤ m := by unfold m Exceptional.unit; positivity
  have hmesh : (∑ _c ∈ a.codes x, m) ≤ meshFee n :=
    all_sum (fun _ => a.valid_code) _ (R := 4/(n:ℝ)^8) (by positivity) (fun _ _ => le_rfl)
  rw [a.originalMean_codes, reduced, fee, ← add_assoc]
  apply le_trans _ (add_le_add le_rfl hmesh)
  simp only [keep,paid,sum_filter]
  rw [sum_comm (s := univ) (t := a.codes x),← sum_add_distrib,← sum_add_distrib]
  refine sum_le_sum fun c _ => ?_
  have h (j : Fin a.q) (_ : j ∈ univ) :
      0 ≤ if a.eligible x j c then f c else 0 := by
    split
    · exact a.codeMean_nonneg x u t c
    · exact le_rfl
  by_cases he : ∃ j, a.eligible x j c
  · rw [if_neg (not_not.mpr he),zero_add]
    obtain ⟨j,hj⟩ := he
    have h₁ := single_le_sum h (mem_univ j)
    rw [if_pos hj] at h₁
    exact le_add_of_le_of_nonneg h₁ hm
  · rw [if_pos he]
    exact (sub_le_iff_le_add.mp (le_max_right 0 (f c - m))).trans
      (add_le_add (le_add_of_nonneg_right (sum_nonneg h)) le_rfl)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.fee_nonneg
#print axioms NTL157.GridLine.Design.reduced_bound
