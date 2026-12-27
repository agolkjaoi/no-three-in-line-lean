import NTL157.ShortDelete
import NTL157.ShortRate
import NTL157.ShiftClip

/-! Remove all short comparisons on one common event per pivot. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Short
open Finset
open scoped Classical

structure Batch where
  m : ℕ
  triple : Fin m → Triple

namespace Batch
variable (d : Batch) {M V : ℕ} [Fact M.Prime]

def Checks (M V : ℕ) := ∀ j, (d.triple j).Check M V
def Clear (z : ℤ) (θ : ZMod M) := ∀ j, (d.triple j).Clear z θ
def fee (z : ℤ) (θ : ZMod M) := ∑ j, (d.triple j).fee z θ
def allowance (M V : ℕ) := ∑ j, ((d.triple j).cap V:ℝ)/M

theorem cost_on_site {L : ℕ} [NeZero L] {E F : Type} [Fintype E] [Nonempty E] [Fintype F]
    (s : Plane.Site L E (ZMod M)) (e : E ≃ ZMod M × F)
    (h : d.Checks M s.radius) :
    (∑ u ∈ s.window, ∑ t : E, d.fee (s.signed u) (e t).1) /
      ((s.window.card:ℝ)*Fintype.card E) ≤ d.allowance M s.radius := by
  rw [s.signed_law e d.fee]
  unfold fee
  simp_rw [sum_comm (t := (univ : Finset (Fin d.m)))]
  rw [div_eq_mul_inv,sum_mul]
  simp_rw [← div_eq_mul_inv]
  exact sum_le_sum fun i _ => (d.triple i).fee_bound (h i) s.positive

theorem charge (h : d.Checks M V) {z : ℤ} (hz : z ∈ Cyclic.ticks V) (θ : ZMod M)
    {δ X F : ℝ} (hd : 0 < δ) (hf : 0 ≤ F)
    (hg : d.Clear z θ → X + δ ≤ F) :
    Shift.clipped δ X ≤ F/δ + d.fee z θ := by
  have hn (j : Fin d.m) (_ : j ∈ univ) : 0 ≤ (d.triple j).fee z θ := by
    unfold Triple.fee
    split <;> norm_num
  by_cases ok : ∀ j, ¬ (d.triple j).Bad z θ
  · have ha := mem_Ico.mp hz
    have hb : |z| ≤ V := abs_le.mpr ⟨ha.1,ha.2.le⟩
    exact le_add_of_le_of_nonneg (Shift.clipped_pay hd hf
      (hg fun j => (d.triple j).clear_of_not_bad (h j) hb (ok j))) (sum_nonneg hn)
  · push Not at ok
    obtain ⟨j,hj⟩ := ok
    refine (min_le_left _ _).trans (le_add_of_nonneg_of_le (div_nonneg hf hd.le) ?_)
    exact le_trans (show (1:ℝ) ≤ (d.triple j).fee z θ by rw [Triple.fee,if_pos hj])
      (single_le_sum hn (mem_univ j))

end Batch

end NTL157.Short

#print axioms NTL157.Short.Batch.cost_on_site
#print axioms NTL157.Short.Batch.charge
