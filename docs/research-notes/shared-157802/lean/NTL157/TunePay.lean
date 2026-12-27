import NTL157.TuneGrowth
import NTL157.TuneRound
import NTL157.RunScale

/-! Geometry of the three integer scales. These estimates include
rounding and use a fixed thin denominator. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

variable {u n : ℕ} {s : Sieve u} {z : ℝ}

theorem Sieve.Large.rounded (h : s.Large n) (v i j : Table.Role) :
    Rounded n (powDiscount n v i j) :=
  ⟨h.big,h.discount v i j,h.room v i j⟩

namespace Rounded
variable (h : Rounded n z)
include h

theorem ratio : (last (Real.log n) z:ℝ) ≤ (small (Real.log n) z:ℝ)*(Real.log n)^66 := by
  have hz := zero_lt_one.trans_le h.one
  have hl := zero_lt_one.trans_le h.log_pos
  refine GridLine.Design.run_cuts (t := z) h.big ?_ ?_ h.first
  · apply ((div_lt_iff₀ hl).mp (Nat.lt_floor_add_one (z/Real.log n))).trans_le
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    exact le_self_pow₀ h.log_pos (by decide : 32 ≠ 0)
  · exact (Nat.floor_le (by positivity : 0 ≤ z*Real.log n^2)).trans
      (mul_le_mul_of_nonneg_left (pow_le_pow_right₀ h.log_pos (by decide : 2 ≤ 32)) hz.le)

theorem relative (hs : s.Large n) :
    64*(((2*s.Q*moves (Real.log n) z:ℕ)):ℝ)*(↑(10^46:ℕ):ℝ) ≤
      s.η*((last (Real.log n) z:ℝ)+1) := by
  have hl := h.log_pos
  have hz := h.one
  have he := mul_le_mul_of_nonneg_right hs.budget
    (mul_nonneg (zero_le_one.trans hz) (zero_le_one.trans hl))
  refine le_trans ?_ (mul_le_mul_of_nonneg_left (Nat.lt_floor_add_one
    (z*Real.log n^2)).le s.pos.le)
  push_cast
  linarith only [he,mul_le_mul_of_nonneg_left h.moveStep.2 (Nat.cast_nonneg s.Q (α := ℝ))]

end Rounded

end NTL157.Tune

#print axioms NTL157.Tune.Sieve.Large.rounded
#print axioms NTL157.Tune.Rounded.ratio
#print axioms NTL157.Tune.Rounded.relative
