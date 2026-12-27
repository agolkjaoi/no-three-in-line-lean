import NTL157.RetirePlan

/-!
# Part E. A uniform retirement rate at fixed depth

The predicted risk R is at most L. Assume it lies at least 2εL below
the log reciprocal mass, up to a fixed correction H. A single cutoff
on L absorbs all the fixed costs, including the cost of exclusions.
The cutoff works simultaneously for all masses and risks on the board.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale
open Sweep.Params

theorem retirement {ε b H : ℝ} (d e k : ℕ)
    (he : 0 < ε) (he1 : ε ≤ 1) (hb : 0 < b) (hb1 : b ≤ ε/4) :
    ∃ L₀ : ℝ, ∀ L : ℝ, L₀ ≤ L → ∀ m R : ℝ,
      0 < m → 0 ≤ R → R ≤ L → R + 2*ε*L ≤ Real.log (1/m) + H →
      0 < retLevel ε b m d e k ∧ R / retLevel ε b m d e k ≤ 1-ε/2 := by
  let F := (1-b)*(H + d*Real.log (4/ε) - Real.log b) + 12*(4/ε)*k*(1+(e:ℝ))
  refine ⟨max 1 (4*F/ε), ?_⟩
  intro L hL m R hm hr hrL gap
  obtain ⟨hl,hf⟩ := max_le_iff.mp hL
  have lp : 0 < L := lt_of_lt_of_le zero_lt_one hl
  have fixed : 4*F ≤ L*ε := (div_le_iff₀ he).mp hf
  have budget : R + 2*ε*L ≤ 3*L := by
    linarith only [hrL,mul_le_mul_of_nonneg_right he1 lp.le]
  have loss : b*(R + 2*ε*L) ≤ (ε/4)*(3*L) :=
    mul_le_mul hb1 budget (by positivity) (by positivity)
  have level : R + ε*L ≤ retLevel ε b m d e k := by
    calc
      _ ≤ (1-b)*(R + 2*ε*L) - F := by linarith only [fixed,loss]
      _ ≤ (1-b)*(Real.log (1/m) + H) - F :=
        sub_le_sub (mul_le_mul_of_nonneg_left gap (by linarith only [hb1,he1])) le_rfl
      _ = retLevel ε b m d e k := by
        unfold retLevel F
        rw [Real.log_div one_ne_zero hm.ne',Real.log_one,Real.log_div hb.ne' hm.ne']
        ring
  have hp : 0 < retLevel ε b m d e k := lt_of_lt_of_le (by positivity) level
  refine ⟨hp,(div_le_iff₀ hp).mpr ?_⟩
  calc
    R ≤ (1-ε/2)*(R + ε*L) := by
      linarith only [mul_le_mul_of_nonneg_left hrL he.le,
        mul_le_mul_of_nonneg_right he1 (mul_pos he lp).le]
    _ ≤ _ := mul_le_mul_of_nonneg_left level (by linarith only [he1])

end NTL157.Scale

#print axioms NTL157.Scale.retirement
