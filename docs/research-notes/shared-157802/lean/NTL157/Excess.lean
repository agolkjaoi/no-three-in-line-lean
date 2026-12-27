import Mathlib.Algebra.Order.BigOperators.Ring.Finset
import Mathlib.Data.Fintype.Prod
import Mathlib.Algebra.Group.Prod
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Linarith

/-!
# Conditioning the positive excess, Part D4

Cauchy--Schwarz on the retained forms gives a factor 9/2 in the
*squared* conditional estimate. Off the parallel classes a translation
of the three polynomial coefficients makes the mixed moment vanish.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Excess
open Finset
open scoped Classical

variable {Ω ι : Type*}

/-- Only the error is restricted to the event A. The leading threshold t is
unchanged. This unnormalized estimate does not require a nonempty event. -/
theorem excess_sq {A T : Finset Ω} (hA : A ⊆ T)
    (S : Ω → ℝ) {μ t : ℝ} (hμ : μ ≤ t) :
    (∑ q ∈ A, max (S q - t) 0)^2 ≤ A.card * ∑ q ∈ T, (S q - μ)^2 := by
  have h := sum_mul_sq_le_sq_mul_sq A (fun _ => (1 : ℝ)) (fun q => max (S q - t) 0)
  simp only [one_mul, one_pow, sum_const, nsmul_eq_mul, mul_one] at h
  apply h.trans
  apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
  refine (sum_le_sum ?_).trans (sum_le_sum_of_subset_of_nonneg hA
    (fun q _ _ => sq_nonneg (S q - μ)))
  intro q _
  rcases le_total (S q - t) 0 with hl | hr
  · rw [max_eq_right hl, zero_pow (by decide : 2 ≠ 0)]
    exact sq_nonneg _
  · rw [max_eq_left hr]
    exact pow_le_pow_left₀ hr (sub_le_sub_left hμ _) _

/-- In applications T comprises all forms, A the anisotropic ones, and v
bounds the unconditional variance about μ. -/
theorem conditioned_excess {A T : Finset Ω} (hA : A ⊆ T)
    (hpos : 0 < A.card) (hd : 2 * T.card ≤ 9 * A.card)
    (S : Ω → ℝ) {μ t v : ℝ} (hμ : μ ≤ t) (hv : 0 ≤ v)
    (hvar : ∑ q ∈ T, (S q - μ)^2 ≤ T.card * v) :
    2 * ((∑ q ∈ A, max (S q - t) 0) / A.card)^2 ≤ 9 * v := by
  have hp : (0 : ℝ) < A.card := by exact_mod_cast hpos
  have hd' : 2 * (T.card : ℝ) ≤ 9 * (A.card : ℝ) := by exact_mod_cast hd
  rw [div_pow, ← mul_div_assoc, div_le_iff₀ (pow_pos hp _)]
  calc
    _ ≤ 2 * ((A.card : ℝ) * ((T.card : ℝ) * v)) :=
      mul_le_mul_of_nonneg_left
        ((excess_sq hA S hμ).trans (mul_le_mul_of_nonneg_left hvar hp.le))
        (by norm_num)
    _ = A.card * (2 * (T.card : ℝ)) * v := by ring
    _ ≤ A.card * (9 * (A.card : ℝ)) * v :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left hd' hp.le) hv
    _ = _ := by ring

/-- Parallel partners P i may contain i itself and any repeated residue.
The hypotheses use unnormalized first and mixed moments. Only row sums of
the nonnegative factors over P i need a pointwise cap B. -/
theorem parallel_variance (T : Finset Ω) (I : Finset ι) (P : ι → Finset ι)
    (F : ι → Ω → ℝ) (m : ι → ℝ) (B : ℝ)
    (hP : ∀ i ∈ I, P i ⊆ I)
    (hF : ∀ i ∈ I, ∀ q ∈ T, 0 ≤ F i q)
    (hm : ∀ i ∈ I, 0 ≤ m i)
    (hmean : ∀ i ∈ I, ∑ q ∈ T, F i q = T.card * m i)
    (hoff : ∀ i ∈ I, ∀ j ∈ I, j ∉ P i →
      ∑ q ∈ T, F i q * (F j q - m j) = 0)
    (hB : ∀ i ∈ I, ∀ q ∈ T, ∑ j ∈ P i, F j q ≤ B) :
    ∑ q ∈ T, ((∑ i ∈ I, F i q) - ∑ i ∈ I, m i)^2 ≤
      T.card * (B * ∑ i ∈ I, m i) := by
  let S q := ∑ i ∈ I, F i q
  let M := ∑ i ∈ I, m i
  have hsum : ∑ q ∈ T, S q = T.card * M := by
    unfold S M
    rw [sum_comm, mul_sum]
    exact sum_congr rfl hmean
  have hzero : ∑ q ∈ T, (S q - M) = 0 := by
    rw [sum_sub_distrib, hsum, sum_const, nsmul_eq_mul, sub_self]
  have hrow (i : ι) (hi : i ∈ I) :
      ∑ q ∈ T, F i q * (S q - M) ≤ B * (T.card * m i) := by
    calc
      _ = ∑ j ∈ I, ∑ q ∈ T, F i q * (F j q - m j) := by
        rw [sum_comm (s := I)]
        exact sum_congr rfl fun q _ => by rw [← mul_sum, sum_sub_distrib]
      _ = ∑ j ∈ P i, ∑ q ∈ T, F i q * (F j q - m j) :=
        (sum_subset (hP i hi) (hoff i hi)).symm
      _ ≤ ∑ q ∈ T, B * F i q := by
        rw [sum_comm]
        refine sum_le_sum fun q hq => ?_
        rw [← mul_sum, mul_comm B, sum_sub_distrib]
        exact mul_le_mul_of_nonneg_left
          ((sub_le_self _ (sum_nonneg fun j hj => hm j (hP i hi hj))).trans
            (hB i hi q hq)) (hF i hi q hq)
      _ = _ := by rw [← mul_sum, hmean i hi]
  calc
    _ = ∑ q ∈ T, (S q * (S q - M) - M * (S q - M)) :=
      sum_congr rfl fun q _ => by change (S q - M)^2 = _; ring
    _ = ∑ q ∈ T, S q * (S q - M) := by
      rw [sum_sub_distrib, ← mul_sum, hzero, mul_zero, sub_zero]
    _ = ∑ i ∈ I, ∑ q ∈ T, F i q * (S q - M) := by
      rw [sum_comm (s := I)]
      exact sum_congr rfl fun q _ => by rw [← sum_mul]
    _ ≤ ∑ i ∈ I, B * (T.card * m i) := sum_le_sum hrow
    _ = _ := by rw [← mul_sum, ← mul_sum, mul_left_comm]

/-! ## Evaluations of binary quadratic forms over an arbitrary finite field -/

abbrev Form (K : Type*) := K × K × K

variable {K : Type*} [Field K]

def eval (q : Form K) (v : K × K) : K :=
  q.1 * v.1^2 + q.2.1 * v.1 * v.2 + q.2.2 * v.2^2

def det (v u : K × K) : K := v.1*u.2 - v.2*u.1

/-- Add the polynomial x ↦ r · det(x,u)² to the three coefficients. -/
def shift (u : K × K) (r : K) : Form K :=
  (r*u.2^2, -2*r*u.1*u.2, r*u.1^2)

lemma eval_shift (q : Form K) (u v : K × K) (r : K) :
    eval (q + shift u r) v = eval q v + r * det v u ^ 2 := by
  simp only [eval, shift, det, Prod.fst_add, Prod.snd_add]
  ring

lemma right_add_bijective {G : Type*} [AddGroup G] (d : G) :
    Function.Bijective (fun x : G => x + d) :=
  ⟨fun _ _ h => add_right_cancel h, fun x => ⟨x-d, sub_add_cancel x d⟩⟩

variable [Fintype K]

/-- Change the second evaluation alone by t. This argument works in
characteristic two as well. Anisotropy is not imposed in this sum. -/
theorem mixed_zero {v u : K × K} (hd : det v u ≠ 0)
    (g f : K → ℝ) (hf : ∑ t, f t = 0) :
    ∑ q : Form K, g (eval q u) * f (eval q v) = 0 := by
  have hshift (t : K) :
      (∑ q : Form K, g (eval q u) * f (eval q v + t)) =
        ∑ q : Form K, g (eval q u) * f (eval q v) := by
    refine Fintype.sum_bijective _ (right_add_bijective (shift u (t / det v u ^ 2)))
      _ _ fun q => ?_
    have hu : det u u = 0 := by unfold det; ring
    rw [eval_shift, eval_shift, hu, div_mul_cancel₀ t (pow_ne_zero 2 hd)]
    simp
  have he : (Fintype.card K : ℝ) * (∑ q : Form K, g (eval q u) * f (eval q v)) = 0 := by
    calc
      _ = ∑ _t : K, ∑ q : Form K, g (eval q u) * f (eval q v) := by simp
      _ = ∑ t : K, ∑ q : Form K, g (eval q u) * f (eval q v + t) :=
        sum_congr rfl fun t _ => (hshift t).symm
      _ = 0 := by
        rw [sum_comm]
        refine sum_eq_zero fun q _ => ?_
        have hq : ∑ t : K, f (eval q v + t) = 0 := by
          rw [← hf]
          exact Fintype.sum_bijective _ (right_add_bijective (eval q v)) _ _
            fun t => congrArg f (add_comm _ _)
        rw [← mul_sum, hq, mul_zero]
  have hpos : (0 : ℝ) < Fintype.card K := by
    exact_mod_cast Fintype.card_pos (α := K)
  exact (mul_eq_zero.mp he).resolve_left hpos.ne'

omit [Fintype K] in
lemma complementary_vector {v : K × K} (hv : v ≠ 0) : ∃ u, det v u ≠ 0 := by
  by_cases h : v.1 = 0
  · have h' : v.2 ≠ 0 := fun hz => hv (Prod.ext h hz)
    exact ⟨(1, 0), by simp [det, h']⟩
  · exact ⟨(0, 1), by simp [det, h]⟩

theorem eval_mean {v : K × K} (hv : v ≠ 0) (f : K → ℝ) {ν : ℝ}
    (hf : ∑ t, f t = (Fintype.card K : ℝ) * ν) :
    ∑ q : Form K, f (eval q v) = (Fintype.card (Form K) : ℝ) * ν := by
  obtain ⟨u, hd⟩ := complementary_vector hv
  have hz : ∑ t, (f t - ν) = 0 := by simp [sum_sub_distrib, hf]
  have h := mixed_zero hd (fun _ => 1) (fun t => f t - ν) hz
  simpa [sum_sub_distrib, sub_eq_zero] using h

def weighted (I : Finset ι) (w : ι → ℝ) (v : ι → K × K) (f : K → ℝ)
    (q : Form K) : ℝ :=
  ∑ i ∈ I, w i * f (eval q (v i))

/-- The cap counts all indices j with v j parallel to v i, including repetitions.
In the application it follows from a box bound and the square-map multiplicities. -/
theorem form_variance (I : Finset ι) (w : ι → ℝ) (v : ι → K × K)
    (f : K → ℝ) {ν B : ℝ}
    (hw : ∀ i ∈ I, 0 ≤ w i) (hv : ∀ i ∈ I, v i ≠ 0)
    (hf : ∀ t, 0 ≤ f t) (hν : 0 ≤ ν) (hmean : ∑ t, f t = (Fintype.card K : ℝ) * ν)
    (hB : ∀ i ∈ I, ∀ q : Form K,
      ∑ j ∈ I with det (v j) (v i) = 0, w j * f (eval q (v j)) ≤ B) :
    ∑ q : Form K, (weighted I w v f q - (∑ i ∈ I, w i) * ν)^2 ≤
      (Fintype.card (Form K) : ℝ) * (B * ((∑ i ∈ I, w i) * ν)) := by
  let P (i : ι) := I.filter (fun j => det (v j) (v i) = 0)
  let F (i : ι) (q : Form K) := w i * f (eval q (v i))
  have hm (i : ι) (hi : i ∈ I) : ∑ q, F i q =
      (univ : Finset (Form K)).card * (w i * ν) := by
    unfold F
    rw [← mul_sum, eval_mean (hv i hi) f hmean, card_univ, mul_left_comm]
  have hoff (i : ι) (_hi : i ∈ I) (j : ι) (hj : j ∈ I) (h : j ∉ P i) :
      ∑ q, F i q * (F j q - w j * ν) = 0 := by
    have hd : det (v j) (v i) ≠ 0 := fun he => h (mem_filter.mpr ⟨hj, he⟩)
    have hz : ∑ t, (f t - ν) = 0 := by simp [sum_sub_distrib, hmean]
    have hh := mixed_zero hd f (fun t => f t - ν) hz
    calc
      _ = (w i * w j) * ∑ q : Form K, f (eval q (v i)) * (f (eval q (v j)) - ν) := by
        rw [mul_sum]
        exact sum_congr rfl fun q _ => by unfold F; ring
      _ = 0 := by rw [hh, mul_zero]
  have h := parallel_variance univ I P F (fun i => w i * ν) B
    (fun i _ => filter_subset _ _) (fun i hi q _ => mul_nonneg (hw i hi) (hf _))
    (fun i hi => mul_nonneg (hw i hi) hν) hm hoff (fun i hi q _ => hB i hi q)
  simpa only [weighted, F, card_univ, sum_mul] using h

/-- The reset is only for the unconditional calculation. On the event A the
original f is charged without modification. The final factor 9/2 multiplies
the variance and never the threshold. -/
theorem form_excess (I : Finset ι) (w : ι → ℝ) (v : ι → K × K)
    (f : K → ℝ) (A : Finset (Form K)) {ν τ B : ℝ}
    (hw : ∀ i ∈ I, 0 ≤ w i) (hv : ∀ i ∈ I, v i ≠ 0)
    (hf : ∀ t, 0 ≤ f t) (hν : 0 ≤ ν) (hτ : ν ≤ τ) (hb : 0 ≤ B)
    (hmean : ∑ t, (if t = 0 then 0 else f t) = (Fintype.card K : ℝ) * ν)
    (hA : ∀ q ∈ A, ∀ i ∈ I, eval q (v i) ≠ 0)
    (hd : 2 * Fintype.card (Form K) ≤ 9 * A.card)
    (hB : ∀ i ∈ I, ∀ q : Form K, ∑ j ∈ I with det (v j) (v i) = 0,
        w j * (if eval q (v j) = 0 then 0 else f (eval q (v j))) ≤ B) :
    2 * ((∑ q ∈ A, max (weighted I w v f q - (∑ i ∈ I, w i) * τ) 0) / A.card)^2 ≤
      9 * (B * ((∑ i ∈ I, w i) * ν)) := by
  let g := fun t => if t = 0 then 0 else f t
  have hg (t : K) : 0 ≤ g t := by unfold g; split <;> simp [hf]
  have hs : 0 ≤ ∑ i ∈ I, w i := sum_nonneg hw
  have hp : 0 < A.card := by
    have := Fintype.card_pos (α := Form K)
    omega
  have hvar := form_variance I w v g hw hv hg hν hmean hB
  have eq (q : Form K) (hq : q ∈ A) :
      weighted I w v f q = weighted I w v g q := by
    exact sum_congr rfl fun i hi => by simp [g, hA q hq i hi]
  have he := conditioned_excess (subset_univ A) hp (by simpa using hd)
    (weighted I w v g) (mul_le_mul_of_nonneg_left hτ hs) (mul_nonneg hb (mul_nonneg hs hν))
    (by simpa using hvar)
  have hswap : (∑ q ∈ A, max (weighted I w v f q - (∑ i ∈ I, w i) * τ) 0) =
      ∑ q ∈ A, max (weighted I w v g q - (∑ i ∈ I, w i) * τ) 0 :=
    sum_congr rfl fun q hq => by rw [eq q hq]
  rwa [hswap]

end NTL157.Excess

#print axioms NTL157.Excess.conditioned_excess
#print axioms NTL157.Excess.parallel_variance
#print axioms NTL157.Excess.mixed_zero
#print axioms NTL157.Excess.eval_mean
#print axioms NTL157.Excess.form_variance
#print axioms NTL157.Excess.form_excess
