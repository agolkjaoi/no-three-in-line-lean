import NTL157.Kernel
import Mathlib.Data.Finset.Max

/-! Part D5. Count the signed ticks that can support two tests with
equal frequency. The bound permits an arbitrary affine offset. -/

set_option autoImplicit false
namespace NTL157.Overlap
open Finset
open scoped Classical

/-- Bound the diameter before rounding the count. This argument applies
to the possible quotients and again to each of their fibers. -/
theorem span_bound {d : ℤ} {R : ℕ} (hd : d ≠ 0) (c : ℤ) (s : Finset ℤ)
    (hs : ∀ z ∈ s, -(R:ℤ) ≤ d*z+c ∧ d*z+c ≤ R) :
    (s.card:ℝ) ≤ 2*(R:ℝ)/d.natAbs + 1 := by
  have hp : 0 < d.natAbs := by omega
  rcases s.eq_empty_or_nonempty with he|hne
  · rw [he, card_empty, Nat.cast_zero]
    positivity
  let lo := s.min' hne
  let hi := s.max' hne
  have hlo : lo ∈ s := s.min'_mem _
  have hhi : hi ∈ s := s.max'_mem _
  have order : lo ≤ hi := s.min'_le _ hhi
  have sub : s ⊆ Icc lo hi := fun z hz => mem_Icc.mpr ⟨s.min'_le _ hz, s.le_max' _ hz⟩
  have hc : (s.card:ℤ) ≤ hi+1-lo := by
    rw [← Int.card_Icc_of_le _ _ (by omega : lo ≤ hi+1)]
    exact_mod_cast card_le_card sub
  have hspan : (d.natAbs:ℤ) * (hi-lo) ≤ 2*R := by
    rw [Int.natCast_natAbs, ← abs_of_nonneg (show 0 ≤ hi-lo by omega), ← abs_mul, mul_sub]
    have h1 := hs lo hlo
    have h2 := hs hi hhi
    rw [abs_le]
    omega
  have hi' : ((s.card:ℤ)-1)*d.natAbs ≤ 2*R := by
    rw [mul_comm]
    exact le_trans (mul_le_mul_of_nonneg_left (by omega : (s.card:ℤ)-1 ≤ hi-lo)
      (by positivity)) hspan
  apply (sub_le_iff_le_add).mp
  apply (le_div_iff₀ (show (0:ℝ) < d.natAbs by positivity)).mpr
  have hr := (Int.cast_le (R := ℝ)).mpr hi'
  simp only [Int.cast_sub, Int.cast_one, Int.cast_mul, Int.cast_ofNat, Int.cast_natCast] at hr
  exact hr

variable {V R G : ℕ} {d : ℤ}

/-- First count all possible quotients, then all ticks per quotient. -/
private theorem product_bound (hd : d ≠ 0) (hg : 0 < G) (c : ℤ) (s : Finset ℤ)
    (hs : s ⊆ Cyclic.ticks V)
    (hit : ∀ z ∈ s, ∃ t : ℤ, -(R:ℤ) ≤ d*z+c-G*t ∧ d*z+c-G*t ≤ R) :
    (s.card:ℝ) ≤ (2*((V:ℝ)*d.natAbs + R)/G+1)*(2*(R:ℝ)/d.natAbs+1) := by
  let f : ℤ → ℤ := fun z => if h : z ∈ s then (hit z h).choose else 0
  have hf (z : ℤ) (hz : z ∈ s) :
      -(R:ℤ) ≤ d*z+c-G*f z ∧ d*z+c-G*f z ≤ R := by
    simp only [f,dif_pos hz]
    exact (hit z hz).choose_spec
  have quo : ((s.image f).card:ℝ) ≤ 2*((V:ℝ)*d.natAbs + R)/G+1 := by
    have h := span_bound (R := V*d.natAbs+R) (show (G:ℤ) ≠ 0 by omega) (-c) (s.image f)
    simp only [Int.natAbs_natCast, Nat.cast_add, Nat.cast_mul] at h
    apply h
    intro t ht
    obtain ⟨z,hz,rfl⟩ := mem_image.mp ht
    have hz' := mem_Ico.mp (hs hz)
    have hdz : |d*z| ≤ (V:ℤ)*d.natAbs := by
      rw [abs_mul,mul_comm,Int.natCast_natAbs]
      exact mul_le_mul_of_nonneg_right (abs_le.mpr (by omega)) (abs_nonneg d)
    rw [abs_le] at hdz
    have hft := hf z hz
    omega
  have fib (t : ℤ) : ((s.filter fun z => f z = t).card:ℝ) ≤ 2*(R:ℝ)/d.natAbs+1 := by
    apply span_bound hd (c - G*t)
    intro z hz
    obtain ⟨hs',rfl⟩ := mem_filter.mp hz
    rw [← add_sub_assoc]
    exact hf z hs'
  calc
    (s.card:ℝ) = ∑ _z ∈ s, (1:ℝ) := by simp
    _ = ∑ t ∈ s.image f, ∑ _z ∈ s.filter (fun z => f z = t), (1:ℝ) :=
      (sum_fiberwise_of_maps_to (g := f) (fun _ hz => mem_image_of_mem _ hz)
        (fun _ => (1:ℝ))).symm
    _ ≤ ∑ _t ∈ s.image f, (2*(R:ℝ)/d.natAbs+1) :=
      sum_le_sum fun t _ => by simpa using fib t
    _ ≤ _ := by
      rw [sum_const,nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right quo (by positivity)

/-- A closed target interval and a half-open pivot interval.
No size condition is imposed on V or on the affine offset c. -/
theorem ticks_bound (hd : d ≠ 0) (hg : 0 < G) (hr : d.natAbs ≤ R) (c : ℤ) :
    (((Cyclic.ticks V).filter fun z => ∃ t : ℤ,
      -(R:ℤ) ≤ d*z+c-G*t ∧ d*z+c-G*t ≤ R).card : ℝ) ≤
      9 * ((V:ℝ)*R/G + (R:ℝ)/d.natAbs) := by
  have hp : 0 < d.natAbs := by omega
  have hd' : (0:ℝ) < d.natAbs := by positivity
  have hg' : (0:ℝ) < G := by positivity
  have hn : 0 ≤ (R:ℝ)/d.natAbs := by positivity
  by_cases h : R ≤ G
  · apply le_trans (product_bound hd hg c _ (filter_subset _ _) (fun _ hz => (mem_filter.mp hz).2))
    have up : 2*((V:ℝ)*d.natAbs + R)/G+1 ≤ 2*((V:ℝ)*d.natAbs)/G+3 := by
      rw [mul_add,add_div]
      have hs : 2*(R:ℝ)/G ≤ 2 := (div_le_iff₀ hg').mpr
        (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr h) (by norm_num))
      linarith only [hs]
    have low : 2*(R:ℝ)/d.natAbs+1 ≤ 3*(R:ℝ)/d.natAbs := by
      have hs : 1 ≤ (R:ℝ)/d.natAbs := (one_le_div hd').mpr (Nat.cast_le.mpr hr)
      rw [mul_div_assoc,mul_div_assoc]
      linarith only [hs]
    apply le_trans (mul_le_mul up low (by positivity) (by positivity))
    calc
      _ = 6*((V:ℝ)*R/G) + 9*((R:ℝ)/d.natAbs) := by field_simp; ring
      _ ≤ _ := by linarith only [show (0:ℝ) ≤ V*(R:ℝ)/G by positivity]
  · have hs : (V:ℝ) ≤ V*(R:ℝ)/G := (le_div_iff₀ hg').mpr
      (mul_le_mul_of_nonneg_left (Nat.cast_le.mpr (le_of_not_ge h)) (by positivity))
    apply le_trans (Nat.cast_le.mpr (card_le_card (filter_subset _ _)))
    rw [Cyclic.card_ticks,Nat.cast_mul,Nat.cast_ofNat]
    linarith only [hs,hn,show (0:ℝ) ≤ V by positivity]

end NTL157.Overlap

#print axioms NTL157.Overlap.span_bound
#print axioms NTL157.Overlap.ticks_bound
