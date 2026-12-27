import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic.Linarith

/-! Uniform change of scale. The sixteenth root of the filter scale
absorbs logarithms while keeping the board size an integer power. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale

theorem log_root {y : ℝ} (hy : 4096^2 ≤ y) :
    Real.log (y^2048) ≤ y := by
  have hp : 0 < y := lt_of_lt_of_le (by norm_num) hy
  have hs := Real.sq_sqrt hp.le
  have hn := Real.sqrt_nonneg y
  have h : 4096 ≤ Real.sqrt y := by nlinarith only [hy,hs,hn]
  have he : Real.log y = 2 * Real.log (Real.sqrt y) := by
    have eq := Real.log_pow (Real.sqrt y) 2
    rw [hs] at eq
    norm_num at eq
    exact eq
  rw [Real.log_pow,he]
  norm_num
  nlinarith only [hs,Real.log_le_sub_one_of_pos (Real.sqrt_pos.2 hp),
    mul_le_mul_of_nonneg_right h hn]

theorem large_root (Y L : ℝ) :
    ∃ N : ℕ, ∀ n : ℕ, N ≤ n → ∀ U : ℝ, 0 < U → U^128 = (n:ℝ) →
      ∃ y : ℝ, Y ≤ y ∧ 1 ≤ y ∧ y^16 = U ∧ y^2048 = (n:ℝ) ∧
        L ≤ Real.log n ∧ Real.log n ≤ y := by
  let Z : ℝ := max Y (4096^2)
  obtain ⟨N,hN⟩ := exists_nat_gt (max (Z^2048) (Real.exp L))
  refine ⟨N,?_⟩
  intro n hn U hp hu
  have big := lt_of_lt_of_le hN (Nat.cast_le.mpr hn)
  let y := U ^ ((16:ℝ)⁻¹)
  have pos : 0 < y := Real.rpow_pos_of_pos hp _
  have eq : y^16 = U := by
    simpa only [Nat.cast_ofNat] using Real.rpow_inv_natCast_pow hp.le (show (16:ℕ) ≠ 0 by decide)
  have hn' : y^2048 = (n:ℝ) := by
    rw [← hu,← eq,← pow_mul]
  have hy : Z ≤ y := by
    by_contra! h
    have h1 := pow_le_pow_left₀ pos.le h.le 2048
    rw [hn'] at h1
    exact (not_lt_of_ge h1) (lt_of_le_of_lt (le_max_left _ _) big)
  obtain ⟨hl,hr⟩ := max_le_iff.mp hy
  have hlog : Real.exp L < n := lt_of_le_of_lt (le_max_right _ _) big
  exact ⟨y,hl,le_trans (by norm_num) hr,eq,hn',
    (Real.le_log_iff_exp_le ((Real.exp_pos L).trans hlog)).2 hlog.le,
    hn' ▸ log_root hr⟩

end NTL157.Scale

#print axioms NTL157.Scale.log_root
#print axioms NTL157.Scale.large_root
