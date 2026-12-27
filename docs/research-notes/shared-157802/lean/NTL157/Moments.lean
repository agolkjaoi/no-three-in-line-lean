import NTL157.Filter

/-!
Finite second moments for the last slope draw in Part A.
The weights can already include pivot passage and the good-mean indicator.
The cross conditions need only hold after summation with those weights.
-/

noncomputable section
set_option autoImplicit false
open Finset
open scoped Classical

namespace NTL157

variable {Ω ι : Type*}

/-- Sum off-diagonal upper bounds and the diagonal budgets. -/
lemma sum_square_bound (W : Finset Ω) (I : Finset ι) (q : Ω → ℝ)
    (f : ι → Ω → ℝ) (d : ι → ℝ)
    (diag : ∀ i ∈ I, ∑ o ∈ W, q o * (f i o)^2 ≤ d i)
    (cross : ∀ i ∈ I, ∀ j ∈ I, i ≠ j →
      ∑ o ∈ W, q o * (f i o * f j o) ≤ 0) :
    (∑ o ∈ W, q o * (∑ i ∈ I, f i o)^2) ≤ ∑ i ∈ I, d i := by
  classical
  simp only [sq, sum_mul, mul_sum]
  rw [sum_comm]
  refine sum_le_sum fun i hi => ?_
  rw [sum_comm]
  calc
    _ ≤ ∑ j ∈ I, if i = j then d i else 0 := by
      refine sum_le_sum fun j hj => ?_
      by_cases he : i = j
      · subst j
        simpa only [sq, if_true] using diag i hi
      · rw [if_neg he]
        exact cross j hj i hi (Ne.symm he)
    _ = d i := by simp [hi]

/-- A weighted variance estimate with a centre that may vary by stratum.
When the centre is fixed in each stratum, centering follows by multiplying its
zero residual sum by the fixed scalar a - 2 centre. -/
lemma diagonal_bound (W : Finset Ω) (q y e : Ω → ℝ) (a : ℝ)
    (hq : ∀ o ∈ W, 0 ≤ q o)
    (hy : ∀ o ∈ W, 0 ≤ y o ∧ y o ≤ a)
    (centered : ∑ o ∈ W, q o * ((a - 2*e o) * (y o - e o)) ≤ 0) :
    ∑ o ∈ W, q o * (y o - e o)^2 ≤ ∑ o ∈ W, q o * (a * e o) := by
  calc
    _ ≤ ∑ o ∈ W, (q o * (a * e o) + q o * ((a - 2*e o) * (y o - e o))) := by
      refine sum_le_sum fun o ho => ?_
      rw [← mul_add]
      apply mul_le_mul_of_nonneg_left _ (hq o ho)
      linarith only [mul_le_mul_of_nonneg_right (hy o ho).2 (hy o ho).1, sq_nonneg (e o)]
    _ ≤ _ := by rw [sum_add_distrib]; exact add_le_of_nonpos_right centered

namespace Pivot

variable (p : Pivot Ω) (W : Finset Ω) (w : Ω → ℝ)

def goodWeight (o : Ω) : ℝ :=
  if p.meanBad o then 0 else w o * p.raw o

/-- Direction conditions on weighted sums. No cross condition for the low-line
alarm, and no condition involving two different pivots, is required. -/
structure Directions (I : Finset ι) (y e : ι → Ω → ℝ) (a : ℝ) : Prop where
  gap : 0 < p.T
  baseRisk : 0 ≤ p.B
  cap : 0 ≤ a
  raw_nonneg : ∀ o ∈ W, 0 ≤ p.raw o
  unbiased : ∑ o ∈ W, w o * p.raw o = p.base
  low : ∑ o ∈ W, w o * p.lowCharge o ≤ p.lowCost
  mean : ∑ o ∈ W, w o * p.meanCharge o ≤ p.meanCost
  good : ∀ o ∈ W, ¬p.meanBad o → p.center o ≤ p.B + p.T
  high_sum : ∀ o ∈ W, p.high o = ∑ i ∈ I, y i o
  center_sum : ∀ o ∈ W, p.center o = ∑ i ∈ I, e i o
  bounded : ∀ i ∈ I, ∀ o ∈ W, 0 ≤ y i o ∧ y i o ≤ a
  centered : ∀ i ∈ I, ∑ o ∈ W, p.goodWeight w o *
    ((a - 2*e i o) * (y i o - e i o)) ≤ 0
  cross : ∀ i ∈ I, ∀ j ∈ I, i ≠ j →
    ∑ o ∈ W, p.goodWeight w o * ((y i o - e i o) * (y j o - e j o)) ≤ 0
  allowance : p.base * (a * (p.B + p.T)) ≤ p.squareCost

theorem Directions.valid {I : Finset ι} {y e : ι → Ω → ℝ} {a : ℝ}
    (h : p.Directions W w I y e a) (hw : ∀ o ∈ W, 0 ≤ w o) : p.Valid W w := by
  refine ⟨h.gap, h.raw_nonneg, h.unbiased, h.low, h.mean, h.good, ?_⟩
  let q := p.goodWeight w
  have hq : ∀ o ∈ W, 0 ≤ q o := by
    intro o ho
    unfold q goodWeight
    split
    · exact le_rfl
    · exact mul_nonneg (hw o ho) (h.raw_nonneg o ho)
  calc
    _ = ∑ o ∈ W, q o * (∑ i ∈ I, (y i o - e i o))^2 := by
      refine sum_congr rfl fun o ho => ?_
      rw [sum_sub_distrib, ← h.high_sum o ho, ← h.center_sum o ho]
      unfold square q goodWeight
      split <;> simp [mul_assoc]
    _ ≤ ∑ i ∈ I, ∑ o ∈ W, q o * (a * e i o) :=
      sum_square_bound W I q (fun i o => y i o - e i o) _
        (fun i hi => diagonal_bound W q (y i) (e i) a hq
          (h.bounded i hi) (h.centered i hi)) h.cross
    _ ≤ ∑ o ∈ W, w o * p.raw o * (a * (p.B + p.T)) := by
      rw [sum_comm]
      refine sum_le_sum fun o ho => ?_
      rw [← mul_sum, ← mul_sum, ← h.center_sum o ho]
      have hr := mul_nonneg (hw o ho) (h.raw_nonneg o ho)
      by_cases hb : p.meanBad o
      · simp only [q, goodWeight, if_pos hb, zero_mul]
        exact mul_nonneg hr (mul_nonneg h.cap (add_nonneg h.baseRisk h.gap.le))
      · simp only [q, goodWeight, if_neg hb]
        exact mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left (h.good o ho hb) h.cap) hr
    _ ≤ p.squareCost := by rw [← sum_mul, h.unbiased]; exact h.allowance

end Pivot
end NTL157

#print axioms NTL157.sum_square_bound
#print axioms NTL157.Pivot.Directions.valid
