import NTL157.ScaleTail

/-! The probability of exceeding B when the window point and environment
are sampled uniformly. The total formulation at an empty environment is
zero. Conversion to counts needs a nonempty environment. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane.Plan
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E I : Type} [Fintype E]
    (p : Plan n L E (ZMod M) I) (x : Grid n)

def freq (B : ℝ) :=
  p.outer x (fun u z => if B < p.originalMean x u z then 1 else 0) / p.size x

theorem freq_nonneg (B : ℝ) : 0 ≤ p.freq x B := by
  refine div_nonneg (sum_nonneg fun u _ => sum_nonneg fun z _ => ?_) ?_
  · change 0 ≤ if B < p.originalMean x u z then (1:ℝ) else 0
    split <;> norm_num
  · unfold size
    positivity

theorem freq_iff [Nonempty E] (B : ℝ) : p.freq x B ≤ tol/6 ↔ p.Tail x B := by
  have hw : 0 < ((p.site x).window.card:ℝ) := by
    apply lt_of_le_of_ne (Nat.cast_nonneg _)
    intro h
    have h' := (p.site x).window_gain
    rw [← h,zero_mul] at h'
    exact (Nat.cast_pos.mpr (Fintype.card_pos (α := ZMod L)) : (0:ℝ) < _).ne h'
  have hs : 0 < p.size x := mul_pos hw (Nat.cast_pos.mpr Fintype.card_pos)
  rw [freq,div_le_iff₀ hs,mul_comm (tol/6)]
  rfl

end NTL157.Plane.Plan

#print axioms NTL157.Plane.Plan.freq_nonneg
#print axioms NTL157.Plane.Plan.freq_iff
