import NTL157.PairUpper

/-!
# Part E. The pair budget at a fixed depth

For U = y^16, the common load threshold is y^(-2). Rounding the
degree bound costs at most one additional line. The intersection
term then decays as y^(-8) and the other term as y^(-1).
The second estimate supplies a finite cutoff for the n^2 prefactor,
with no need to estimate its numerical size.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale
open Sweep.Params

theorem pair_bound {C : ℝ} (d k : ℕ) (hc : 0 < C) :
    ∃ B : ℝ, 0 < B ∧ ∀ y : ℝ, 1 ≤ y → ∃ g : ℕ,
    8*(6*C)^2 ≤ (g:ℝ)*(1/y^2)^2 ∧
      pairPrice (1/y^2) y (1/(2*y^16)) d g k ≤ B/y := by
  let A := 8*(6*C)^2
  let D := 2*((d:ℝ)+3*k)
  let E := A+1+3*(k:ℝ)
  have ha : 0 < A := by unfold A; positivity
  have hd : 0 ≤ D := by unfold D; positivity
  have he : 0 < E := by unfold E; positivity
  refine ⟨2*(1+D)+E^2/2, by positivity, ?_⟩
  intro y hy
  have hp : 0 < y := lt_of_lt_of_le zero_lt_one hy
  let g := ⌈A*y^4⌉₊
  refine ⟨g, ?_, ?_⟩
  · calc
      A = A*y^4*(1/y^2)^2 := by field_simp
      _ ≤ (g:ℝ)*(1/y^2)^2 :=
        mul_le_mul_of_nonneg_right (Nat.le_ceil _) (sq_nonneg _)
  have hg : (g:ℝ) < A*y^4+1 := Nat.ceil_lt_add_one (by positivity)
  have h1 : 1 ≤ y^4 := one_le_pow₀ hy
  have h2 : y ≤ y^8 := (pow_one y).symm.le.trans (pow_le_pow_right₀ hy (by decide))
  have first : y + D ≤ (1+D)*y := by
    rw [add_mul,one_mul]
    exact add_le_add le_rfl (le_mul_of_one_le_right hd hy)
  have second : (g:ℝ) + 3*k ≤ E*y^4 := by
    calc
      _ ≤ A*y^4 + (1 + 3*(k:ℝ)) := by rw [← add_assoc]; exact add_le_add hg.le le_rfl
      _ ≤ A*y^4 + (1 + 3*(k:ℝ))*y^4 :=
        add_le_add le_rfl (le_mul_of_one_le_right (by positivity) h1)
      _ = _ := by unfold E; ring
  unfold pairPrice
  rw [add_div]
  apply add_le_add
  · apply (mul_le_mul_of_nonneg_left first (by positivity : 0 ≤ 2*(1/y^2))).trans
    exact le_of_eq (by field_simp)
  · calc
      _ ≤ 1/(2*y^16)*(E*y^4)^2 :=
        mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) second 2) (by positivity)
      _ = E^2/2/y^8 := by field_simp
      _ ≤ E^2/2/y := div_le_div_of_nonneg_left (by positivity) hp h2

/-- The constant W and the depth are fixed before y is chosen. -/
theorem decay_power {B t W τ : ℝ} {p k : ℕ} (hk : p < k)
    (_hB : 0 < B) (ht : 0 < t) (hW : 0 < W) (hτ : 0 < τ) :
    ∃ Y : ℝ, ∀ y : ℝ, Y ≤ y → 1 ≤ y → ∀ z : ℝ, 0 ≤ z → z ≤ B/y →
      y^p * (W * (z/t)^k) ≤ τ := by
  refine ⟨W*(B/t)^k / τ, ?_⟩
  intro y hY hy z hz hz'
  have hp : 0 < y := zero_lt_one.trans_le hy
  have ha : z/t ≤ (B/t)/y :=
    (div_le_div_of_nonneg_right hz' ht.le).trans_eq (div_right_comm B y t)
  have hY' : W*(B/t)^k ≤ y*τ := (div_le_iff₀ hτ).mp hY
  have hpow : y^p*y ≤ y^k := by
    rw [← pow_succ]
    exact pow_le_pow_right₀ hy hk
  calc
    _ ≤ y^p * (W * ((B/t)/y)^k) := mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (div_nonneg hz ht.le) ha k) hW.le)
      (pow_nonneg hp.le _)
    _ ≤ τ := by
      rw [div_pow,← mul_div_assoc,← mul_div_assoc,div_le_iff₀ (pow_pos hp k)]
      calc
        _ ≤ y^p*(y*τ) := mul_le_mul_of_nonneg_left hY' (pow_nonneg hp.le _)
        _ ≤ τ*y^k := by
          rw [← mul_assoc,mul_comm τ]
          exact mul_le_mul_of_nonneg_right hpow hτ.le

theorem decay {B t W τ : ℝ} {k : ℕ} (hk : 4096 < k)
    (hB : 0 < B) (ht : 0 < t) (hW : 0 < W) (hτ : 0 < τ) :
    ∃ Y : ℝ, ∀ y : ℝ, Y ≤ y → 1 ≤ y → ∀ z : ℝ, 0 ≤ z → z ≤ B/y →
      y^4096 * (W * (z/t)^k) ≤ τ :=
  decay_power hk hB ht hW hτ

/-- The small-line term needs only depth greater than 2048. -/
theorem decay_sq {t W τ : ℝ} {k : ℕ} (hk : 2048 < k)
    (ht : 0 < t) (hW : 0 < W) (hτ : 0 < τ) :
    ∃ Y : ℝ, ∀ y : ℝ, Y ≤ y → 1 ≤ y →
      y^4096 * (W * ((1/y^2)/t)^k) ≤ τ := by
  obtain ⟨Y,hY⟩ := decay_power hk zero_lt_one ht hW hτ
  refine ⟨Y,fun y hy h1 => ?_⟩
  have h2 : y ≤ y^2 := (pow_one y).symm.le.trans (pow_le_pow_right₀ h1 (by decide))
  have hx := hY (y^2) (hy.trans h2) (h1.trans h2) (1/y^2) (by positivity) le_rfl
  rw [← pow_mul] at hx
  exact hx

end NTL157.Scale

#print axioms NTL157.Scale.pair_bound
#print axioms NTL157.Scale.decay_power
#print axioms NTL157.Scale.decay
#print axioms NTL157.Scale.decay_sq
