import NTL157.TunePowerBase
import NTL157.Envelope

/-! Compare the modulus, window and retirement scales in the integer
units of the role table. A 128th root is exactly 46875000000 units. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

variable {n : ℕ} {U : ℝ}

def powMod (n : ℕ) (r : Table.Role) := power n (6*Table.modulus r)

theorem powWidth_le_powMod (hn : 1 ≤ n) (v : Table.Role) :
    powWidth n v ≤ powMod n v := by
  rw [width_eq]
  exact power_mono hn (Nat.mul_le_mul_left _ (Table.data v).2.2.1)

theorem root_tick (hu : 0 < U) (hroot : U^128 = (n:ℝ)) :
    power n 46875000000 = U := by
  unfold power
  rw [← hroot, ← Real.rpow_natCast_mul hu.le]
  norm_num [Table.F]

theorem powMod_le_width_mul (hn : 1 ≤ n) (hu : 0 < U)
    (hroot : U^128 = (n:ℝ)) (v : Table.Role) :
    powMod n v ≤ powWidth n v * U^8 := by
  have ht := Table.data v
  rw [width_eq,← root_tick hu hroot,← power_mul]
  have hs (e f : ℕ) : power n e * power n f = power n (e+f) := by
    unfold power
    rw [Nat.cast_add,add_div,Real.rpow_add_of_nonneg (by positivity) (by positivity)
      (by positivity)]
  rw [hs]
  apply power_mono hn
  omega

theorem powWidth_sq_le (hn : 1 ≤ n) (hu : 0 < U)
    (hroot : U^128 = (n:ℝ)) (v : Table.Role) :
    powWidth n v ^ 2 ≤ U^112 := by
  have ht := Table.data v
  rw [width_eq,← root_tick hu hroot,← power_mul,← power_mul]
  apply power_mono hn
  omega

theorem powMod_mul_width (v : Table.Role) :
    powMod n v * powWidth n v = (n:ℝ)^(1-Table.alpha v) := by
  unfold powMod powWidth power
  rw [← Real.rpow_add_of_nonneg (by positivity) (by positivity) (by positivity)]
  congr 1
  unfold Table.alpha Table.F
  push_cast
  ring

theorem powMod_mul_width_le (hn : 1 ≤ n) (v : Table.Role) :
    powMod n v * powWidth n v ≤ (n:ℝ) := by
  rw [powMod_mul_width]
  exact (Real.rpow_le_rpow_of_exponent_le (by exact_mod_cast hn : 1 ≤ (n:ℝ))
    (show 1-Table.alpha v ≤ 1 by linarith only [Table.alpha_lower v])).trans_eq
      (Real.rpow_one _)

end NTL157.Tune

#print axioms NTL157.Tune.powWidth_le_powMod
#print axioms NTL157.Tune.root_tick
#print axioms NTL157.Tune.powMod_le_width_mul
#print axioms NTL157.Tune.powWidth_sq_le
#print axioms NTL157.Tune.powMod_mul_width
#print axioms NTL157.Tune.powMod_mul_width_le
