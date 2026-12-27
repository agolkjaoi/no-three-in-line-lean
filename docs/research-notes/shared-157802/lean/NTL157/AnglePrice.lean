import NTL157.AngleBins
import NTL157.AngleSheet

/-! Use the actual coefficient including the verifier's cushion.
One common evaluation per chart converts its price to the risk budget. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune

variable {n u : ℕ}
variable (a : Density) (v : Pieces u) (S : Fin u → Sheet n)
    (w : Table.Role → Table.Role → ℝ)

def energy (t : ℝ) : ℝ :=
  ∑ i, ∑ j, (a.g (v.cell i)*a.g (v.cell j)*w (v.role i) (v.role j)) *
    ((S i).chord t * (S j).chord t)

theorem eval_energy (A : Rule) :
    A.eval (energy a v S w) = ∑ i, ∑ j,
      (a.g (v.cell i)*a.g (v.cell j)*w (v.role i) (v.role j)) *
      A.eval (fun t => (S i).chord t * (S j).chord t) := by
  let f (i j : Fin u) (t : ℝ) := (a.g (v.cell i)*a.g (v.cell j)*w (v.role i) (v.role j)) *
    ((S i).chord t * (S j).chord t)
  rw [show energy a v S w = fun t => ∑ i, ∑ j, f i j t from rfl,
    A.sum univ (fun i t => ∑ j, f i j t)]
  refine sum_congr rfl fun i _ => ?_
  rw [A.sum univ (f i)]
  exact sum_congr rfl fun j _ => A.scale _ (fun t => (S i).chord t * (S j).chord t)

theorem beta_coeff (r i j : Table.Role) :
    (1+Slack.cushion) * Table.beta r i j ≤ Table.coeff r i j := by
  have hb := (Table.coeff_bounds r i j).2
  rw [Table.coeff_eq] at hb ⊢
  have hp : 0 ≤ Slack.cushion := by norm_num [Slack.cushion]
  linarith only [mul_le_mul_of_nonneg_left (show Table.beta r i j ≤ 1
    by linarith only [hb,hp]) hp]

theorem price_bound (r : Table.Role) {t : ℝ} (hl : 0 < t) (hr : t < 1) :
    (1+Slack.cushion)*energy a v S (Table.beta r) t ≤
      energy a v S (Table.coeff r) t := by
  unfold energy
  rw [mul_sum]
  refine sum_le_sum fun i _ => ?_
  rw [mul_sum]
  refine sum_le_sum fun j _ => ?_
  rw [← mul_assoc, mul_left_comm (1+Slack.cushion)]
  exact mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left (beta_coeff r _ _)
    (mul_nonneg (a.nonneg _) (a.nonneg _))) (mul_nonneg ((S i).nn t hl hr) ((S j).nn t hl hr))

theorem price_eval (r : Table.Role) {A : Rule} (ha : Samples (knots n) 0 1 A) :
    (1+Slack.cushion)*A.eval (energy a v S (Table.beta r)) ≤
      A.eval (energy a v S (Table.coeff r)) := by
  rw [← A.scale]
  exact ha.mono _ _ fun _ hl hr => price_bound a v S r hl hr

end NTL157.Angle

#print axioms NTL157.Angle.eval_energy
#print axioms NTL157.Angle.beta_coeff
#print axioms NTL157.Angle.price_bound
#print axioms NTL157.Angle.price_eval
