import NTL157.TuneMass
import NTL157.TuneWalls
import NTL157.TunePixel

/-! Erase any part of a union of finitely many proper affine lines.
Points of zero density can also be skipped without a geometric condition. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine Finset
open scoped Classical

namespace Density
variable {n w : ℕ} (a : Density) (S : Finset (Grid n))

def Covered (d : Fin w → Wall) : Prop :=
  ∀ x, x ∉ S → 0 < a.g (pixel2 x) → ∃ i, (d i).onGrid x

def sample (x : Grid n) := a.g (pixel2 x)/n

theorem missing {d : Fin w → Wall} (h : a.Covered S d) :
    ∑ x ∈ univ \ S, a.g (pixel2 x) ≤ 9*w*n := by
  let f (x : Grid n) := a.g (pixel2 x)
  let T := (univ \ S).filter fun x => 0 < f x
  have ht : T.card ≤ w*n := wall_bound T d (fun x hx =>
    h x (mem_sdiff.mp (mem_filter.mp hx).1).2 (mem_filter.mp hx).2)
  have he : ∑ x ∈ T, f x = ∑ x ∈ univ \ S, f x := by
    apply sum_subset (filter_subset _ _)
    intro x hx ht'
    exact le_antisymm (le_of_not_gt fun hz => ht' (mem_filter.mpr ⟨hx,hz⟩)) (a.nonneg _)
  change ∑ x ∈ univ \ S, f x ≤ _
  rw [← he]
  calc
    _ ≤ ∑ _x ∈ T, (9:ℝ) := sum_le_sum fun x _ => a.upper _
    _ = (T.card:ℝ)*9 := by rw [sum_const,nsmul_eq_mul]
    _ ≤ _ := by
      have hh : (T.card:ℝ) ≤ (w:ℝ)*n := by exact_mod_cast ht
      linarith only [hh]

theorem sample_mass {d : Fin w → Wall} (h : a.Covered S d) (hn : massStart w ≤ n) :
    (tableMass - tol/2)*n ≤ ∑ x ∈ S, a.sample x := by
  have hp : 0 < n := by unfold massStart at hn; omega
  have hs := a.sample_sum (@pixel2 n) pixel_card
  have hi := (pixel_price hn).trans hs
  rw [← sum_sdiff (subset_univ S)] at hi
  unfold sample
  simp only [div_eq_mul_inv (a.g _), ← sum_mul]
  rw [← div_eq_mul_inv, le_div_iff₀ (Nat.cast_pos.mpr hp : 0 < (n:ℝ))]
  linarith only [hi,a.missing S h]

end Density

end NTL157.Tune

#print axioms NTL157.Tune.Density.missing
#print axioms NTL157.Tune.Density.sample_mass
