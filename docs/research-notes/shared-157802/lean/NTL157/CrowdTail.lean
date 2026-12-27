import NTL157.Doubled
import Mathlib.Data.Int.Interval

/-!
# Tail of the doubled-window hit count

For each slope there are 2 K nonzero signed offsets. At radius 2t the
expected number of hits is 8 K t. A threshold at least twice this mean
allows a single second-moment estimate over the entire fixed range.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Four

open Finset
open scoped Classical

/-- All signed offsets of absolute value between 1 and K. -/
def signed (K : ℕ) : Finset ℤ := (Icc (-(K : ℤ)) K).erase 0

theorem mem_signed {K : ℕ} {i : ℤ} :
    i ∈ signed K ↔ 0 < i.natAbs ∧ i.natAbs ≤ K := by
  simp only [signed, mem_erase, mem_Icc]
  omega

theorem card_signed (K : ℕ) : (signed K).card = 2*K := by
  rw [signed, card_erase_of_mem (mem_Icc.mpr (by omega)), Int.card_Icc]
  omega

/-- At least m signed offsets pass the test of radius 2t at slope y. -/
def excess {M : ℕ} (K m : ℕ) (t : ℝ) (y : ZMod M) : Prop :=
  m ≤ (Doubled.hits (signed K) t y).card

theorem excess_cut {M K m : ℕ} {t : ℝ} {y : ZMod M} (h : excess K m t y) :
    m ≤ 2*K := by
  rw [← card_signed]
  exact h.trans (card_le_card (filter_subset _ _))

/-- The tail estimate with the original half-width k/M. The variance
grid uses 2k ticks, so the doubled interval fits when 4k ≤ M. -/
theorem excess_sum {M K k m : ℕ} [Fact M.Prime]
    (hK : K < M) (hmesh : 8*K ≤ k) (herr : 8*K^2 ≤ M)
    (hk : 0 < k) (hfits : 4*k ≤ M) (hm : 16*(K:ℝ)*((k:ℝ)/M) ≤ (m:ℝ)) :
    (∑ y : ZMod M, if excess K m ((k:ℝ)/M) y then (1:ℝ) else 0) / M * (m:ℝ)^2 ≤
      256 * ((k:ℝ)/M) * ((Nat.log 2 K:ℝ)+2) * K := by
  let t := (k : ℝ)/M
  have hM : 0 < M := (Fact.out : M.Prime).pos
  have width : ((2*k : ℕ) : ℝ) = M*(2*t) := by
    unfold t
    push_cast
    field_simp
  have grid : Variance.Grid M K 1 (2*k) (signed K) (fun _ => 0) (2*t) := by
    refine ⟨fun _ hi => mem_signed.mp hi, fun _ _ => ⟨0, by simp⟩, by decide,
      by unfold t; positivity, width, by omega, hK, ?_, by exact_mod_cast herr⟩
    rw [← width]
    exact_mod_cast (show 8*K ≤ 2*k by omega)
  let f (y : ZMod M) := ∑ i ∈ signed K, (Covariance.ind i 0 (2*t) y - 2*(2*t))
  have hv := Variance.weighted grid (fun _ => 1) (by intro _ _; norm_num)
  simp only [one_mul] at hv
  have he (y : ZMod M) : f y = ((Doubled.hits (signed K) t y).card : ℝ) - 8*K*t := by
    unfold f Doubled.hits Covariance.ind
    rw [sum_sub_distrib, sum_boole, sum_const, nsmul_eq_mul, card_signed]
    push_cast
    ring
  have hs : (∑ y : ZMod M, if excess K m t y then (1 : ℝ) else 0) * (m : ℝ)^2 ≤
      4 * ∑ y : ZMod M, (f y)^2 := by
    rw [sum_mul, mul_sum]
    refine sum_le_sum fun y _ => ?_
    by_cases h : excess K m t y
    · rw [if_pos h, one_mul]
      have hy : (m : ℝ) ≤ (Doubled.hits (signed K) t y).card := Nat.cast_le.mpr h
      have hhalf : (m : ℝ) ≤ 2 * f y := by
        rw [he]
        change 16*(K : ℝ)*t ≤ (m : ℝ) at hm
        linarith only [hm, hy]
      apply (pow_le_pow_left₀ (by positivity) hhalf 2).trans_eq
      ring
    · rw [if_neg h, zero_mul]
      positivity
  calc
    _ ≤ 4 * ((∑ y : ZMod M, (f y)^2) / M) := by
      rw [div_mul_eq_mul_div, ← mul_div_assoc]
      exact div_le_div_of_nonneg_right hs (Nat.cast_nonneg M)
    _ ≤ 4 * (4*(2*t) * (8*K*((Nat.log 2 K : ℝ)+2))) :=
      mul_le_mul_of_nonneg_left hv (by norm_num)
    _ = _ := by unfold t; ring

#print axioms mem_signed
#print axioms excess_cut
#print axioms excess_sum

end NTL157.Four
