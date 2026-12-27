import NTL157.TuneMod

/-! D5. Round a target width up to an integer count of ticks.
The common phase modulus leaves at least 8n ticks, and one extra
tick costs at most a factor two in the width. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

def ticks (n M p : ℕ) (v : Table.Role) := ⌈(M:ℝ)/(powWidth n v*p)⌉₊

theorem ticks_spec {n M p : ℕ} {v : Table.Role}
    (hn : 10 ≤ n) (hm : n^12 ≤ M) (hw : 8 ≤ powWidth n v)
    (hp : powMod n v ≤ p) (hp' : (p:ℝ) ≤ 4*powMod n v) :
    8*n ≤ ticks n M p v ∧ (M:ℝ) ≤ powWidth n v * ↑(p*ticks n M p v : ℕ) ∧
    powWidth n v * ↑(p*ticks n M p v : ℕ) ≤ 2*(M:ℝ) := by
  have hn' : 1 ≤ n := by omega
  have hn₁ : 1 ≤ (n:ℝ) := by exact_mod_cast hn'
  have hn₀ : 10 ≤ (n:ℝ) := by exact_mod_cast hn
  have hw' : 0 < powWidth n v := lt_of_lt_of_le (by norm_num) hw
  have hp₀ : 0 < (p:ℝ) := hw'.trans_le ((powWidth_le_powMod hn' v).trans hp)
  let D := powWidth n v*p
  have hd : 0 < D := mul_pos hw' hp₀
  have hd' : D ≤ 4*(n:ℝ) := calc
    _ ≤ powWidth n v*(4*powMod n v) := mul_le_mul_of_nonneg_left hp' hw'.le
    _ = 4*(powMod n v*powWidth n v) := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left (powMod_mul_width_le hn' v) (by norm_num)
  have hb : 32*(n:ℝ)^2 ≤ M := calc
    _ ≤ (n:ℝ)^2 * n^2 :=
      mul_le_mul_of_nonneg_right ((by norm_num : (32:ℝ) ≤ 10^2).trans
        (pow_le_pow_left₀ (by norm_num) hn₀ 2)) (by positivity)
    _ = (n:ℝ)^4 := by ring
    _ ≤ (n:ℝ)^12 := pow_le_pow_right₀ hn₁ (by decide)
    _ ≤ _ := by exact_mod_cast hm
  have hl : 8*(n:ℝ) ≤ M/D := by
    rw [le_div_iff₀ hd]
    exact (mul_le_mul_of_nonneg_left hd' (by positivity : (0:ℝ) ≤ 8*n)).trans
      (by linarith only [hb])
  have hn₂ := le_self_pow₀ hn₁ (by decide : 2 ≠ (0:ℕ))
  have hD : D ≤ M := hd'.trans (by linarith only [hb,hn₁,hn₂])
  have hk : M/D ≤ (ticks n M p v:ℝ) := Nat.le_ceil _
  have h₁ := (div_le_iff₀ hd).mp hk
  have h₂ : (ticks n M p v:ℝ) < M/D+1 := Nat.ceil_lt_add_one (by positivity)
  have h₃ := mul_lt_mul_of_pos_right h₂ hd
  rw [add_mul,div_mul_cancel₀ _ hd.ne',one_mul] at h₃
  rw [Nat.cast_mul,← mul_assoc]
  change _ ∧ (M:ℝ) ≤ D*ticks n M p v ∧ D*ticks n M p v ≤ _
  exact ⟨by exact_mod_cast hl.trans hk,
    by linarith only [h₁], by linarith only [h₃,hD]⟩

end NTL157.Tune

#print axioms NTL157.Tune.ticks_spec
