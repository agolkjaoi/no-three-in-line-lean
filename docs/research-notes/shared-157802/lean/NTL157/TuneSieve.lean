import NTL157.TuneSpec
import Mathlib.Data.Nat.Factorial.Basic

/-! Fix the sieve before taking the board size to infinity.
The factorial is used through its divisibility property only. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open Filter

structure Sieve (u : ℕ) where
  η : ℝ
  d : ℕ
  Q : ℕ
  pos : 0 < η
  small : η ≤ 1
  padding : η*(2*(u:ℝ)^2) ≤ 1/10^16
  start : 0 < d
  enough : 64 ≤ η*d
  stride : 0 < Q
  multiple : ∀ j : ℕ, 0 < j → j ≤ d → j ∣ Q

theorem sieve_exists (u : ℕ) : Nonempty (Sieve u) := by
  let e := (1:ℝ)/(10^17*((u:ℝ)+1)^2)
  have he : 0 < e := by unfold e; positivity
  obtain ⟨d,hd⟩ := exists_nat_gt (64/e)
  have hp : 0 < d := Nat.cast_pos.mp (lt_trans (by positivity) hd)
  refine ⟨⟨e,d,d.factorial,he,?_,?_,hp,?_,Nat.factorial_pos d,
    fun j hj h => Nat.dvd_factorial hj h⟩⟩
  · unfold e
    rw [div_le_iff₀ (by positivity)]
    nlinarith only [Nat.cast_nonneg u (α := ℝ),sq_nonneg (u:ℝ)]
  · unfold e
    field_simp
    nlinarith only [Nat.cast_nonneg u (α := ℝ),sq_nonneg (u:ℝ)]
  · rw [mul_comm]
    exact ((div_lt_iff₀ he).mp hd).le

namespace Sieve
variable {u n : ℕ} (s : Sieve u)

structure Large (n : ℕ) : Prop where
  big : (10:ℝ)^100 ≤ Real.log n
  budget : 256*(s.Q:ℝ)*10^46 ≤ s.η*Real.log n

theorem eventually_large : ∃ N : ℕ, ∀ n ≥ N, s.Large n := by
  have ht : Tendsto (fun n : ℕ => Real.log n) atTop atTop :=
    Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
  obtain ⟨N,hn⟩ := eventually_atTop.mp
    (ht.eventually (eventually_ge_atTop (max ((10:ℝ)^100) (256*s.Q*10^46/s.η))))
  refine ⟨N, fun n h => ?_⟩
  obtain ⟨hb,hc⟩ := max_le_iff.mp (hn n h)
  exact ⟨hb,by rw [mul_comm s.η]; exact (div_le_iff₀ s.pos).mp hc⟩

variable {s}
theorem Large.factor (h : s.Large n) : 4*(s.Q:ℝ) ≤ Real.log n := by
  have hl : 0 ≤ Real.log n := le_trans (by norm_num) h.big
  have hc := h.budget.trans (mul_le_of_le_one_left hl s.small)
  linarith only [hc,Nat.cast_nonneg s.Q (α := ℝ)]

end Sieve

end NTL157.Tune

#print axioms NTL157.Tune.sieve_exists
#print axioms NTL157.Tune.Sieve.eventually_large
#print axioms NTL157.Tune.Sieve.Large.factor
