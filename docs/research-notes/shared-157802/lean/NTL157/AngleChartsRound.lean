import NTL157.AngleBase

/-! At most h numerators occur at height h, so a loss of
5/(n*h) per open slope sums to at most five per chart. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle

open Finset
variable {n : ℕ}

theorem numerator_count (h : ℕ) :
    ((slopes n).filter fun k => k.1 = h).card ≤ h := by
  apply le_trans _ (card_range h).le
  apply card_le_card_of_injOn Prod.snd
  · intro k hk
    obtain ⟨hs,he⟩ := mem_filter.mp hk
    exact mem_range.mpr (he ▸ (mem_slopes.mp hs).2.2.2.1)
  · intro k hk l hl he
    exact Prod.ext ((mem_filter.mp hk).2.trans (mem_filter.mp hl).2.symm) he

theorem rounding (hn : 1 ≤ n) :
    (∑ k ∈ slopes n, (4 / ((n:ℝ)*k.1) + 1 / (n:ℝ)^2)) ≤ 5 := by
  have hp : 0 < (n:ℝ) := by positivity
  rw [← sum_fiberwise_of_maps_to (t := Icc 1 n) (g := Prod.fst)
    (fun _ hk => mem_Icc.mpr ⟨(mem_slopes.mp hk).1,(mem_slopes.mp hk).2.1⟩)]
  calc
    _ ≤ ∑ _h ∈ Icc 1 n, 5/(n:ℝ) := by
      refine sum_le_sum fun h hh => ?_
      obtain ⟨hl,hu⟩ := mem_Icc.mp hh
      have h₀ : 0 < (h:ℝ) := by positivity
      have h₁ : (h:ℝ) ≤ n := Nat.cast_le.mpr hu
      calc
        _ ≤ ∑ _k ∈ (slopes n).filter (fun k => k.1 = h), 5/((n:ℝ)*h) := by
          refine sum_le_sum fun k hk => ?_
          rw [(mem_filter.mp hk).2]
          field_simp
          linarith only [h₁]
        _ ≤ (h:ℝ) * (5/((n:ℝ)*h)) := by
          rw [sum_const,nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (numerator_count h)) (by positivity)
        _ = 5/(n:ℝ) := by field_simp
    _ = 5 := by
      rw [sum_const,nsmul_eq_mul,Nat.card_Icc,Nat.add_sub_cancel]
      field_simp

end NTL157.Angle

#print axioms NTL157.Angle.numerator_count
#print axioms NTL157.Angle.rounding
