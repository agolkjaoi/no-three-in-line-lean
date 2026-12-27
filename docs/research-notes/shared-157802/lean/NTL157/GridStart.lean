import NTL157.GridLoads
import NTL157.GridMoments

/-! Incidence costs at a pivot of the filtered grid, for every threshold
above both the high-line bound and twice the low-line error. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine

variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} {ε s : ℝ}
    (a : Design n L M E)

theorem incidence (b : a.Margins ε) {f : Grid n → ℝ} (hf : a.Field f)
    (x : Grid n) (low : 2/a.U ≤ s) (high : a.cap ≤ s) :
    ((a.largeDirs x f s).card:ℝ)*s^2 ≤ 8*(6*a.C)^2 ∧
    (∑ d ∈ a.largeDirs x f s, (load x f d)^4) ≤ 16*(6*a.C)^4 := by
  have hp : 0 < s := lt_of_lt_of_le (div_pos (by norm_num) (a.lines b).up) low
  have hk : 0 ≤ 6*a.C := mul_nonneg (by norm_num) b.pos.le
  have hg (d) (hd : d ∈ a.largeDirs x f s) := (a.large_bound b hf x low high hd).1
  have hw (d) (hd : d ∈ a.largeDirs x f s) := (a.large_bound b hf x low high hd).2
  exact ⟨heavy_count (w := load x f) hg hw hk hp (fun _ hd => (mem_filter.mp hd).2),
    fourth_moment hg hw hk⟩

/-- The same array suffices at every pivot and threshold. -/
theorem sweep_start [Fintype E] [Nonempty E] {μ : ℝ} (b : a.Margins ε)
    (e : a.Estimates μ ε) (he : 0 < ε) :
    ∃ f : Grid n → ℝ, a.Exact f ∧ (μ-3*ε)*n < ∑ x ∈ a.sites, f x ∧
      ∀ x : Grid n, ∀ s : ℝ, 2/a.U ≤ s → a.cap ≤ s →
        ((a.largeDirs x f s).card:ℝ)*s^2 ≤ 8*(6*a.C)^2 ∧
        (∑ d ∈ a.largeDirs x f s, (load x f d)^4) ≤ 16*(6*a.C)^4 := by
  obtain ⟨f,hf,hm⟩ := a.exact_selected b e he
  exact ⟨f,hf,hm,fun x _ low high => a.incidence b hf.toField x low high⟩

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.incidence
#print axioms NTL157.GridLine.Design.sweep_start
