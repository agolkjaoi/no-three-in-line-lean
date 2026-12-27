import NTL157.HeightSum
import NTL157.Absorb

/-!
# Low-line sums and the table-specific cutoff

At height h the direction count grows like h, cancelling the 1/h
from the span estimate. The finite power bounds then leave a factor
of U⁻² before absorbing the integer logarithm.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.LowSum
open Finset

/-- Sum a per-direction cost linear in the available span. -/
theorem sum_bound {ι : Type} {H n : ℕ} (D : ℕ → Finset ι) (N : ℕ → ι → ℕ)
    (f : ℕ → ι → ℝ) {A : ℝ} (ha : 0 ≤ A)
    (count : ∀ h ∈ Icc 1 H, (D h).card ≤ 8*h)
    (span : ∀ h ∈ Icc 1 H, ∀ i ∈ D h, N h i * h ≤ n)
    (cost : ∀ h ∈ Icc 1 H, ∀ i ∈ D h, f h i ≤ A * N h i) :
    (∑ h ∈ Icc 1 H, ∑ i ∈ D h, f h i) ≤ 8*A*n*H := by
  calc
    _ ≤ ∑ _ ∈ Icc 1 H, 8*A*n := by
      refine sum_le_sum fun h hh => ?_
      have hp : 0 < (h : ℝ) := by exact_mod_cast (show 0 < h from (mem_Icc.mp hh).1)
      calc
        _ ≤ ∑ _ ∈ D h, A * ((n : ℝ)/h) := by
          refine sum_le_sum fun i hi => (cost h hh i hi).trans ?_
          apply mul_le_mul_of_nonneg_left _ ha
          exact (le_div_iff₀ hp).mpr (by exact_mod_cast span h hh i hi)
        _ ≤ (8*(h : ℝ)) * (A * ((n : ℝ)/h)) := by
          rw [sum_const, nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right (by exact_mod_cast count h hh) (by positivity)
        _ = _ := by field_simp
    _ = _ := by
      rw [sum_const, nsmul_eq_mul, Nat.card_Icc, Nat.add_sub_cancel, mul_comm]

/-- Substitute n = U^128, H ≤ U^12 and P ≤ W U^112 in the low-line
alarm bound. The logarithm still appears explicitly. -/
theorem rate {H n : ℕ} {C P W U q : ℝ} (hu : 0 < U) (hP : 0 ≤ P)
    (size : U^128 = (n:ℝ)) (cut : (H:ℝ) ≤ U^12) (hp : P ≤ W*U^112) :
    4*U^2*(8*(2*q^2*(8*C^2*P*((Nat.log 2 n:ℝ)+2)/(n:ℝ)^2))*n*H) ≤
      512*q^2*C^2*W*((Nat.log 2 n:ℝ)+2)/U^2 := by
  have hw : 0 ≤ W := nonneg_of_mul_nonneg_left (hP.trans hp) (by positivity : 0 < U^112)
  calc
    _ ≤ 4*U^2*(8*(2*q^2*(8*C^2*(W*U^112)*((Nat.log 2 n:ℝ)+2)/(n:ℝ)^2))*n*U^12) := by
      gcongr
    _ = _ := by rw [← size]; field_simp; ring

/-- The elementary inequality d+1 ≤ 2^d, applied to the integer part
of U, suffices for a uniform logarithm bound. -/
theorem log_bound {n : ℕ} {U : ℝ} (h : 3 ≤ U) (size : U^128 = (n : ℝ)) :
    (Nat.log 2 n : ℝ) + 2 ≤ 132*U := by
  let d := ⌊U⌋₊
  have hu : 0 ≤ U := by linarith
  have ht : U ≤ (2:ℝ)^d := by
    apply (Nat.lt_floor_add_one U).le.trans
    exact_mod_cast (show d+1 ≤ 2^d from Nat.lt_two_pow_self)
  have hn : n ≤ 2^(d*128) := by
    rw [pow_mul]
    exact_mod_cast (show (n : ℝ) ≤ ((2:ℝ)^d)^128 by
      rw [← size]
      exact pow_le_pow_left₀ hu ht 128)
  have hl := Nat.log_mono_right (b := 2) hn
  rw [Nat.log_pow (by decide : 1 < 2)] at hl
  have hl' : (Nat.log 2 n : ℝ) ≤ (d : ℝ)*128 := by exact_mod_cast hl
  have hd : (d : ℝ) ≤ U := Nat.floor_le hu
  linarith

/-- Absorb the logarithm in any nonnegative multiple of the rate. -/
theorem absorb {n : ℕ} {A U : ℝ} (h : 3 ≤ U) (size : U^128 = (n : ℝ)) (ha : 0 ≤ A) :
    A*((Nat.log 2 n : ℝ)+2)/U^2 ≤ 132*A/U := by
  have hu : 0 < U := by linarith
  calc
    _ ≤ A*(132*U)/U^2 := div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left (log_bound h size) ha) (sq_nonneg U)
    _ = _ := by field_simp

#print axioms sum_bound
#print axioms rate
#print axioms log_bound
#print axioms absorb

end NTL157.LowSum
