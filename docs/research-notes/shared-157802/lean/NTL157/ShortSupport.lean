import NTL157.Kernel
import NTL157.Anisotropic
import Mathlib.Algebra.Field.ZMod

/-!
# D4. A strict support test before averaging over the form

The kernel and the actual conjunction of tests both force the difference of
the two offsets to lie within the sum of the radii of a period multiple.
This necessary condition does not require coprimality, nor any count of
boundary strips. For three equal labels, a nonzero residue of the quadratic
form creates a gap of at least one base period G.
-/

set_option autoImplicit false
open Finset NTL157.Cyclic NTL157.Tilt

namespace NTL157.Short

/-- Integer version of the support condition, with both endpoints allowed. -/
theorem support {N r s : ℕ} {w : ℤ} (hd : 0 < Kernel.D N r s w) :
    ∃ t : ℤ, |w - (N : ℤ)*t| ≤ (r : ℤ)+s := by
  have hc : 0 < (pairs N r s w).card := by
    by_contra! h
    simp [Kernel.D, Nat.eq_zero_of_le_zero h] at hd
  obtain ⟨⟨x,y⟩, hxy⟩ := card_pos.mp hc
  obtain ⟨hm, k, he⟩ := mem_filter.mp hxy
  simp only [mem_product, ticks, mem_Ico] at hm
  change x - y - w = (N : ℤ) * k at he
  refine ⟨-k, ?_⟩
  rw [mul_neg]
  exact abs_le.mpr ⟨by omega, by omega⟩

/-- Exact simultaneous passes also imply support. Using closed endpoints
here covers the reversed second interval when the first step is negative. -/
theorem pass_support {N r s : ℕ} {a b C U T j w : ℤ}
    (h : (N : ℤ) ∣ U-T-w) (hp : passes N r s a b C U T j) :
    ∃ t : ℤ, |w - (N : ℤ)*t| ≤ (r : ℤ)+s := by
  obtain ⟨d,hd⟩ := h
  obtain ⟨m,l,hx,hy⟩ := hp
  have he : w - (N : ℤ)*(b*m-a*l-d) =
      (C*j+U-N*b*m) - (C*j+T-N*a*l) := by
    linarith only [hd]
  refine ⟨b*m-a*l-d, ?_⟩
  rw [he]
  split at hy <;> exact abs_le.mpr ⟨by omega, by omega⟩

/-- A nonzero residue modulo p separates the two windows at period pG.
The inequality must be strict since the necessary support test is closed. -/
theorem gap {G p r s : ℕ} {w n : ℤ}
    (hg : (r : ℤ)+s+|w| < G) (hn : ¬ (p : ℤ) ∣ n) (t : ℤ) :
    ¬ |w + G*n - ((p*G : ℕ) : ℤ)*t| ≤ (r : ℤ)+s := by
  intro h
  have h₁ : 1 ≤ |n - p*t| := by
    have hne : n ≠ (p : ℤ)*t := fun he => hn ⟨t,he⟩
    have hp := abs_pos.mpr (sub_ne_zero.mpr hne)
    omega
  apply (not_le.mpr hg)
  calc
    (G : ℤ) ≤ G * |n - p*t| := le_mul_of_one_le_right (by omega) h₁
    _ = |w + G*n - ((p*G : ℕ) : ℤ)*t - w| := by
      rw [Nat.cast_mul, show w + G*n - (p : ℤ)*G*t - w = G*(n-p*t) by ring,
        abs_mul, abs_of_nonneg (by omega : 0 ≤ (G : ℤ))]
    _ ≤ _ := (abs_sub _ _).trans (add_le_add_left h _)

/-- The uniform cutoff for a given b implies the pointwise gap. -/
theorem common_gap {b i z : ℤ} {W V G r s : ℕ}
    (hb : 0 < b) (hi : |i| ≤ b) (hz : |z| ≤ V)
    (hgap : 2*b*((W : ℤ)+V) < G) (hwidth : (r : ℤ)+s ≤ 2*b*W) :
    (r : ℤ)+s+|(b-i)*z| < G := by
  have hz' : |(b-i)*z| ≤ 2*b*V := by
    rw [abs_mul]
    have h₁ := abs_le.mp hi
    exact mul_le_mul (abs_le.mpr ⟨by omega, by omega⟩) hz (abs_nonneg _) (by omega)
  rw [mul_add] at hgap
  exact lt_of_le_of_lt (add_le_add hwidth hz') hgap

/-- For a surviving index and three equal labels the unaveraged
kernel cannot be positive. -/
theorem equal_delete {b i z σ : ℤ} {W V G r s p : ℕ}
    (hb : 0 < b) (hi : |i| ≤ b) (hz : |z| ≤ V)
    (hgap : 2*b*((W : ℤ)+V) < G) (hwidth : (r : ℤ)+s ≤ 2*b*W)
    (hσ : ¬ (p : ℤ) ∣ i*b*(b-i)*σ) :
    ¬ 0 < Kernel.D (p*G) r s ((b-i)*z + G*(i*b*(b-i)*σ)) := by
  intro hd
  obtain ⟨t, ht⟩ := support hd
  exact gap (common_gap hb hi hz hgap hwidth) hσ t ht

/-- In the actual draw the nonzero residue is automatic once the
displacement and the three coefficient factors survive the exceptions. -/
theorem anisotropic_residue {p : ℕ} [Fact p.Prime] {q : Excess.Form (ZMod p)}
    {v : ZMod p × ZMod p} {i b σ : ℤ} (hq : q ∈ Anisotropic.forms (ZMod p))
    (hv : v ≠ 0) (hσ : (σ : ZMod p) = Excess.eval q v)
    (hcoeff : ¬ (p : ℤ) ∣ i*b*(b-i)) : ¬ (p : ℤ) ∣ i*b*(b-i)*σ := by
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd, Int.cast_mul, hσ]
  rw [← ZMod.intCast_zmod_eq_zero_iff_dvd] at hcoeff
  exact mul_ne_zero hcoeff (Anisotropic.eval_ne_zero hq hv)

/-- Both the main term and the exact test vanish before averaging over
all residues. Only the congruence of the two scaled offsets matters. -/
theorem anisotropic_delete {p : ℕ} [Fact p.Prime] {q : Excess.Form (ZMod p)}
    {v : ZMod p × ZMod p} {i b σ z C U T : ℤ} {G r s : ℕ}
    (hq : q ∈ Anisotropic.forms (ZMod p)) (hv : v ≠ 0)
    (hσ : (σ : ZMod p) = Excess.eval q v) (hcoeff : ¬ (p : ℤ) ∣ i*b*(b-i))
    (hg : (r : ℤ)+s+|(b-i)*z| < G)
    (hd : ((p*G : ℕ) : ℤ) ∣ U-T-((b-i)*z + G*(i*b*(b-i)*σ))) :
    Kernel.D (p*G) r s ((b-i)*z + G*(i*b*(b-i)*σ)) = 0 ∧
      ∀ j, ¬ passes (p*G) r s i b C U T j := by
  have h := gap hg (anisotropic_residue hq hv hσ hcoeff)
  constructor
  · refine le_antisymm (le_of_not_gt ?_) (by unfold Kernel.D; positivity)
    intro hp
    obtain ⟨t, ht⟩ := support hp
    exact h t ht
  · intro j hp
    obtain ⟨t, ht⟩ := pass_support hd hp
    exact h t ht

end NTL157.Short

#print axioms NTL157.Short.support
#print axioms NTL157.Short.pass_support
#print axioms NTL157.Short.gap
#print axioms NTL157.Short.common_gap
#print axioms NTL157.Short.equal_delete
#print axioms NTL157.Short.anisotropic_residue
#print axioms NTL157.Short.anisotropic_delete
