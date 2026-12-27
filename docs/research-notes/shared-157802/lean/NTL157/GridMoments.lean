import NTL157.GridFamily

/-!
Two grid incidence bounds for the deterministic sweep. The family may
depend on the pivot and on the field. A load envelope is required only
on the chosen directions.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset
open scoped Classical

variable {S : Finset Dir} {w : Dir → ℝ} {K t : ℝ}

private theorem height_range (hg : ∀ d ∈ S, good d) :
    ∀ d ∈ S, ht d ∈ Icc 1 (S.sup ht) :=
  fun d hd => mem_Icc.mpr ⟨ht_pos (hg d hd),Finset.le_sup hd⟩

private theorem count_height (hg : ∀ d ∈ S, good d) (h : ℕ) :
    (S.filter fun d => ht d = h).card ≤ 8*h :=
  shell_union_card (S.sup ht) h S (fun d hd => ⟨hg d hd,Finset.le_sup hd⟩)

private theorem inverse_square (N : ℕ) :
    (∑ h ∈ Icc 1 N, 1/(h:ℝ)^2) ≤ 2 := by
  have sub : Icc 1 N ⊆ insert 1 (Ioc 1 N) := by
    intro h hh
    simp only [mem_Icc, mem_insert, mem_Ioc] at *
    omega
  apply (sum_le_sum_of_subset_of_nonneg sub (fun _ _ _ => by positivity)).trans
  rw [sum_insert (by simp)]
  have hh := HeightSum.tail (H := 1) (by decide) N
  norm_num at hh ⊢
  linarith only [hh]

/-- Each height h contributes at most 8 K⁴/h³. Bounding the last factor
by 1/h² suffices and reuses the four-point sum. -/
theorem fourth_moment (hg : ∀ d ∈ S, good d)
    (hw : ∀ d ∈ S, 0 ≤ w d ∧ w d ≤ K/(ht d:ℝ)) (hk : 0 ≤ K) :
    (∑ d ∈ S, (w d)^4) ≤ 16*K^4 := by
  rw [← sum_fiberwise_of_maps_to (height_range hg)]
  calc
    _ ≤ ∑ h ∈ Icc 1 (S.sup ht), 8*K^4 * (1/(h:ℝ)^2) := by
      refine sum_le_sum fun h hh => ?_
      have hp : (1:ℝ) ≤ h := by exact_mod_cast (mem_Icc.mp hh).1
      have hpos : (0:ℝ) < h := by linarith
      calc
        _ ≤ ∑ _ ∈ S.filter (fun d => ht d = h), (K/(h:ℝ))^4 := by
          refine sum_le_sum fun d hd => ?_
          obtain ⟨hs, he⟩ := mem_filter.mp hd
          rw [← he]
          exact pow_le_pow_left₀ (hw d hs).1 (hw d hs).2 _
        _ ≤ 8*(h:ℝ) * (K/(h:ℝ))^4 := by
          rw [sum_const, nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right (by exact_mod_cast count_height hg h)
            (pow_nonneg (div_nonneg hk hpos.le) _)
        _ = 8*K^4 * (1/(h:ℝ)^3) := by field_simp
        _ ≤ _ := mul_le_mul_of_nonneg_left
          (one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ hp (by decide)))
          (by positivity)
    _ ≤ 8*K^4 * 2 := by
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (inverse_square _) (by positivity)
    _ = _ := by ring

/-- The count is at most 8H², where the largest selected height H
satisfies tH ≤ K. -/
theorem heavy_count (hg : ∀ d ∈ S, good d)
    (hw : ∀ d ∈ S, 0 ≤ w d ∧ w d ≤ K/(ht d:ℝ)) (hk : 0 ≤ K)
    (hp : 0 < t) (hs : ∀ d ∈ S, t < w d) :
    (S.card:ℝ)*t^2 ≤ 8*K^2 := by
  have cap : ((S.sup ht : ℕ):ℝ)*t ≤ K := by
    rcases S.eq_empty_or_nonempty with h|h
    · simpa [h] using hk
    obtain ⟨d,hd,he⟩ := S.exists_mem_eq_sup h ht
    rw [he,mul_comm]
    have pos : (0:ℝ) < ht d := by exact_mod_cast ht_pos (hg d hd)
    exact (le_div_iff₀ pos).mp ((hs d hd).le.trans (hw d hd).2)
  have count : S.card ≤ 8*(S.sup ht)^2 := by
    calc
      _ = ∑ _ ∈ S, (1:ℕ) := by simp
      _ = _ := (sum_fiberwise_of_maps_to (height_range hg) (fun _ => (1:ℕ))).symm
      _ ≤ ∑ _ ∈ Icc 1 (S.sup ht), 8*S.sup ht := by
        refine sum_le_sum fun h hh => ?_
        simpa using (count_height hg h).trans
          (Nat.mul_le_mul_left 8 (mem_Icc.mp hh).2)
      _ = _ := by rw [sum_const, smul_eq_mul, Nat.card_Icc, Nat.add_sub_cancel]; ring
  calc
    _ ≤ 8*((S.sup ht : ℕ):ℝ)^2*t^2 :=
      mul_le_mul_of_nonneg_right (by exact_mod_cast count) (by positivity)
    _ = 8*(((S.sup ht : ℕ):ℝ)*t)^2 := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) cap _) (by norm_num)

end NTL157.GridLine

#print axioms NTL157.GridLine.fourth_moment
#print axioms NTL157.GridLine.heavy_count
