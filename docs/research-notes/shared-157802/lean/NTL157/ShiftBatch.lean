import NTL157.ShiftPiece
import NTL157.ShiftLaw

/-! Pay for each phase rule once, regardless of the number of
displacements, signs and constant-weight domains using the rule. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset
open scoped Classical

structure Batch where
  m : ℕ
  k : ℕ
  rule : Fin m → Rule
  piece : Fin k → Piece
  key : Fin k → Fin m
  η : ℝ
  T : ℝ

namespace Batch
variable (b : Batch) {M V : ℕ} [Fact M.Prime]

structure Checks (M V : ℕ) : Prop where
  error : 0 < b.η
  small : b.η ≤ 1
  level : 0 < b.T
  valid : ∀ i, (b.rule i).Check M V b.T
  fits : ∀ i, (b.piece i).Fits (b.rule (b.key i)) b.η

def cost (z : ℤ) (θ : ZMod M) := ∑ i, (b.piece i).cost (b.rule (b.key i)) z θ
def budget := ∑ i, (b.piece i).budget b.η
def fee (z : ℤ) (θ : ZMod M) := ∑ i, (b.rule i).fee z θ
def allowance := (b.m:ℝ)*(15/b.T)

theorem comparison (h : b.Checks M V) (z : ℤ) (θ : ZMod M) :
    b.cost z θ ≤ b.budget ∨ 1 ≤ b.fee z θ := by
  by_cases ok : ∀ i, (b.rule i).good z θ
  · left
    exact sum_le_sum fun i _ => (b.piece i).compare _ (h.fits i)
      (h.valid (b.key i)).base h.error h.small (ok (b.key i))
  · right
    push Not at ok
    obtain ⟨i,hi⟩ := ok
    have hn (j : Fin b.m) (_ : j ∈ univ) : 0 ≤ (b.rule j).fee z θ := by
      unfold Rule.fee
      split <;> norm_num
    exact le_trans (show (1:ℝ) ≤ (b.rule i).fee z θ by rw [Rule.fee,if_neg hi])
      (single_le_sum hn (mem_univ i))

omit [Fact M.Prime] in
theorem fee_nn (z : ℤ) (θ : ZMod M) : 0 ≤ b.fee z θ := by
  refine sum_nonneg fun i _ => ?_
  unfold Rule.fee
  split <;> norm_num

theorem cost_on_site {L : ℕ} [NeZero L] {E F : Type} [Fintype E] [Nonempty E] [Fintype F]
    (s : Plane.Site L E (ZMod M)) (e : E ≃ ZMod M × F)
    (h : b.Checks M s.radius) :
    (∑ u ∈ s.window, ∑ t : E, b.fee (s.signed u) (e t).1) /
      ((s.window.card:ℝ)*Fintype.card E) ≤ b.allowance := by
  rw [s.signed_law e b.fee]
  unfold fee
  simp_rw [sum_comm (t := (univ : Finset (Fin b.m)))]
  rw [div_eq_mul_inv,sum_mul]
  simp_rw [← div_eq_mul_inv]
  apply le_trans (sum_le_sum (s := univ) fun i _ =>
    (b.rule i).fee_bound (h.valid i) h.level s.positive)
  simp [allowance,nsmul_eq_mul]

end Batch

end NTL157.Shift

#print axioms NTL157.Shift.Batch.comparison
#print axioms NTL157.Shift.Batch.fee_nn
#print axioms NTL157.Shift.Batch.cost_on_site
