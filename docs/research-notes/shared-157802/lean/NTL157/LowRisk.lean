import NTL157.LowPlan
import NTL157.LowDiag
import NTL157.RoleCap

/-!
D3. The earlier part of the common low-line test pays for the increase
in distinct-pair risk. The baseline risk already controls the squared
baseline loads up to the diagonal, so a second harmonic sum is unnecessary.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane.Plan
open Finset NoThreeLine LowRole
open scoped Classical

variable {n L M q : ℕ} [NeZero L] [Fact M.Prime] {E I : Type}
  (p : Plan n L E (ZMod M) I) (x : Grid n)
  (rest : I → Finset (Grid n)) {C P W U : ℝ} {height : I → ℕ}

def diag (x : Grid n) :=
  ∑ i ∈ p.low x, ∑ j ∈ p.lowPrev x i, (p.site j).b^2

/-- Account for the baseline diagonal just once with factor 1 + η. -/
theorem budget_identity (η : ℝ) (o : Draw L E (ZMod M)) :
    p.lowBudget η o x =
      2*η*p.lowRisk x (fun j => (p.site j).b) + (1+η)*p.diag x +
      (1+1/η)*(∑ i ∈ p.low x, (p.error x rest o i false)^2) := by
  unfold lowBudget lowRisk diag
  simp only [mul_sum (s := p.low x), ← sum_add_distrib]
  refine sum_congr rfl fun i _ => ?_
  simp only [error, subset, Bool.false_eq_true, ↓reduceIte, LowRole.change]
  rw [← Pairs.risk_diagonal (p.lowPrev x i) (fun j => (p.site j).b)]
  ring

def lowCost (n : ℕ) (C U A : ℝ) :=
  2*(1/U)*A + (1+1/U)*(8*(2*(C/n)^2)*n*Four.boundary U) + (1+U)*(1/(4*U^2))

theorem low_pay (layout : Layout p.site p.lift n q C P)
    (lines : p.LowLines x rest U height) (hu : 0 < U)
    (base : p.lowRisk x (fun j => (p.site j).b) ≤ p.A x)
    (o : Draw L E (ZMod M)) (keep : ¬p.lowFailure x rest U o) :
    p.lowBudget (1/U) o x ≤ lowCost n C U (p.A x) := by
  have hd : p.diag x ≤ 8*(2*(C/n)^2)*n*Four.boundary U :=
    diagonal (x := x) layout (p.lowPrev x) lines.shells
      (fun i hi => lines.chart i hi false)
  have he := TwoErrors.earlier (f := p.error x rest o) hu keep
  rw [p.budget_identity x rest, one_div_one_div, lowCost]
  exact add_le_add (add_le_add
    (mul_le_mul_of_nonneg_left base (by positivity))
    (mul_le_mul_of_nonneg_left hd (by positivity)))
    (mul_le_mul_of_nonneg_left he (by positivity))

/-- The low field of Plan.Bounds from a pointwise alarm rule. -/
theorem low_after (layout : Layout p.site p.lift n q C P)
    (lines : p.LowLines x rest U height) (hu : 0 < U)
    (base : p.lowRisk x (fun j => (p.site j).b) ≤ p.A x)
    (limit : lowCost n C U (p.A x) ≤ 2*p.T x)
    (alarm : ∀ o, p.lowFailure x rest U o → p.alarm x o)
    (o : Draw L E (ZMod M)) (hm : 0 < p.marked o x) :
    p.lowRisk x (p.marked o) ≤ p.A x + p.T x := by
  have he := p.low_pay x rest layout lines hu base o
    (fun h => p.no_alarm x o hm (alarm o h))
  have h := p.low_increase (show 0 < 1/U by positivity) o x
  linarith only [he, h, base, limit]

theorem low_line_after (layout : Layout p.site p.lift n q C (W*U^112))
    (hu : 0 < U) (hc : 0 < C) (size : U^128 = (n:ℝ)) (hcw : C*W ≤ U^15)
    (alarm : ∀ o, p.lowFailure x rest U o → p.alarm x o)
    (o : Draw L E (ZMod M)) (f : Grid n → ℝ)
    (hf : ∀ j, f j ≤ p.marked o j) (hx : 0 < f x)
    {i : I} (hi : i ∈ p.low x) (omitX : x ∉ rest i) :
    (∑ j ∈ insert x (rest i), f j) ≤
      (∑ j ∈ insert x (rest i), (p.site j).b) + 1/U := by
  exact p.full_load x rest hu o hi
    (fun h => p.no_alarm x o (hx.trans_le (hf x)) (alarm o h)) omitX
    (layout.pivot hu hc size hcw x o) f
    (fun j => (hf j).trans (p.marked_sandwich o j).2)

end NTL157.Plane.Plan

#print axioms NTL157.Plane.Plan.budget_identity
#print axioms NTL157.Plane.Plan.low_pay
#print axioms NTL157.Plane.Plan.low_after
#print axioms NTL157.Plane.Plan.low_line_after
