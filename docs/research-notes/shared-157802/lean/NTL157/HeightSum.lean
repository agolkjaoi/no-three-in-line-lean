import Mathlib.Data.Real.Basic
import Mathlib.Order.Interval.Finset.Nat
import Mathlib.Algebra.Order.BigOperators.Group.Finset
import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-!
# Finite height sums for the table-specific four-point count

In (4') the exact height is B, and g is the common divisor of the
three offsets. The sum over g and the later tail over line heights
are both summable without charging an additional logarithm.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.HeightSum
open Finset

/-- The missing initial height H is the denominator of the tail bound. -/
theorem tail {H : ℕ} (hH : 0 < H) (n : ℕ) :
    (∑ h ∈ Ioc H n, 1 / (h:ℝ)^2) ≤ 1 / (H:ℝ) := by
  by_cases hn : H ≤ n
  · apply le_trans _ (sub_le_self (1 / (H:ℝ)) (by positivity : 0 ≤ 1 / (n:ℝ)))
    induction n, hn using Nat.le_induction with
    | base => simp
    | succ n hn ih =>
      have hp : 0 < (n:ℝ) := by exact_mod_cast hH.trans_le hn
      have step : 1 / ((n:ℝ)+1)^2 ≤ 1 / (n:ℝ) - 1 / ((n:ℝ)+1) := by
        field_simp
        linarith
      have he : Ioc H (n+1) = insert (n+1) (Ioc H n) := by
        ext j
        simp only [mem_Ioc, mem_insert]
        omega
      rw [he, sum_insert (by simp), Nat.cast_succ]
      linarith only [step, ih]
  · rw [Ioc_eq_empty_of_le (le_of_not_ge hn), sum_empty]
    positivity

private theorem reciprocal_cubes (N : ℕ) :
    (∑ g ∈ Icc 1 N, 1 / (g:ℝ)^3) ≤ 2 := by
  by_cases hN : 1 ≤ N
  · have he : Icc 1 N = insert 1 (Ioc 1 N) := by
      ext j
      simp only [mem_Icc, mem_insert, mem_Ioc]
      omega
    have ht : (∑ g ∈ Ioc 1 N, 1 / (g:ℝ)^3) ≤ 1 / (1:ℝ) := by
      apply le_trans _ (by simpa using tail (H := 1) (by decide) N :
        (∑ g ∈ Ioc 1 N, 1 / (g:ℝ)^2) ≤ 1 / (1:ℝ))
      refine sum_le_sum fun g hg => ?_
      have hp : (1:ℝ) ≤ g := by exact_mod_cast (mem_Ioc.mp hg).1.le
      exact one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ hp (by decide))
    rw [he, sum_insert (by simp)]
    norm_num at ht ⊢
    linarith only [ht]
  · rw [Icc_eq_empty_of_lt (not_le.mp hN), sum_empty]
    norm_num

private theorem cube {k h n : ℕ} (hh : 0 < h) (hk : k*h ≤ n) :
    (k:ℝ)^3 ≤ (n:ℝ)^3 * (1 / (h:ℝ)^3) := by
  have hp : 0 < (h:ℝ) := by exact_mod_cast hh
  rw [← mul_div_assoc, mul_one, le_div_iff₀ (by positivity), ← mul_pow]
  exact pow_le_pow_left₀ (by positivity) (by exact_mod_cast hk) _

/-- The two indices run over all positive g,B with g B ≤ N. -/
theorem sum_gB (N : ℕ) :
    (∑ g ∈ Icc 1 N, ∑ B ∈ Icc 1 (N/g), (B:ℝ)^2) ≤ 2*(N:ℝ)^3 := by
  calc
    _ ≤ ∑ g ∈ Icc 1 N, (N:ℝ)^3 * (1 / (g:ℝ)^3) := by
      refine sum_le_sum fun g hg => ?_
      calc
        _ ≤ ∑ _ ∈ Icc 1 (N/g), ((N/g : ℕ):ℝ)^2 := by
          exact sum_le_sum fun B hB => pow_le_pow_left₀ (by positivity)
            (Nat.cast_le.mpr (mem_Icc.mp hB).2) _
        _ = ((N/g : ℕ):ℝ)^3 := by
          rw [sum_const, nsmul_eq_mul, Nat.card_Icc, Nat.add_sub_cancel]
          ring
        _ ≤ _ := cube (mem_Icc.mp hg).1 (Nat.div_mul_le_self N g)
    _ ≤ _ := by
      rw [← mul_sum, mul_comm (2:ℝ)]
      exact mul_le_mul_of_nonneg_left (reciprocal_cubes N) (by positivity)

/-- A per-bin bound on the expected witness count gives the entire
line estimate (4'). The constant C may already include P⁻³. -/
theorem witnesses (N : ℕ) (X : ℕ → ℕ → ℝ) {C : ℝ} (hC : 0 ≤ C)
    (hx : ∀ g ∈ Icc 1 N, ∀ B ∈ Icc 1 (N/g), X g B ≤ C * (B:ℝ)^2) :
    (∑ g ∈ Icc 1 N, ∑ B ∈ Icc 1 (N/g), X g B) ≤ 2*C*(N:ℝ)^3 := by
  calc
    _ ≤ ∑ g ∈ Icc 1 N, ∑ B ∈ Icc 1 (N/g), C * (B:ℝ)^2 :=
      sum_le_sum fun g hg => sum_le_sum (hx g hg)
    _ = C * (∑ g ∈ Icc 1 N, ∑ B ∈ Icc 1 (N/g), (B:ℝ)^2) := by
      simp only [mul_sum]
    _ ≤ C * (2*(N:ℝ)^3) := mul_le_mul_of_nonneg_left (sum_gB N) hC
    _ = _ := by ring

variable {ι : Type*} {n H m : ℕ} {C M₀ : ℝ}

/-- At most 8h directions occur at height h. Their lengths may vary.
The same bound works for any failure probabilities charged to the
line estimates by a threshold of 6m³. -/
theorem high_lines (D : ℕ → Finset ι) (N : ℕ → ι → ℕ) (fail : ℕ → ι → ℝ)
    (hH : 0 < H) (hC : 0 ≤ C) (hM : 0 < M₀) (hm : M₀ ≤ m)
    (count : ∀ h ∈ Ioc H n, (D h).card ≤ 8*h)
    (span : ∀ h ∈ Ioc H n, ∀ i ∈ D h, N h i * h ≤ n)
    (paid : ∀ h ∈ Ioc H n, ∀ i ∈ D h,
      fail h i * (6*(m:ℝ)^3) ≤ 2*C*(N h i:ℝ)^3) :
    (∑ h ∈ Ioc H n, ∑ i ∈ D h, fail h i) ≤ 8*C*(n:ℝ)^3 / (3*M₀^3*H) := by
  let A := 2*C*(n:ℝ)^3 / (6*M₀^3)
  have hA : 0 ≤ A := by unfold A; positivity
  have mp := hM.trans_le hm
  calc
    _ ≤ ∑ h ∈ Ioc H n, 8*A * (1 / (h:ℝ)^2) := by
      refine sum_le_sum fun h hh => ?_
      have hp := hH.trans (mem_Ioc.mp hh).1
      have hp' : 0 < (h:ℝ) := by exact_mod_cast hp
      calc
        _ ≤ ∑ _ ∈ D h, A * (1 / (h:ℝ)^3) := by
          refine sum_le_sum fun i hi => ?_
          calc
            _ ≤ 2*C*(N h i:ℝ)^3 / (6*(m:ℝ)^3) :=
              (le_div_iff₀ (by positivity)).mpr (paid h hh i hi)
            _ ≤ 2*C*((n:ℝ)^3 * (1 / (h:ℝ)^3)) / (6*M₀^3) := by
              apply div_le_div₀
              · positivity
              · exact mul_le_mul_of_nonneg_left (cube hp (span h hh i hi)) (by positivity)
              · positivity
              · exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hM.le hm _) (by norm_num)
            _ = _ := by unfold A; ring
        _ ≤ (8*(h:ℝ)) * (A * (1 / (h:ℝ)^3)) := by
          rw [sum_const, nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right (by exact_mod_cast count h hh) (by positivity)
        _ = _ := by field_simp
    _ ≤ 8*A * (1 / (H:ℝ)) := by
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (tail hH n) (by positivity)
    _ = _ := by unfold A; ring

/-- Charge a failure directly to the expected witness counts in the
individual bins. These counts may depend on both height and direction. -/
theorem from_bins (D : ℕ → Finset ι) (N : ℕ → ι → ℕ) (fail : ℕ → ι → ℝ)
    (X : ℕ → ι → ℕ → ℕ → ℝ)
    (hH : 0 < H) (hC : 0 ≤ C) (hM : 0 < M₀) (hm : M₀ ≤ m)
    (count : ∀ h ∈ Ioc H n, (D h).card ≤ 8*h)
    (span : ∀ h ∈ Ioc H n, ∀ i ∈ D h, N h i * h ≤ n)
    (paid : ∀ h ∈ Ioc H n, ∀ i ∈ D h, fail h i * (6*(m:ℝ)^3) ≤
      ∑ g ∈ Icc 1 (N h i), ∑ B ∈ Icc 1 (N h i/g), X h i g B)
    (bins : ∀ h ∈ Ioc H n, ∀ i ∈ D h, ∀ g ∈ Icc 1 (N h i),
      ∀ B ∈ Icc 1 (N h i/g), X h i g B ≤ C * (B:ℝ)^2) :
    (∑ h ∈ Ioc H n, ∑ i ∈ D h, fail h i) ≤ 8*C*(n:ℝ)^3 / (3*M₀^3*H) :=
  high_lines D N fail hH hC hM hm count span fun h hh i hi =>
    (paid h hh i hi).trans (witnesses _ (X h i) hC (bins h hh i hi))

/-- With U = n^τ, use M₀ ≥ n/(P U) and H ≥ U^12/2 to absorb rounding.
The bound p/Y ≤ W U^8 is already included in the coefficient of B².
Only the term divided by U^9 carries the logarithm L. -/
theorem table_rate {P U W L : ℝ}
    (hC : 0 ≤ C) (hW : 0 ≤ W) (hL : 0 ≤ L) (hP : 0 < P) (hU : 0 < U)
    (hM : 0 < M₀) (scale : (n:ℝ) ≤ M₀ * P * U) (cut : U^12 ≤ 2 * (H:ℝ)) :
    8*(C*(W*U^8 + L)/P^3)*(n:ℝ)^3 / (3*M₀^3*H) ≤
      16*C/3 * (W/U + L/U^9) := by
  calc
    _ ≤ 8*(C*(W*U^8 + L)/P^3)*(M₀*P*U)^3 / (3*M₀^3*(U^12/2)) := by
      apply div_le_div₀
      · positivity
      · exact mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) scale _) (by positivity)
      · positivity
      · exact mul_le_mul_of_nonneg_left (by linarith only [cut]) (by positivity)
    _ = _ := by field_simp; ring

end NTL157.HeightSum

#print axioms NTL157.HeightSum.tail
#print axioms NTL157.HeightSum.sum_gB
#print axioms NTL157.HeightSum.witnesses
#print axioms NTL157.HeightSum.high_lines
#print axioms NTL157.HeightSum.from_bins
#print axioms NTL157.HeightSum.table_rate
