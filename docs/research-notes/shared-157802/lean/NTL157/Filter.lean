import NTL157.Target
import Mathlib.Tactic.Ring

/-!
Part A, finite pivot transfer. All expectations are finite sums. A site's raw
mass already includes the pass multiplier, so its mass is zero on a failed
pass. This avoids any division by the probability of a conditioning event.
-/

set_option autoImplicit false
noncomputable section
open scoped Classical
open Finset

namespace NTL157

variable {Ω : Type*}

/-- One pivot. 'high' can be a local upper bound on the surviving high risk.
'center' is the mean of that upper bound with the non-slope data fixed. -/
structure Pivot (Ω : Type*) where
  base : ℝ
  raw : Ω → ℝ
  lowBad : Ω → Prop
  meanBad : Ω → Prop
  high : Ω → ℝ
  center : Ω → ℝ
  B : ℝ
  T : ℝ
  lowCost : ℝ
  meanCost : ℝ
  squareCost : ℝ

namespace Pivot

variable (p : Pivot Ω) (W : Finset Ω) (w : Ω → ℝ)

def kept (o : Ω) : ℝ :=
  if p.lowBad o ∨ p.B + 2*p.T < p.high o then 0 else p.raw o

def lowCharge (o : Ω) : ℝ := if p.lowBad o then p.raw o else 0
def meanCharge (o : Ω) : ℝ := if p.meanBad o then p.raw o else 0
def square (o : Ω) : ℝ :=
  if p.meanBad o then 0 else p.raw o * (p.high o - p.center o)^2

def loss : ℝ := p.lowCost + p.meanCost + p.squareCost / p.T^2

/-- Inputs on the original draws. No independence between low and high tests.
Only a second moment on the good-mean event is charged. -/
structure Valid : Prop where
  gap : 0 < p.T
  raw_nonneg : ∀ o ∈ W, 0 ≤ p.raw o
  unbiased : ∑ o ∈ W, w o * p.raw o = p.base
  low : ∑ o ∈ W, w o * p.lowCharge o ≤ p.lowCost
  mean : ∑ o ∈ W, w o * p.meanCharge o ≤ p.meanCost
  good : ∀ o ∈ W, ¬p.meanBad o → p.center o ≤ p.B + p.T
  second : ∑ o ∈ W, w o * p.square o ≤ p.squareCost

theorem local_loss (o : Ω) (hT : 0 < p.T) (hr : 0 ≤ p.raw o)
    (hg : ¬p.meanBad o → p.center o ≤ p.B + p.T) :
    p.raw o ≤ p.kept o + p.lowCharge o + p.meanCharge o + p.square o / p.T^2 := by
  have ht2 := pow_pos hT 2
  have hsq : 0 ≤ p.square o / p.T^2 := by
    apply div_nonneg _ ht2.le
    unfold square
    split
    · exact le_rfl
    · exact mul_nonneg hr (sq_nonneg _)
  have hk : 0 ≤ p.kept o := by
    unfold kept
    split <;> first | exact le_rfl | exact hr
  have hlow : 0 ≤ p.lowCharge o := by
    unfold lowCharge
    split <;> first | exact le_rfl | exact hr
  by_cases hm : p.meanBad o
  · rw [meanCharge, if_pos hm]
    linarith
  rw [meanCharge, if_neg hm]
  by_cases hl : p.lowBad o
  · rw [lowCharge, if_pos hl]
    linarith
  by_cases hx : p.B + 2*p.T < p.high o
  · have hd : p.T ≤ p.high o - p.center o := by linarith [hg hm]
    have hpaid : p.raw o ≤ p.square o / p.T^2 := by
      rw [le_div_iff₀ ht2, square, if_neg hm]
      exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hT.le hd 2) hr
    linarith
  · have hone : p.kept o = p.raw o := if_neg (not_or_intro hl hx)
    linarith

theorem retained_bound (hw : ∀ o ∈ W, 0 ≤ w o) (hp : p.Valid W w) :
    p.base - p.loss ≤ ∑ o ∈ W, w o * p.kept o := by
  have h := sum_le_sum (s := W) fun o ho =>
    mul_le_mul_of_nonneg_left (p.local_loss o hp.gap (hp.raw_nonneg o ho)
      (hp.good o ho)) (hw o ho)
  have div_sum : ∀ f : Ω → ℝ, (∑ i ∈ W, f i / p.T^2) = (∑ i ∈ W, f i) / p.T^2 := by
    intro f
    simp only [div_eq_mul_inv, sum_mul]
  simp only [mul_add, ← mul_div_assoc, sum_add_distrib, div_sum, hp.unbiased] at h
  have he := div_le_div_of_nonneg_right hp.second (sq_nonneg p.T)
  unfold loss
  linarith only [h, hp.low, hp.mean, he]

end Pivot

/-- A single draw realizes the summed lower bound over all sites, up to any
strictly smaller threshold. There is no concentration hypothesis on total mass. -/
theorem select_mass {ι : Type*} (W : Finset Ω) (w : Ω → ℝ)
    (I : Finset ι) (p : ι → Pivot Ω) (target : ℝ)
    (hw : ∀ o ∈ W, 0 ≤ w o) (hw1 : ∑ o ∈ W, w o = 1)
    (hp : ∀ i ∈ I, (p i).Valid W w)
    (hb : target < ∑ i ∈ I, ((p i).base - (p i).loss)) :
    ∃ o ∈ W, target < ∑ i ∈ I, (p i).kept o := by
  apply NoThreeLine.finite_weighted_exists_gt W w (fun o => ∑ i ∈ I, (p i).kept o)
    target hw hw1
  simp only [mul_sum]
  rw [sum_comm]
  exact lt_of_lt_of_le hb (sum_le_sum fun i hi => (p i).retained_bound W w hw (hp i hi))

end NTL157

#print axioms NTL157.Pivot.retained_bound
#print axioms NTL157.select_mass
