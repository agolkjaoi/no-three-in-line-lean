import NTL157.ExceptionFee

/-! Combining a sum of exceptional labels with the uniform mesh loss
uses linearity on the full pivot window and external draw. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset
open scoped Classical

variable {L M : ℕ} [NeZero L] {E : Type} [Fintype E] (s : Plane.Site L E (ZMod M))

theorem avg_add (f g : ZMod L → E → ℝ) :
    avg s (fun u t => f u t + g u t) = avg s f + avg s g := by
  simp only [avg,sum_add_distrib,add_div]

theorem avg_sum {I : Type} (S : Finset I) (f : I → ZMod L → E → ℝ) :
    avg s (fun u t => ∑ i ∈ S, f i u t) = ∑ i ∈ S, avg s (f i) := by
  simp only [avg,div_eq_mul_inv]
  rw [← sum_mul]
  simp_rw [sum_comm (t := S)]

theorem avg_le {f : ZMod L → E → ℝ} {D : ℝ} (hd : 0 ≤ D)
    (hf : ∀ u ∈ s.window, ∀ t, f u t ≤ D) : avg s f ≤ D := by
  have h := sum_le_sum (s := s.window) (fun u hu =>
    sum_le_sum (s := univ) (fun t _ => hf u hu t))
  rw [avg]
  apply (div_le_div_of_nonneg_right h (by positivity)).trans
  simp only [sum_const,card_univ,nsmul_eq_mul,← mul_assoc]
  by_cases hh : (s.window.card:ℝ) * Fintype.card E = 0
  · rw [hh,div_zero]; exact hd
  · rw [mul_comm, mul_div_cancel_right₀ _ hh]

end NTL157.Partner

#print axioms NTL157.Partner.avg_add
#print axioms NTL157.Partner.avg_sum
#print axioms NTL157.Partner.avg_le

namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}

theorem fee_avg (x : Grid n) (hp : ∀ j, (a.layout.p j).Prime) :
    Partner.avg (a.site x) (a.fee x) ≤
      (∑ j, 2 * bill n (a.layout.p j)) + meshFee n := by
  unfold fee
  rw [Partner.avg_add,Partner.avg_sum]
  refine add_le_add (sum_le_sum fun j _ => ?_)
    (Partner.avg_le _ mesh_nonneg (fun _ _ _ => le_rfl))
  rw [Partner.avg_sum]
  exact a.paid_bound x j (hp j)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.fee_avg
