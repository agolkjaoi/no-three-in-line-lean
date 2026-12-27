import NTL157.AnglePulse
import NTL157.AngleSheet

/-! Compare all pairs with the same rule, including cases where only one
primitive slope is present in an intersection. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

variable {n : ℕ} (S T : Sheet n) {A : Rule} {β : ℝ}

theorem Sheet.expand_eval (hn : 1 ≤ n) (A : Rule) :
    (∑ j ∈ bars n ×ˢ bars n, A.eval (pulse (S.pair T j))) =
      (n:ℝ)^2 * A.eval (fun t => S.F t * T.F t) := by
  rw [← A.sum _ (fun j => pulse (S.pair T j)),← A.scale]
  exact congrArg A.eval (funext (S.expand T hn))

theorem Samples.pairs (ha : Samples (knots n) 0 1 A) (hn : 1 ≤ n)
    (hb : 0 ≤ β) :
    Slack.Q1 * primitive n β (fun t => S.F t * T.F t) ≤
      β * Real.log n * A.eval (fun t => S.chord t * T.chord t) + 336 := by
  let P := samplePrimitive n β
  let E := bars n ×ˢ bars n
  have h :
      ∑ j ∈ E, Slack.Q1 * P.eval (pulse (S.pair T j)) ≤
      ∑ j ∈ E, (β * Real.log n * A.eval (pulse (S.pair T j)) + 84) :=
    sum_le_sum fun j _ => ha.compare hn hb ((S.edge_interval j.1).both (T.edge_interval j.2))
  rw [← mul_sum, sum_add_distrib,← mul_sum, S.expand_eval T hn P,
    S.expand_eval T hn A, sum_const,nsmul_eq_mul] at h
  have he : (E.card:ℝ) = 4*(n:ℝ)^2 := by
    unfold E
    rw [card_product,bars_card]
    push_cast
    ring
  rw [he] at h
  have hu := ha.mono (fun t => S.F t*T.F t) (fun t => S.chord t*T.chord t)
    (fun t hl hr => mul_le_mul (S.F_le hl hr) (T.F_le hl hr)
      (T.F_bounds t).1 (S.nn t hl hr))
  apply le_trans _ (add_le_add_left
    (mul_le_mul_of_nonneg_left hu (mul_nonneg hb (log_nn hn))) 336)
  change Slack.Q1 * P.eval (fun t => S.F t * T.F t) ≤ _
  apply le_of_mul_le_mul_left _ (by positivity : 0 < (n:ℝ)^2)
  linarith only [h]

end NTL157.Angle

#print axioms NTL157.Angle.Sheet.expand_eval
#print axioms NTL157.Angle.Samples.pairs
