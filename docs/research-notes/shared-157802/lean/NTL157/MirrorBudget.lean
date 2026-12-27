import NTL157.MirrorCost
import NTL157.MirrorOrder

/-! Reindex all weighted radial spans simultaneously off a finite set of
slopes. The cost transfer splits at exceptional slopes without paying extra. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

variable {u : ℕ} {P : Plan u} {a : Density}

def Half (P : Plan u) (a : Density) : Prop :=
  ∀ z, interior z → (∃ r, estate P.v r z) → z.2 < z.1 → Budget (P.role z) (P.J a z)

variable (R : Reflects P a)
include R

theorem chords_mirror (z : ℝ × ℝ) (hz : interior z) (hr : ∃ r, estate P.v r z) (c : Chart) :
    ∃ s : Finset ℝ, ∀ t, t ∉ s → ∀ r, P.J a z c r t = P.J a z.swap (flipChart c) r t := by
  choose t₀ ht₀ using fun i => bad_slope (P.v.value i) (R.active i) z c
  refine ⟨univ.image t₀,?_⟩
  intro t ht r
  have hh (i : Fin u) : t ≠ t₀ i := fun he =>
    ht (mem_image.mpr ⟨i,mem_univ _,he.symm⟩)
  unfold Plan.J
  rw [sum_filter,sum_filter,← Equiv.sum_comp R.perm (fun i =>
    if P.v.role i = r then a.g (P.v.cell i) * spanLength z.swap (flipChart c)
      (P.zone z.swap i) t else 0)]
  refine sum_congr rfl fun i _ => ?_
  rw [R.labels,R.weights,span_mirror R z i hz hr c t (ht₀ i t (hh i))]

theorem budget_mirror (z : ℝ × ℝ) (hz : interior z) (hr : ∃ r, estate P.v r z)
    (h : Budget (P.role z.swap) (P.J a z.swap)) : Budget (P.role z) (P.J a z) := by
  choose s hs using chords_mirror R z hz hr
  rw [(at_mirror R z hz hr).2.1] at h
  exact transfer _ _ _ flipChart s hs h

theorem priced_of_half
    (hdiag : ∀ i z, estate P.v i z → z.1 ≠ z.2)
    (h : Half P a) : P.priced a := by
  intro z hz hr
  obtain ⟨i,hi⟩ := hr
  rcases lt_or_gt_of_ne (hdiag i z hi) with hlt|hgt
  · exact budget_mirror R z hz ⟨i,hi⟩
      (h z.swap (swap_interior hz) ⟨R.perm i,(R.sites i z).mpr hi⟩ hlt)
  · exact h z hz ⟨i,hi⟩ hgt

end NTL157.Mirror

#print axioms NTL157.Mirror.chords_mirror
#print axioms NTL157.Mirror.budget_mirror
#print axioms NTL157.Mirror.priced_of_half
