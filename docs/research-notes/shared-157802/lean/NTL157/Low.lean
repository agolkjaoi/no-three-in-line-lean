import NTL157.Clip

/-!
# The low-line risk test in D3

The alarm uses squared errors of raw predecessor loads. Simultaneous
deletions can only decrease the resulting bound on the marked pair mass.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Plane
open Finset NoThreeLine
open scoped Classical

namespace Pairs
variable {J : Type} (S : Finset J) {f g r : J → ℝ} {η : ℝ}

/-- The diagonal correction turns unordered distinct pairs into a full square. -/
theorem risk_diagonal (g : J → ℝ) :
    2 * risk S g + ∑ j ∈ S, (g j)^2 = (∑ j ∈ S, g j)^2 := by
  rw [risk, ← mul_div_assoc, mul_comm (2:ℝ), mul_div_cancel_right₀ _ (by norm_num : (2:ℝ) ≠ 0),
    ← sum_add_distrib, sq, sum_mul]
  refine sum_congr rfl fun x hx => ?_
  have diag : (∑ y ∈ S, if x = y then (g x)^2 else 0) = (g x)^2 := by simp [hx]
  rw [← diag, ← sum_add_distrib, mul_sum]
  refine sum_congr rfl fun y _ => ?_
  by_cases h : x = y <;> simp [h, sq]

/-- Young's inequality for the cross term between baseline and load error. -/
theorem load_square (G R : ℝ) (hη : 0 < η) :
    R^2 ≤ G^2 + η*G^2 + (1 + 1/η)*(R-G)^2 := by
  calc
    R^2 ≤ R^2 + (η*G - (R-G))^2 / η :=
      le_add_of_nonneg_right (div_nonneg (sq_nonneg _) hη.le)
    _ = _ := by field_simp; ring

/-- Twice the risk increase is bounded using only the original and raw fields. -/
theorem risk_increase (hη : 0 < η) (hf : ∀ j ∈ S, 0 ≤ f j)
    (hr : ∀ j ∈ S, f j ≤ r j) :
    2 * (risk S f - risk S g) ≤
      η * (∑ j ∈ S, g j)^2 +
      (1 + 1/η) * ((∑ j ∈ S, r j) - ∑ j ∈ S, g j)^2 + ∑ j ∈ S, (g j)^2 := by
  have hi := capped S hf (sum_le_sum hr)
  have hs := load_square (∑ j ∈ S, g j) (∑ j ∈ S, r j) hη
  linarith only [hi, hs, risk_diagonal S g]

end Pairs

namespace Plan
variable {n L : ℕ} [NeZero L] {E K I : Type} [Field K] (p : Plan n L E K I)

/-- Sum over the earlier sites on each low line. The original diagonal is
charged once per direction. No marked mass enters the test. -/
def lowBudget (η : ℝ) (o : Draw L E K) (x : Grid n) : ℝ :=
  ∑ i ∈ p.low x,
    let S := p.lowPrev x i
    let G := ∑ j ∈ S, (p.site j).b
    let R := ∑ j ∈ S, (p.site j).mass p.lift o
    η*G^2 + (1 + 1/η)*(R-G)^2 + ∑ j ∈ S, (p.site j).b^2

/-- Deterministic bound holding for every draw, including alarm outcomes. -/
theorem low_increase {η : ℝ} (hη : 0 < η) (o : Draw L E K) (x : Grid n) :
    2 * (p.lowRisk x (p.marked o) - p.lowRisk x (fun j => (p.site j).b)) ≤
      p.lowBudget η o x := by
  rw [lowRisk, lowRisk, ← sum_sub_distrib, mul_sum]
  exact sum_le_sum fun i _ => Pairs.risk_increase (p.lowPrev x i)
    (r := fun j => (p.site j).mass p.lift o) hη
    (fun j _ => (p.marked_sandwich o j).1) (fun j _ => (p.marked_sandwich o j).2)

/-- Supplies the low field of Plan.Bounds when the alarm covers an
excessive raw budget. Its frequency on passing samples remains to be bounded. -/
theorem low_of_alarm {η : ℝ} (hη : 0 < η)
    (base : ∀ x ∈ p.sites, p.lowRisk x (fun j => (p.site j).b) ≤ p.A x)
    (alarm : ∀ o x, x ∈ p.sites → 2 * p.T x < p.lowBudget η o x → p.alarm x o) :
    ∀ o x, x ∈ p.sites → 0 < p.marked o x →
      p.lowRisk x (p.marked o) ≤ p.A x + p.T x := by
  intro o x hx hm
  have good : p.lowBudget η o x ≤ 2 * p.T x := by
    by_contra! bad
    rw [marked, if_pos (alarm o x hx bad)] at hm
    exact (lt_irrefl _ hm).elim
  linarith only [base x hx, good, p.low_increase hη o x]

end Plan
end NTL157.Plane

#print axioms NTL157.Plane.Pairs.risk_diagonal
#print axioms NTL157.Plane.Pairs.load_square
#print axioms NTL157.Plane.Pairs.risk_increase
#print axioms NTL157.Plane.Plan.low_increase
#print axioms NTL157.Plane.Plan.low_of_alarm
