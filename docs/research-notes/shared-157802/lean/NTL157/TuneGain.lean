import NTL157.TuneMod

/-! D5. All layout bounds used by the low and high line tests follow
from one rounded window and a prime chosen within a factor of four.
The stronger lower window inequality also gives the wide test. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

structure Gain (n M p k : ℕ) (v : Table.Role) (U : ℝ) : Prop where
  narrow : (p:ℝ)*((k:ℝ)/M) ≤ 1
  fits : 4*k ≤ M
  gap : (p:ℝ)*((p:ℝ)*(1/((M:ℝ)/k))) ≤ 2049*U^8
  ratio : (((M:ℝ)/k)/p)^2 ≤ 1*U^112
  peak : (M:ℝ)/k ≤ 2048*(n:ℝ)^(1-Table.alpha v)
  wide : M ≤ p^2*k

theorem gain {n M p k : ℕ} {v : Table.Role} {U : ℝ} (hn : 1 ≤ n) (hu : 0 < U)
    (hroot : U^128 = (n:ℝ)) (hm : 0 < M) (hw : 8 ≤ powWidth n v)
    (hp : powMod n v ≤ p) (hp' : (p:ℝ) ≤ 4*powMod n v)
    (hk : (M:ℝ) ≤ powWidth n v * ↑(p*k:ℕ))
    (hk' : powWidth n v * ↑(p*k:ℕ) ≤ 2*(M:ℝ)) : Gain n M p k v U := by
  have hw' : 0 < powWidth n v := lt_of_lt_of_le (by norm_num) hw
  have hwp := (powWidth_le_powMod hn v).trans hp
  have hp₁ : (1:ℝ) ≤ p := le_trans (by norm_num) (hw.trans hwp)
  have hp₀ := zero_lt_one.trans_le hp₁
  have hm₀ : 0 < (M:ℝ) := by positivity
  rw [Nat.cast_mul] at hk hk'
  have hk₀ : 0 < (k:ℝ) := by
    by_contra! h
    have hh := mul_nonpos_of_nonneg_of_nonpos hp₀.le h
    exact hm₀.not_ge (hk.trans (mul_nonpos_of_nonneg_of_nonpos hw'.le hh))
  have h₁ := (mul_le_mul_of_nonneg_right hw (by positivity : 0 ≤ (p:ℝ)*k)).trans hk'
  have h₂ : (M:ℝ)/k ≤ powWidth n v*p := (div_le_iff₀ hk₀).mpr (by rwa [mul_assoc])
  constructor
  · rw [← mul_div_assoc,div_le_iff₀ hm₀]
    linarith only [h₁,hm₀]
  · have h₃ : (4:ℝ)*k ≤ M := by
      linarith only [h₁,le_mul_of_one_le_left hk₀.le hp₁]
    exact_mod_cast h₃
  · have h₃ := hp'.trans
      (mul_le_mul_of_nonneg_left (powMod_le_width_mul hn hu hroot v) (by norm_num))
    rw [one_div,inv_div,← mul_div_assoc,← mul_div_assoc,div_le_iff₀ hm₀]
    have h₄ := mul_le_mul_of_nonneg_right h₃ (by positivity : 0 ≤ (p:ℝ)*k)
    have h₅ := mul_le_mul_of_nonneg_right hk' (by positivity : 0 ≤ U^8)
    linarith only [h₄,h₅,show 0 ≤ U^8*(M:ℝ) by positivity]
  · rw [one_mul]
    exact (pow_le_pow_left₀ (by positivity) ((div_le_iff₀ hp₀).mpr h₂) 2).trans
      (powWidth_sq_le hn hu hroot v)
  · rw [← powMod_mul_width]
    have hp₂ := hw'.trans_le (powWidth_le_powMod hn v)
    refine h₂.trans ((mul_le_mul_of_nonneg_left hp' hw'.le).trans ?_)
    linarith only [mul_pos hp₂ hw']
  · have h₃ := hk.trans (mul_le_mul_of_nonneg_right hwp (by positivity))
    rw [← mul_assoc,← sq] at h₃
    exact_mod_cast h₃

end NTL157.Tune

#print axioms NTL157.Tune.gain
