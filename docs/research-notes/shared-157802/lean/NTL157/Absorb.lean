import NTL157.HighRate

/-!
A finite cutoff for D3. It is enough to compare the integer logarithm
with a small power of U. No limit of an order-dependent probability is
used in this argument.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four

variable {n : ℕ} {U W Z : ℝ}

theorem log_bound (h : 3 ≤ U) (size : U^128 = (n:ℝ)) :
    (Nat.log 2 (4*n):ℝ)+2 ≤ U^8 := by
  let d := ⌊U⌋₊
  have hU : 0 < U := by linarith
  have ht : U ≤ (2:ℝ)^d := by
    apply (Nat.lt_floor_add_one U).le.trans
    exact_mod_cast (show d+1 ≤ 2^d from Nat.lt_two_pow_self)
  have h4 : 4*n ≤ 2^(2+d*128) := by
    rw [pow_add, pow_mul]
    apply Nat.mul_le_mul_left 4
    exact_mod_cast (show (n:ℝ) ≤ ((2:ℝ)^d)^128 by
      rw [← size]; exact pow_le_pow_left₀ hU.le ht 128)
  have hl := Nat.log_mono_right (b := 2) h4
  rw [Nat.log_pow (by decide : 1 < 2)] at hl
  have h7 : 132 ≤ U^7 := by
    exact le_trans (by norm_num : (132:ℝ) ≤ 3^7) (pow_le_pow_left₀ (by norm_num) h 7)
  have h0 : (d:ℝ) ≤ U := Nat.floor_le hU.le
  calc
    _ ≤ 2+(d:ℝ)*128+2 := add_le_add_left (by exact_mod_cast hl) _
    _ ≤ 132*U := by linarith
    _ ≤ U^7*U := mul_le_mul_of_nonneg_right h7 hU.le
    _ = U^8 := (pow_succ _ 7).symm

def constant (W Z : ℝ) := (16*1179648/3)*(W+1) + 4096*Z

theorem absorb (h : 3 ≤ U) (size : U^128 = (n:ℝ)) (hz : 0 ≤ Z) :
    16*1179648/3 * (W/U + ((Nat.log 2 (4*n):ℝ)+2)/U^9) +
      4096*Z*((Nat.log 2 n:ℝ)+2)/U^13 ≤ constant W Z / U := by
  have hl := log_bound h size
  have hu : 0 < U := by linarith
  have h1 : 1 ≤ U := by linarith
  have hc : (Nat.log 2 n:ℝ)+2 ≤ U^12 := by
    apply le_trans _ (pow_le_pow_right₀ h1 (by decide : 8 ≤ 12))
    apply le_trans _ hl
    exact add_le_add_left (Nat.cast_le.mpr (Nat.log_mono_right (by omega))) _
  calc
    _ ≤ 16*1179648/3 * (W/U + U^8/U^9) + 4096*Z*U^12/U^13 := by gcongr
    _ = _ := by unfold constant; field_simp

theorem alarm_budget {ε r : ℝ} (he : 0 < ε) (h : 3 ≤ U) (hz : 0 ≤ Z)
    (size : U^128 = (n:ℝ)) (limit : constant W Z / ε ≤ U)
    (risk : r ≤ 16*1179648/3 * (W/U + ((Nat.log 2 (4*n):ℝ)+2)/U^9) +
      4096*Z*((Nat.log 2 n:ℝ)+2)/U^13) : r ≤ ε := by
  apply (risk.trans (absorb h size hz)).trans
  rw [div_le_iff₀ he, mul_comm] at limit
  exact (div_le_iff₀ (by linarith : 0 < U)).mpr limit

end NTL157.Four

#print axioms NTL157.Four.log_bound
#print axioms NTL157.Four.absorb
#print axioms NTL157.Four.alarm_budget
