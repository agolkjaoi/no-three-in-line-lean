import NTL157.TuneSieve
import NTL157.PartnerPrice

/-! Round once per role triple. A fixed target loss lets us use
J = floor(z/L), A = ceil(zL) and B = floor(zL^2). -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

def small (L z : ℝ) := ⌊z/L⌋₊
def moves (L z : ℝ) := ⌈z*L⌉₊
def last (L z : ℝ) := ⌊z*L^2⌋₊

structure Rounded (n : ℕ) (z : ℝ) : Prop where
  big : (10:ℝ)^100 ≤ Real.log n
  low : 16*Real.log n ≤ z
  high : 16*Real.log n*z ≤ n

namespace Rounded
variable {n : ℕ} {z : ℝ} (h : Rounded n z)
include h

theorem log_pos : 1 ≤ Real.log n := le_trans (by norm_num) h.big

theorem one : 1 ≤ z := by linarith only [h.log_pos,h.low]

theorem first : 8 ≤ small (Real.log n) z := by
  apply Nat.le_floor
  rw [le_div_iff₀ (zero_lt_one.trans_le h.log_pos)]
  norm_num
  linarith only [h.log_pos,h.low]

theorem shortStep : (small (Real.log n) z:ℝ)*Real.log n ≤ z := by
  have hz := zero_lt_one.trans_le h.one
  have hl := zero_lt_one.trans_le h.log_pos
  exact (le_div_iff₀ hl).mp (Nat.floor_le (by positivity : 0 ≤ z/Real.log n))

theorem moveStep : z*Real.log n ≤ (moves (Real.log n) z:ℝ) ∧
    (moves (Real.log n) z:ℝ) ≤ 2*z*Real.log n := by
  have h1 : 1 ≤ z*Real.log n := one_le_mul_of_one_le_of_one_le h.one h.log_pos
  refine ⟨Nat.le_ceil _,?_⟩
  unfold moves
  linarith only [Nat.ceil_lt_add_one (zero_le_one.trans h1),h1]

theorem positive : 0 < moves (Real.log n) z :=
  Nat.cast_pos.mp (lt_of_lt_of_le (mul_pos (zero_lt_one.trans_le h.one)
    (zero_lt_one.trans_le h.log_pos)) h.moveStep.1)

theorem twice : 2*moves (Real.log n) z ≤ n := by
  have hp := mul_nonneg (zero_le_one.trans h.one) (zero_le_one.trans h.log_pos)
  exact_mod_cast (show (2:ℝ)*moves (Real.log n) z ≤ n by
    linarith only [hp,h.moveStep.2,h.high])

theorem logBound : (Nat.log 2 (2*moves (Real.log n) z):ℝ)+2 ≤ 4*Real.log n := by
  have hn := lt_of_lt_of_le (Nat.mul_pos (by decide) h.positive) h.twice
  refine le_trans ?_ (Partner.binary_bound hn h.log_pos)
  exact add_le_add (Nat.cast_le.mpr (Nat.log_mono_right h.twice)) le_rfl

theorem upper : z ≤ (last (Real.log n) z:ℝ)+1 := by
  refine le_trans ?_ (Nat.lt_floor_add_one (z*Real.log n^2)).le
  exact le_mul_of_one_le_right (zero_le_one.trans h.one) (one_le_pow₀ h.log_pos)

end Rounded

end NTL157.Tune

#print axioms NTL157.Tune.Rounded.log_pos
#print axioms NTL157.Tune.Rounded.one
#print axioms NTL157.Tune.Rounded.first
#print axioms NTL157.Tune.Rounded.shortStep
#print axioms NTL157.Tune.Rounded.moveStep
#print axioms NTL157.Tune.Rounded.positive
#print axioms NTL157.Tune.Rounded.twice
#print axioms NTL157.Tune.Rounded.logBound
#print axioms NTL157.Tune.Rounded.upper
