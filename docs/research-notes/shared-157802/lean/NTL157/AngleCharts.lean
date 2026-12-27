import NTL157.AngleChartsRay
import NTL157.AngleChartsRound

/-! A nonnegative cost over all primitive board directions is bounded
by the cost on the axes and diagonals plus the four open charts. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open GridLine Finset

theorem charts {n : ℕ} (f : Dir → ℝ) (hf : ∀ d, 0 ≤ f d) :
    (∑ d ∈ dirs 0 n, f d) ≤ (∑ d ∈ shell 1, f d) +
      ∑ c : Chart, ∑ k ∈ slopes n, f (ray c k) := by
  rw [← sum_filter_add_sum_filter_not (dirs 0 n) (fun d => ht d = 1)]
  apply add_le_add
  · refine sum_le_sum_of_subset_of_nonneg ?_ (fun d _ _ => hf d)
    intro d hd
    obtain ⟨hd₁,hd₂⟩ := mem_filter.mp hd
    exact mem_shell.mpr ⟨(mem_dirs.mp hd₁).1,hd₂⟩
  · let S := (univ : Finset Chart) ×ˢ slopes n
    let r := fun q : Chart × Index => ray q.1 q.2
    calc
      _ ≤ ∑ d ∈ S.image r, f d := by
        refine sum_le_sum_of_subset_of_nonneg ?_ (fun d _ _ => hf d)
        intro d hd
        obtain ⟨hd₁,hd₂⟩ := mem_filter.mp hd
        obtain ⟨c,k,hk,he⟩ := ray_cover hd₁ hd₂
        exact mem_image.mpr ⟨(c,k),mem_product.mpr ⟨mem_univ _,hk⟩,he⟩
      _ ≤ ∑ q ∈ S, f (r q) := sum_image_le_of_nonneg (f := f) (fun d _ => hf d)
      _ = _ := by unfold S r; rw [sum_product]

end NTL157.Angle

#print axioms NTL157.Angle.charts
