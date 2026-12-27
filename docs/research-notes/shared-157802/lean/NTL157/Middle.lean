import NTL157.MiddleHarmonic
import NTL157.MiddleLog
import NTL157.ExceptionWeight
import NTL157.Atlas

/-! D5. The middle denominator range is paid by its logarithmic length.
The cutoff can depend on arbitrary labels or groups of role pairs. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Middle
open Finset GridLine
open scoped Classical

variable {n J B : ℕ} {S : Finset Code}

/-- Charge the unit weight on the half-open denominator range (J,B].
The upper cutoff need not exceed J, or be smaller than n. -/
theorem sum_unit (hJ : 0 < J) (hv : ∀ c ∈ S, Exceptional.Valid n c)
    (hs : ∀ c ∈ S, J < c.1 ∧ c.1 ≤ B) :
    ∑ _c ∈ S, Exceptional.unit n ≤ 1458 * ((Nat.log 2 (B/J):ℝ) + 1) := by
  let g := fun b : ℕ => if b ∈ Ioc J B then (1:ℝ) else 0
  have hg : ∀ b, 0 ≤ g b := by intro b; unfold g; split <;> norm_num
  have hf (c) (hc : c ∈ S) : Exceptional.unit n ≤ Exceptional.unit n * g c.1 := by
    rw [show g c.1 = 1 from if_pos (mem_Ioc.mpr (hs c hc)),mul_one]
  refine (Exceptional.by_slice hv (fun _ => Exceptional.unit n) (fun b => 2*b)
    g hg hf (fun _ hb => Exceptional.valid_card hv hb)).trans ?_
  let T := (Icc 1 n).filter fun b => b ∈ Ioc J B
  have ht : T ⊆ Ioc J B := fun _ hb => (mem_filter.mp hb).2
  have hh : (∑ b ∈ T, (b:ℝ)⁻¹) ≤ (Nat.log 2 (B/J):ℝ)+1 :=
    (sum_le_sum_of_subset_of_nonneg ht (fun _ _ _ => by positivity)).trans (harmonic hJ B)
  apply le_trans _ (mul_le_mul_of_nonneg_left hh (by norm_num : (0:ℝ) ≤ 1458))
  unfold T
  rw [sum_filter,mul_sum,mul_sum]
  refine sum_le_sum fun b hb => ?_
  have hp : 0 < b := (mem_Icc.mp hb).1
  unfold g
  split
  · field_simp
    norm_num
  · simp

/-- Count each code exactly once in the fiber of its own group. -/
theorem sum_fibers {ι : Type*} [Fintype ι] (τ : Code → ι) (J B : ι → ℕ)
    (hJ : ∀ t, 0 < J t) (hv : ∀ c ∈ S, Exceptional.Valid n c)
    (hs : ∀ c ∈ S, J (τ c) < c.1 ∧ c.1 ≤ B (τ c)) :
    ∑ _c ∈ S, Exceptional.unit n ≤
      ∑ t, 1458 * ((Nat.log 2 (B t / J t):ℝ) + 1) := by
  rw [← sum_fiberwise_of_maps_to (t := univ) (g := τ) (fun _ _ => mem_univ _)]
  refine sum_le_sum fun t _ => sum_unit (hJ t)
    (fun c hc => hv c (mem_filter.mp hc).1) ?_
  intro c hc
  obtain ⟨hm,he⟩ := mem_filter.mp hc
  exact he ▸ hs c hm

end NTL157.Middle

#print axioms NTL157.Middle.sum_unit
#print axioms NTL157.Middle.sum_fibers
