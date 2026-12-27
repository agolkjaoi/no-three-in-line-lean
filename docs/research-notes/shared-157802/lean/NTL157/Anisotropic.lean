import NTL157.Excess
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Data.Fintype.BigOperators

/-!
# Exact counting for the anisotropic draw

For each nonzero first coefficient a and arbitrary b, the forbidden constant
terms are values of t ↦ -(a t² + b t). Reflection about -b/(2a) pairs all
arguments except the center. We count the fibers and supply the resulting
event and its probability bound to the conditional estimate in Excess.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Anisotropic
open NTL157.Excess Finset
open scoped Classical

variable {K : Type*} [Field K]

def good (q : Form K) : Prop := ∀ v : K × K, v ≠ 0 → eval q v ≠ 0

def badValue (a b t : K) := -(a*t^2 + b*t)

/-- All nonzero vectors with second coordinate nonzero reduce to (t,1).
The first axis contributes exactly the leading coefficient condition. -/
theorem good_iff (a b c : K) :
    good (a, b, c) ↔ a ≠ 0 ∧ ∀ t, badValue a b t ≠ c := by
  constructor
  · intro h
    refine ⟨by simpa [eval] using h (1, 0) (by simp), ?_⟩
    intro t ht
    have hv := h (t, 1) (by simp)
    apply hv
    rw [← ht]
    simp [eval, badValue]
  · rintro ⟨ha, h⟩ ⟨x, y⟩ hv he
    change a*x^2 + b*x*y + c*y^2 = 0 at he
    by_cases hy : y = 0
    · have hx : x ≠ 0 := fun heq => hv (Prod.ext heq hy)
      simp [hy, ha, hx] at he
    let t := x / y
    have ht : t*y = x := div_mul_cancel₀ _ hy
    have hz : (badValue a b t - c)*y^2 = 0 := by
      calc
        _ = -(a*x^2 + b*x*y + c*y^2) := by rw [← ht]; unfold badValue; ring
        _ = 0 := by rw [he, neg_zero]
    exact h t (sub_eq_zero.mp ((mul_eq_zero.mp hz).resolve_right (pow_ne_zero 2 hy)))

variable [Fintype K]

/-- Twice the number of forbidden constants equals the field size plus one. -/
theorem bad_card (h2 : (2 : K) ≠ 0) {a : K} (ha : a ≠ 0) (b : K) :
    2 * (univ.image (badValue a b)).card = Fintype.card K + 1 := by
  let f := badValue a b
  let u := -b / (2*a)
  have hb : b = -(2*a*u) := by
    rw [mul_comm _ u, show u * (2 * a) = -b from div_mul_cancel₀ _ (mul_ne_zero h2 ha)]
    simp
  have hpair (x : K) :
      (univ.filter fun y => f y = f x) = {x, 2*u - x} := by
    ext y
    have he : f y - f x = -a * ((y-x)*(y-(2*u-x))) := by
      unfold f badValue
      rw [hb]
      ring
    simp only [mem_filter, mem_univ, true_and, mem_insert, mem_singleton]
    rw [← sub_eq_zero, he]
    simp only [mul_eq_zero, neg_eq_zero, ha, false_or, sub_eq_zero]
  let bad := univ.image f
  have hu : f u ∈ bad := mem_image_of_mem f (mem_univ _)
  have hfix : (univ.filter fun y => f y = f u).card = 1 := by
    rw [hpair, show 2*u-u=u by ring]
    simp
  have hother (z : K) (hz : z ∈ bad.erase (f u)) :
      (univ.filter fun y => f y = z).card = 2 := by
    obtain ⟨hz', hz⟩ := mem_erase.mp hz
    obtain ⟨x, _, rfl⟩ := mem_image.mp hz
    rw [hpair]
    apply card_pair
    intro hx
    have he : 2*x = 2*u := by
      rw [two_mul]
      exact (eq_sub_iff_add_eq.mp hx)
    exact hz' (congrArg f (mul_left_cancel₀ h2 he))
  have hc := card_eq_sum_card_image f univ
  rw [card_univ, ← add_sum_erase bad _ hu, hfix, sum_congr rfl hother,
    sum_const, smul_eq_mul, card_erase_of_mem hu] at hc
  change 2 * bad.card = _
  have hpos := card_pos.mpr ⟨_, hu⟩
  omega

def constants (a b : K) : Finset K := univ.filter (fun c => good (a,b,c))

variable (K) in
def forms : Finset (Form K) := univ.filter good

lemma constant_card (h2 : (2 : K) ≠ 0) {a : K} (ha : a ≠ 0) (b : K) :
    2 * (constants a b).card = Fintype.card K - 1 := by
  have he : constants a b = univ \ univ.image (badValue a b) := by
    ext c
    simp [constants, good_iff, ha]
  rw [he, card_sdiff_of_subset (subset_univ _), card_univ]
  have := bad_card h2 ha b
  omega

/-- Exact count over the full three-coefficient space. -/
theorem forms_card (h2 : (2 : K) ≠ 0) :
    2 * (forms K).card = Fintype.card K * (Fintype.card K - 1) * (Fintype.card K - 1) := by
  have hsum : (forms K).card = ∑ a : K, ∑ b : K, (constants a b).card := by
    simp only [forms, constants, card_eq_sum_ones, sum_filter, Fintype.sum_prod_type]
  have hz (b : K) : constants 0 b = ∅ := by
    ext c
    simp [constants, good_iff]
  rw [hsum, ← add_sum_erase univ _ (mem_univ (0 : K))]
  simp only [hz, card_empty, sum_const_zero, zero_add]
  rw [mul_sum]
  calc
    _ = ∑ _a ∈ univ.erase (0 : K), ∑ _b : K, (Fintype.card K - 1) := by
      refine sum_congr rfl fun a ha => ?_
      rw [mul_sum]
      exact sum_congr rfl fun b _ => constant_card h2 (mem_erase.mp ha).1 b
    _ = _ := by
      rw [sum_const, sum_const, card_erase_of_mem (mem_univ _), card_univ, smul_eq_mul,
        smul_eq_mul]
      ring

lemma three_le_card (h2 : (2 : K) ≠ 0) : 3 ≤ Fintype.card K := by
  have hneg : (1 : K) ≠ -1 := by
    intro h
    apply h2
    calc
      (2 : K) = 1 + 1 := one_add_one_eq_two.symm
      _ = 0 := eq_neg_iff_add_eq_zero.mp h
  have h3 : ({(0 : K), 1, -1} : Finset K).card = 3 := by
    rw [card_insert_of_notMem (by simp), card_pair hneg]
  exact h3 ▸ card_le_univ ({(0 : K), 1, -1} : Finset K)

/-- The probability of retaining a form is at least 2/9, uniformly in K. -/
theorem forms_density (h2 : (2 : K) ≠ 0) :
    2 * Fintype.card (Form K) ≤ 9 * (forms K).card := by
  have h := three_le_card h2
  have hn : 2 * Fintype.card K ≤ 3 * (Fintype.card K - 1) := by omega
  have hmul := Nat.mul_le_mul_left (Fintype.card K) (Nat.mul_le_mul hn hn)
  have hform := forms_card h2
  have he : 2 * (2 * Fintype.card (Form K)) ≤ 9 * (2 * (forms K).card) := by
    rw [hform]
    simp only [Form, Fintype.card_prod]
    linarith only [hmul]
  omega

theorem eval_ne_zero {q : Form K} (hq : q ∈ forms K)
    {v : K × K} (hv : v ≠ 0) : eval q v ≠ 0 :=
  (mem_filter.mp hq).2 v hv

/-! ## The single-direction law used in D3 -/

def scale (a : K) (q : Form K) : Form K := (a*q.1, a*q.2.1, a*q.2.2)

omit [Fintype K] in
lemma eval_scale (a : K) (q : Form K) (v : K × K) :
    eval (scale a q) v = a * eval q v := by
  simp only [scale, eval]
  ring

lemma scale_mem {q : Form K} {a : K} (ha : a ≠ 0) (hq : q ∈ forms K) :
    scale a q ∈ forms K := by
  refine mem_filter.mpr ⟨mem_univ _, fun v hv => ?_⟩
  rw [eval_scale]
  exact mul_ne_zero ha (eval_ne_zero hq hv)

omit [Fintype K] in
lemma scale_cancel (q : Form K) {a : K} (ha : a ≠ 0) :
    scale a⁻¹ (scale a q) = q := by
  simp [scale, ha]

lemma equal_fibers (v : K × K) {s t : K} (hs : s ≠ 0) (ht : t ≠ 0) :
    ((forms K).filter fun q => eval q v = s).card =
      ((forms K).filter fun q => eval q v = t).card := by
  let a := t/s
  have ha : a ≠ 0 := div_ne_zero ht hs
  have hst : a * s = t := div_mul_cancel₀ _ hs
  refine card_bij' (fun q _ => scale a q) (fun q _ => scale a⁻¹ q) ?_ ?_
    (fun q _ => scale_cancel q ha)
    (fun q _ => by simpa using scale_cancel q (inv_ne_zero ha))
  · intro q hq
    obtain ⟨h, he⟩ := mem_filter.mp hq
    exact mem_filter.mpr ⟨scale_mem ha h, by rw [eval_scale, he, hst]⟩
  · intro q hq
    obtain ⟨h, he⟩ := mem_filter.mp hq
    exact mem_filter.mpr ⟨scale_mem (inv_ne_zero ha) h, by
      rw [eval_scale, he, ← hst, inv_mul_cancel_left₀ ha]⟩

/-- Conditioned on anisotropy, evaluation at any nonzero vector is uniform
on the nonzero field elements. This count has no division by a cardinality. -/
theorem uniform_eval {v : K × K} (hv : v ≠ 0) {s : K} (hs : s ≠ 0) :
    (forms K).card =
      (Fintype.card K - 1) * ((forms K).filter fun q => eval q v = s).card := by
  have hm : (forms K : Set (Form K)).MapsTo (fun q => eval q v) (univ.erase (0 : K)) :=
    fun _ h => mem_erase.mpr ⟨eval_ne_zero h hv, mem_univ _⟩
  calc
    _ = ∑ t ∈ univ.erase (0 : K), ((forms K).filter fun q => eval q v = t).card :=
      card_eq_sum_card_fiberwise hm
    _ = ∑ _t ∈ univ.erase (0 : K), ((forms K).filter fun q => eval q v = s).card :=
      sum_congr rfl fun t ht => equal_fibers v (mem_erase.mp ht).1 hs
    _ = _ := by rw [sum_const, smul_eq_mul, card_erase_of_mem (mem_univ _), card_univ]

/-! ## The D4 bound with the actual event and the two exact means -/

def mean (f : K → ℝ) : ℝ := (∑ t, f t) / Fintype.card K

def reset (f : K → ℝ) (t : K) : ℝ := if t = 0 then 0 else f t

/-- All field-count inputs to the positive-excess estimate are discharged.
Only nonnegative data, nonzero vectors and the parallel-row bound remain. -/
theorem anisotropic_excess {ι : Type*} (h2 : (2 : K) ≠ 0)
    (I : Finset ι) (w : ι → ℝ) (v : ι → K × K) (f : K → ℝ) {B : ℝ}
    (hw : ∀ i ∈ I, 0 ≤ w i) (hv : ∀ i ∈ I, v i ≠ 0)
    (hf : ∀ t, 0 ≤ f t) (hb : 0 ≤ B)
    (hB : ∀ i ∈ I, ∀ q : Form K, ∑ j ∈ I with det (v j) (v i) = 0,
        w j * reset f (eval q (v j)) ≤ B) :
    2 * ((∑ q ∈ forms K, max (weighted I w v f q - (∑ i ∈ I, w i) * mean f) 0)
      / (forms K).card)^2 ≤ 9 * (B * ((∑ i ∈ I, w i) * mean (reset f))) := by
  have hp : (0 : ℝ) < Fintype.card K := by exact_mod_cast Fintype.card_pos (α := K)
  have hν : 0 ≤ mean (reset f) := by
    refine div_nonneg (sum_nonneg fun t _ => ?_) hp.le
    unfold reset
    split <;> simp [hf]
  have hτ : mean (reset f) ≤ mean f := by
    refine div_le_div_of_nonneg_right (sum_le_sum fun t _ => ?_) hp.le
    unfold reset
    split <;> simp [hf]
  have he : ∑ t, reset f t = (Fintype.card K : ℝ) * mean (reset f) := by
    unfold mean
    rw [mul_div_cancel₀ _ hp.ne']
  exact form_excess I w v f (forms K) hw hv hf hν hτ hb he
    (fun _ hq i hi => eval_ne_zero hq (hv i hi)) (forms_density h2) hB

end NTL157.Anisotropic

#print axioms NTL157.Anisotropic.good_iff
#print axioms NTL157.Anisotropic.bad_card
#print axioms NTL157.Anisotropic.forms_card
#print axioms NTL157.Anisotropic.forms_density
#print axioms NTL157.Anisotropic.eval_ne_zero
#print axioms NTL157.Anisotropic.uniform_eval
#print axioms NTL157.Anisotropic.anisotropic_excess
