import NTL157.HeightSum

/-!
# D3. Summing the crowded-class contribution

The doubled-window test uses both signs of the differences. The cutoff
therefore allows twice the quotient of the span by the role prime.
Only heights up to 2n/(pm) can contribute a positive failure probability.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.HeightSum
open Finset

variable {ι : Type*} {n H m p : ℕ} {C : ℝ}

/-- At a fixed height h the number of directions cancels the factor
1/h from the variance estimate. Summing only to the cutoff gives the
second power of 1/p and the third power of 1/m. -/
theorem crowd_sum (D : ℕ → Finset ι) (N : ℕ → ι → ℕ) (fail : ℕ → ι → ℝ)
    (hp : 0 < p) (hm : 0 < m) (hC : 0 ≤ C)
    (count : ∀ h ∈ Ioc H n, (D h).card ≤ 8*h)
    (span : ∀ h ∈ Ioc H n, ∀ i ∈ D h, N h i * h ≤ n)
    (paid : ∀ h ∈ Ioc H n, ∀ i ∈ D h, fail h i * (m:ℝ)^2 ≤ C * ((N h i / p:ℕ):ℝ))
    (cut : ∀ h ∈ Ioc H n, ∀ i ∈ D h, 0 < fail h i → m ≤ 2*(N h i / p)) :
    (∑ h ∈ Ioc H n, ∑ i ∈ D h, fail h i) ≤ 16*C*(n:ℝ)^2 / ((p:ℝ)^2*m^3) := by
  let G := 2*n/(p*m)
  let A := 8*C*n / ((p:ℝ)*m^2)
  have hA : 0 ≤ A := by unfold A; positivity
  have base (h : ℕ) (hh : h ∈ Ioc H n) (i : ι) (hi : i ∈ D h) :
      N h i / p * (p*h) ≤ n := by
    rw [← Nat.mul_assoc]
    exact (Nat.mul_le_mul_right h (Nat.div_mul_le_self (N h i) p)).trans (span h hh i hi)
  have bound (h : ℕ) (hh : h ∈ Ioc H n) (i : ι) (hi : i ∈ D h)
      (hf : 0 < fail h i) : h ≤ G := by
    apply (Nat.le_div_iff_mul_le (Nat.mul_pos hp hm)).mpr
    calc
      h * (p*m) = m * (p*h) := by ring
      _ ≤ 2*(N h i/p)*(p*h) := Nat.mul_le_mul_right _ (cut h hh i hi hf)
      _ ≤ 2*n := by rw [Nat.mul_assoc]; exact Nat.mul_le_mul_left 2 (base h hh i hi)
  calc
    _ ≤ ∑ h ∈ Ioc H n, if h ≤ G then A else 0 := by
      refine sum_le_sum fun h hh => ?_
      by_cases hg : h ≤ G
      · rw [if_pos hg]
        have hpos : 0 < h := (Nat.zero_le H).trans_lt (mem_Ioc.mp hh).1
        calc
          _ ≤ ∑ _ ∈ D h, C * ((n:ℝ) / (p*(h:ℝ))) / (m:ℝ)^2 := by
            refine sum_le_sum fun i hi => ?_
            apply (le_div_iff₀ (by positivity : 0 < (m:ℝ)^2)).mpr
            apply (paid h hh i hi).trans
            exact mul_le_mul_of_nonneg_left
              ((le_div_iff₀ (by positivity)).mpr (by exact_mod_cast base h hh i hi)) hC
          _ ≤ (8*(h:ℝ)) * (C * ((n:ℝ) / (p*(h:ℝ))) / (m:ℝ)^2) := by
            rw [sum_const, nsmul_eq_mul]
            exact mul_le_mul_of_nonneg_right (by exact_mod_cast count h hh) (by positivity)
          _ = A := by unfold A; field_simp
      · rw [if_neg hg]
        exact sum_nonpos fun i hi => le_of_not_gt fun hf => hg (bound h hh i hi hf)
    _ ≤ (G:ℝ) * A := by
      have hs : (Ioc H n).filter (fun h => h ≤ G) ⊆ Icc 1 G := by
        intro h hh
        obtain ⟨hh,hg⟩ := mem_filter.mp hh
        exact mem_Icc.mpr ⟨(Nat.zero_le H).trans_lt (mem_Ioc.mp hh).1,hg⟩
      rw [← sum_filter, sum_const, nsmul_eq_mul]
      apply mul_le_mul_of_nonneg_right _ hA
      exact Nat.cast_le.mpr (by simpa [Nat.card_Icc] using card_le_card hs)
    _ ≤ (2*(n:ℝ) / ((p:ℝ)*m)) * A := by
      apply mul_le_mul_of_nonneg_right _ hA
      apply (le_div_iff₀ (by positivity)).mpr
      exact_mod_cast Nat.div_mul_le_self (2*n) (p*m)
    _ = _ := by unfold A; field_simp; ring

/-- Put U = n^(1/128) and t = 1/P. The rounded threshold is allowed
to exceed n/(U P). The squared ratio bound is the table width estimate. -/
theorem crowd_rate {P U W L : ℝ} (hp : 0 < p) (hP : 0 < P) (hU : 0 < U)
    (hL : 0 ≤ L) (hn : U^128 = (n:ℝ)) (hm : (n:ℝ)/(U*P) ≤ m)
    (ratio : (P/p)^2 ≤ W*U^112) :
    16*(256*(1/P)*L)*(n:ℝ)^2 / ((p:ℝ)^2*m^3) ≤ 4096*W*L/U^13 := by
  rw [← hn] at hm ⊢
  calc
    _ ≤ 16*(256*(1/P)*L)*(U^128)^2 / ((p:ℝ)^2*(U^128/(U*P))^3) := by
      exact div_le_div₀ (by positivity) le_rfl (by positivity)
        (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) hm _) (by positivity))
    _ = 4096*L*(P/p)^2/U^125 := by field_simp; ring
    _ ≤ 4096*L*(W*U^112)/U^125 := div_le_div_of_nonneg_right
      (mul_le_mul_of_nonneg_left ratio (by positivity)) (by positivity)
    _ = _ := by field_simp

end NTL157.HeightSum

#print axioms NTL157.HeightSum.crowd_sum
#print axioms NTL157.HeightSum.crowd_rate
