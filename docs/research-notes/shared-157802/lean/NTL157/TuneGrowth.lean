import NTL157.TunePowerBase
import NTL157.TuneSieve

/-! One scale bound covers every entry in the table. The old mesh
condition is retained for the grid, but no extra limit is required
for the smallest width or discount. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

variable {n u : ℕ} {s : Sieve u}

theorem min_power (hl : (10:ℝ)^100 ≤ Real.log n) :
    16*Real.log n ≤ power n 60000 := by
  have he : 0 < (↑(30000:ℕ):ℝ)/Table.F := by norm_num [Table.F]
  have hb := Real.log_le_rpow_div (Nat.cast_nonneg n) he
  have ht : Real.log n ≤ 200000000 * power n 30000 := by
    unfold power Table.F
    unfold Table.F at hb
    norm_num at hb ⊢
    linarith only [hb]
  have hh : 16*200000000 ≤ power n 30000 := by linarith only [hl,ht]
  have hs : 0 ≤ power n 30000 := by unfold power; positivity
  rw [show 60000 = 2*30000 by decide,power_mul]
  linarith only [ht,mul_le_mul_of_nonneg_right hh hs]

namespace Sieve.Large
variable (h : s.Large n)
include h

theorem one : 1 ≤ Real.log n := le_trans (by norm_num) h.big

theorem base : 10 ≤ n := by
  by_cases hz : n = 0
  · have hb := h.big
    norm_num [hz] at hb
  have hh := Real.log_le_sub_one_of_pos (Nat.cast_pos.mpr (Nat.pos_of_ne_zero hz) :
    0 < (n:ℝ))
  exact_mod_cast (show (10:ℝ) ≤ n by linarith only [h.big,hh])

theorem board : 16*Real.log n ≤ n := by
  have hn : (1:ℝ) ≤ n := by exact_mod_cast (le_trans (by decide : 1 ≤ 10) h.base)
  apply (min_power h.big).trans
  unfold power
  exact (Real.rpow_le_rpow_of_exponent_le hn
    (by norm_num [Table.F] : (↑(60000:ℕ):ℝ)/Table.F ≤ 1)).trans_eq (Real.rpow_one _)

theorem width (i : Table.Role) : 16*Real.log n ≤ powWidth n i := by
  rw [width_eq]
  have hd := Table.data i
  exact (min_power h.big).trans (power_mono (le_trans (by decide : 1 ≤ 10) h.base)
    (by omega))

theorem discount (v i j : Table.Role) : 16*Real.log n ≤ powDiscount n v i j :=
  (min_power h.big).trans (power_mono (le_trans (by decide : 1 ≤ 10) h.base)
    (Table.discount_range v i j).1)

theorem room (v i j : Table.Role) : 16*Real.log n*powDiscount n v i j ≤ n := by
  have hn : 1 ≤ n := le_trans (by decide) h.base
  have ht := (powDiscount_le hn v i j).1
  have hw : powWidth n i ^ 2 ≤ (n:ℝ) := by
    have hd := Table.data i
    rw [width_eq,← power_mul]
    have he : 2*(6*Table.width i) ≤ Table.F := by unfold Table.F; omega
    refine (power_mono hn he).trans_eq ?_
    unfold power
    rw [div_self (by norm_num [Table.F] : (Table.F:ℝ) ≠ 0),Real.rpow_one]
  have hs : 0 ≤ powDiscount n v i j := by unfold powDiscount; positivity
  rw [sq] at hw
  exact (mul_le_mul (h.width i) ht hs (hs.trans ht)).trans hw

end Sieve.Large

end NTL157.Tune

#print axioms NTL157.Tune.min_power
#print axioms NTL157.Tune.Sieve.Large.one
#print axioms NTL157.Tune.Sieve.Large.base
#print axioms NTL157.Tune.Sieve.Large.board
#print axioms NTL157.Tune.Sieve.Large.width
#print axioms NTL157.Tune.Sieve.Large.discount
#print axioms NTL157.Tune.Sieve.Large.room
