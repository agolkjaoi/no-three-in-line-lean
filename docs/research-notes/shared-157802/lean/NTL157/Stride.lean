import Mathlib.Data.Real.Basic
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Data.Nat.Log
import Mathlib.Data.Finset.Prod
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
Part D3, the signed-offset sum in the stride variance estimate.
We overcount the gcd by the sum of common divisors. This avoids
enumerating primitive pairs and works for any fixed subset of the line.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Stride

open Finset

def harm (N : ℕ) : ℝ := ∑ d ∈ Icc 1 N, (d : ℝ)⁻¹

/-- The larger absolute coefficient after cancelling a common stride. -/
def denominator (i j : ℤ) : ℕ :=
  max i.natAbs j.natAbs / Nat.gcd i.natAbs j.natAbs

def weight (i j : ℤ) : ℝ :=
  (Nat.gcd i.natAbs j.natAbs : ℝ) / (max i.natAbs j.natAbs : ℕ)

variable {I : Finset ℤ} {N d : ℕ}

/-- Multiples of d lie in two signed lists of length at most ⌊N/d⌋. -/
theorem multiples (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N) (hd : 0 < d) :
    ((I.filter fun i => d ∣ i.natAbs).card : ℝ) * d ≤ 2*N := by
  let A := I.filter fun i => d ∣ i.natAbs
  let index : ℤ → Bool × ℕ := fun i => (decide (i < 0), i.natAbs / d)
  have hc : A.card ≤ (univ ×ˢ Icc 1 (N/d) : Finset (Bool × ℕ)).card := by
    apply card_le_card_of_injOn index
    · intro i hi
      obtain ⟨hm, hv⟩ := mem_filter.mp hi
      obtain ⟨hi₀, hiN⟩ := hI i hm
      refine mem_product.mpr ⟨mem_univ _, mem_Icc.mpr ⟨?_, ?_⟩⟩
      · exact Nat.div_pos (Nat.le_of_dvd hi₀ hv) hd
      · exact Nat.div_le_div_right hiN
    · intro i hi j hj h
      obtain ⟨hs, he⟩ := Prod.mk.inj h
      have hv := Nat.div_mul_cancel (mem_filter.mp hi).2
      have hw := Nat.div_mul_cancel (mem_filter.mp hj).2
      change i.natAbs / d = j.natAbs / d at he
      rw [he, hw] at hv
      change decide (i < 0) = decide (j < 0) at hs
      by_cases hi' : i < 0
      · have hj' : j < 0 := of_decide_eq_true (hs ▸ decide_eq_true hi')
        omega
      · have hj' : ¬j < 0 := of_decide_eq_false (hs ▸ decide_eq_false hi')
        omega
  have hc' : A.card ≤ 2*(N/d) := by simpa [card_product, Nat.card_Icc] using hc
  have h : A.card*d ≤ 2*N := by
    calc
      _ ≤ 2*(N/d)*d := Nat.mul_le_mul_right _ hc'
      _ ≤ _ := by rw [Nat.mul_assoc]; exact Nat.mul_le_mul_left 2 (Nat.div_mul_le_self N d)
  exact_mod_cast h

/-- Charge pairs with |j| ≤ |i| to i. Each divisor of |i| is charged at
most twice because there are at most 2|i|/d eligible signed multiples. -/
private theorem row (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N)
    (i : ℤ) (hi : i ∈ I) :
    (∑ j ∈ I, if j.natAbs ≤ i.natAbs then weight i j else 0) ≤
      ∑ d ∈ Icc 1 N, if d ∣ i.natAbs then (2 : ℝ) else 0 := by
  let J := I.filter (fun j => j.natAbs ≤ i.natAbs)
  let D := (Icc 1 N).filter (fun d => d ∣ i.natAbs)
  obtain ⟨hi₀, hiN⟩ := hI i hi
  have hip : (0 : ℝ) < i.natAbs := by exact_mod_cast hi₀
  have hJ : ∀ j ∈ J, 0 < j.natAbs ∧ j.natAbs ≤ i.natAbs := fun j hj =>
    ⟨(hI j (mem_filter.mp hj).1).1, (mem_filter.mp hj).2⟩
  rw [← sum_filter, ← sum_filter]
  calc
    _ ≤ ∑ j ∈ J, ∑ d ∈ D, if d ∣ j.natAbs then (d : ℝ) / i.natAbs else 0 := by
      refine sum_le_sum fun j hj => ?_
      let g := Nat.gcd i.natAbs j.natAbs
      have hg : g ∈ D := mem_filter.mpr ⟨mem_Icc.mpr
        ⟨Nat.gcd_pos_of_pos_left _ hi₀, (Nat.le_of_dvd hi₀ (Nat.gcd_dvd_left _ _)).trans hiN⟩,
        Nat.gcd_dvd_left _ _⟩
      rw [← sum_filter]
      unfold weight
      rw [max_eq_left (hJ j hj).2]
      exact single_le_sum (f := fun d : ℕ => (d : ℝ) / i.natAbs)
        (fun _ _ => by positivity) (show g ∈ D.filter (fun d => d ∣ j.natAbs) from
          mem_filter.mpr ⟨hg, Nat.gcd_dvd_right _ _⟩)
    _ ≤ _ := by
      rw [sum_comm]
      refine sum_le_sum fun d hd => ?_
      have hm := multiples hJ (mem_Icc.mp (mem_filter.mp hd).1).1
      rw [← sum_filter, sum_const, nsmul_eq_mul, ← mul_div_assoc]
      exact (div_le_iff₀ hip).mpr hm

private theorem triangle (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N) :
    (∑ i ∈ I, ∑ j ∈ I, if j.natAbs ≤ i.natAbs then weight i j else 0) ≤
      4*N*harm N := by
  apply le_trans (sum_le_sum (row hI))
  rw [sum_comm, harm, mul_sum]
  refine sum_le_sum fun d hd => ?_
  have dp : (0 : ℝ) < d := by exact_mod_cast (show 0 < d from (mem_Icc.mp hd).1)
  have hm := multiples hI (mem_Icc.mp hd).1
  rw [← sum_filter, sum_const, nsmul_eq_mul, ← div_eq_mul_inv]
  apply (le_div_iff₀ dp).mpr
  linarith only [hm]

/-- Harmonic bound for all ordered pairs, including the diagonal. -/
theorem harmonic_bound (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N) :
    (∑ i ∈ I, ∑ j ∈ I, weight i j) ≤ 8*N*harm N := by
  let f (i j : ℤ) := if j.natAbs ≤ i.natAbs then weight i j else 0
  have hf : ∀ i j, weight i j ≤ f i j + f j i := by
    intro i j
    have hsym : weight i j = weight j i := by
      unfold weight
      rw [Nat.gcd_comm, max_comm]
    have hnn (i j : ℤ) : 0 ≤ weight i j := by unfold weight; positivity
    rcases le_total i.natAbs j.natAbs with h|h
    · unfold f
      rw [if_pos h]
      exact hsym.le.trans (le_add_of_nonneg_left (by split <;> simp [hnn]))
    · unfold f
      rw [if_pos h]
      exact le_add_of_nonneg_right (by split <;> simp [hnn])
  calc
    _ ≤ ∑ i ∈ I, ∑ j ∈ I, (f i j + f j i) :=
      sum_le_sum fun i _ => sum_le_sum fun j _ => hf i j
    _ ≤ 4*N*harm N + 4*N*harm N := by
      simp only [sum_add_distrib]
      apply add_le_add (triangle hI)
      rw [sum_comm]
      exact triangle hI
    _ = _ := by ring

/-- The dyadic harmonic bound uses only finite sums. -/
private theorem harm_double (m : ℕ) (hm : 0 < m) : harm (m*2) ≤ harm m + 1 := by
  have hsub : Icc 1 m ⊆ Icc 1 (m*2) := Icc_subset_Icc le_rfl (by omega)
  have hcard : (Icc 1 (m*2) \ Icc 1 m).card = m := by
    rw [card_sdiff_of_subset hsub, Nat.card_Icc, Nat.card_Icc]
    omega
  have hm' : (0 : ℝ) < m := by exact_mod_cast hm
  unfold harm
  rw [← sum_sdiff hsub, add_comm]
  apply add_le_add le_rfl
  calc
    _ ≤ ∑ _ ∈ Icc 1 (m*2) \ Icc 1 m, (m : ℝ)⁻¹ := by
      refine sum_le_sum fun d hd => ?_
      simp only [mem_sdiff, mem_Icc] at hd
      have hmd : (m : ℝ) ≤ d := by exact_mod_cast (show m ≤ d by omega)
      simpa only [one_div] using one_div_le_one_div_of_le hm' hmd
    _ = _ := by rw [sum_const, nsmul_eq_mul, hcard, mul_inv_cancel₀ hm'.ne']

theorem harm_log (N : ℕ) : harm N ≤ (Nat.log 2 N : ℝ) + 2 := by
  have hp (k : ℕ) : harm (2^k) ≤ (k : ℝ) + 1 := by
    induction k with
    | zero => simp [harm]
    | succ k ih =>
      rw [pow_succ, Nat.cast_succ]
      exact (harm_double _ (by positivity)).trans (add_le_add_left ih _)
  have hsub : Icc 1 N ⊆ Icc 1 (2^(Nat.log 2 N + 1)) :=
    Icc_subset_Icc le_rfl (Nat.lt_pow_succ_log_self (by decide) N).le
  have hmono : harm N ≤ harm (2^(Nat.log 2 N + 1)) :=
    sum_le_sum_of_subset_of_nonneg hsub fun _ _ _ => by positivity
  apply hmono.trans
  apply (hp _).trans
  rw [Nat.cast_add, Nat.cast_one]
  linarith

theorem denominator_weight {i j : ℤ} (hi : 0 < i.natAbs) :
    (denominator i j : ℝ) * weight i j = 1 := by
  let g := Nat.gcd i.natAbs j.natAbs
  let m := max i.natAbs j.natAbs
  have hd : g ∣ m := by
    unfold m g
    rcases le_total i.natAbs j.natAbs with h|h
    · rw [max_eq_right h]
      exact Nat.gcd_dvd_right _ _
    · rw [max_eq_left h]
      exact Nat.gcd_dvd_left _ _
  have hm : (0 : ℝ) < m := by exact_mod_cast hi.trans_le (le_max_left _ _)
  change ((m/g : ℕ) : ℝ) * ((g : ℝ) / m) = 1
  rw [← mul_div_assoc, ← Nat.cast_mul, Nat.div_mul_cancel hd, div_self hm.ne']


variable {Ω : Type*} {C P : ℝ}

/-- The variance calculation accepts arbitrary finite weights q. In the
application z is centered at each offset, q is the law on slopes, and the
two hypotheses below bound its diagonal and off-diagonal covariances.
Only one-sided bounds are required. -/
theorem variance (W : Finset Ω) (q : Ω → ℝ) (z : ℤ → Ω → ℝ) (u : ℤ → ℝ)
    (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N) (hu : ∀ i ∈ I, 0 ≤ u i ∧ u i ≤ 1)
    (hC : 0 ≤ C) (hP : 0 < P)
    (diag : ∀ i ∈ I, ∑ o ∈ W, q o * (z i o)^2 ≤ C/P)
    (cross : ∀ i ∈ I, ∀ j ∈ I, i ≠ j →
      ∑ o ∈ W, q o * (z i o * z j o) ≤ C / (P * denominator i j)) :
    (∑ o ∈ W, q o * (∑ i ∈ I, u i * z i o)^2) ≤
      (C/P) * (8*N*((Nat.log 2 N : ℝ) + 2)) := by
  have bound (i : ℤ) (hi : i ∈ I) (j : ℤ) (hj : j ∈ I) :
      ∑ o ∈ W, q o * (z i o * z j o) ≤ (C/P) * weight i j := by
    have hpos := (hI i hi).1
    by_cases he : i = j
    · subst j
      have hself : weight i i = 1 := by
        rw [weight, Nat.gcd_self, max_self, div_self]
        exact_mod_cast hpos.ne'
      rw [hself, mul_one]
      simpa only [sq] using diag i hi
    have hd := denominator_weight (j := j) hpos
    have hne : (denominator i j : ℝ) ≠ 0 := by
      intro h
      rw [h, zero_mul] at hd
      exact zero_ne_one hd
    apply (cross i hi j hj he).trans_eq
    apply (div_eq_iff (mul_ne_zero hP.ne' hne)).mpr
    calc
      C = C/P * P := (div_mul_cancel₀ C hP.ne').symm
      _ = C/P * P * ((denominator i j : ℝ) * weight i j) := by rw [hd, mul_one]
      _ = _ := by ring
  calc
    _ = ∑ i ∈ I, ∑ j ∈ I, u i * u j * (∑ o ∈ W, q o * (z i o * z j o)) := by
      simp only [sq, sum_mul, mul_sum]
      rw [sum_comm]
      refine sum_congr rfl fun i _ => ?_
      rw [sum_comm]
      exact sum_congr rfl fun j _ => sum_congr rfl fun o _ => by ring
    _ ≤ ∑ i ∈ I, ∑ j ∈ I, (C/P) * weight i j := by
      refine sum_le_sum fun i hi => sum_le_sum fun j hj => ?_
      have hui := hu i hi
      have huj := hu j hj
      have h1 : u i * u j ≤ 1 :=
        (mul_le_of_le_one_right hui.1 huj.2).trans hui.2
      exact (mul_le_mul_of_nonneg_left (bound i hi j hj) (mul_nonneg hui.1 huj.1)).trans
        (mul_le_of_le_one_left (by unfold weight; positivity) h1)
    _ ≤ _ := by
      simp only [← mul_sum]
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      exact (harmonic_bound hI).trans (mul_le_mul_of_nonneg_left (harm_log N) (by positivity))


/-- Stride variance in terms of marginal and joint pass probabilities.
The variable X may also take intermediate values in [0,1]. The mean μ
is 2/P in the original tests and 4/P in the wider difference tests.
The joint hypothesis is imposed only on distinct signed offsets. -/
theorem pass_variance (W : Finset Ω) (q : Ω → ℝ) (X : ℤ → Ω → ℝ) (u : ℤ → ℝ)
    (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N) (hu : ∀ i ∈ I, 0 ≤ u i ∧ u i ≤ 1)
    (hC : 0 ≤ C) (hP : 0 < P) {μ : ℝ} (hμ : μ ≤ C / P)
    (hq : ∀ o ∈ W, 0 ≤ q o) (hq1 : ∑ o ∈ W, q o = 1)
    (hX : ∀ i ∈ I, ∀ o ∈ W, 0 ≤ X i o ∧ X i o ≤ 1)
    (single : ∀ i ∈ I, ∑ o ∈ W, q o * X i o = μ)
    (joint : ∀ i ∈ I, ∀ j ∈ I, i ≠ j →
      ∑ o ∈ W, q o * (X i o * X j o) ≤ μ^2 + C / (P * denominator i j)) :
    (∑ o ∈ W, q o * ((∑ i ∈ I, u i * X i o) - (∑ i ∈ I, u i) * μ)^2) ≤
      (C/P) * (8*N*((Nat.log 2 N : ℝ) + 2)) := by
  have cent (i : ℤ) (hi : i ∈ I) (j : ℤ) (hj : j ∈ I) :
      (∑ o ∈ W, q o * ((X i o - μ) * (X j o - μ))) =
      (∑ o ∈ W, q o * (X i o * X j o)) - μ^2 := by
    calc
      _ = ∑ o ∈ W, (q o * (X i o * X j o) - μ * (q o * X i o) -
          μ * (q o * X j o) + μ^2 * q o) := sum_congr rfl fun _ _ => by ring
      _ = _ := by
        rw [sum_add_distrib, sum_sub_distrib, sum_sub_distrib, ← mul_sum, ← mul_sum,
          ← mul_sum, single i hi, single j hj, hq1]
        ring
  have hz (o : Ω) : (∑ i ∈ I, u i * X i o) - (∑ i ∈ I, u i) * μ =
      ∑ i ∈ I, u i * (X i o - μ) := by
    simp only [mul_sub, sum_sub_distrib, sum_mul]
  simp_rw [hz]
  apply variance W q (fun i o => X i o - μ) u hI hu hC hP
  · intro i hi
    simp only [sq]
    rw [cent i hi i hi]
    have h : (∑ o ∈ W, q o * (X i o * X i o)) ≤ μ := by
      apply le_trans _ (single i hi).le
      exact sum_le_sum fun o ho => mul_le_mul_of_nonneg_left
        (mul_le_of_le_one_right (hX i hi o ho).1 (hX i hi o ho).2) (hq o ho)
    exact (sub_le_self _ (sq_nonneg μ)).trans (h.trans hμ)
  · intro i hi j hj he
    rw [cent i hi j hj]
    linarith only [joint i hi j hj he]

#print axioms NTL157.Stride.pass_variance
#print axioms NTL157.Stride.variance
#print axioms NTL157.Stride.harm_log
#print axioms NTL157.Stride.multiples
#print axioms NTL157.Stride.harmonic_bound

end NTL157.Stride
