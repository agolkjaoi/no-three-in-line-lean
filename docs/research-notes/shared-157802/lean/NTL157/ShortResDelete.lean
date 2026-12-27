import NTL157.ShortResonance
import NTL157.ShortSupport

/-! D4. Discard resonance before any mesh approximation. -/

set_option autoImplicit false
namespace NTL157.Short

/-- Both comparison and exact product vanish with distinct predecessor
labels and zero frequency. The actual mesh coefficients a,d can include
the two label primes. We do not assume that a and d are coprime. -/
theorem resonance_delete {b i c x y z a d C U T w : ℤ} {M W V r s : ℕ}
    (hc : 1 ≤ c ∧ c ≤ 9) (hx : 1 ≤ x ∧ x ≤ 9) (hy : 1 ≤ y ∧ y ≤ 9)
    (hxy : x ≠ y) (hb : 0 < b) (hi : i ≠ 0) (hib : |i| ≤ b)
    (hg : IsCoprime b i) (hm : b*(c-x)-i*(c-y) = 0) (hz : |z| ≤ V)
    (hM : 18*(W+V) < M) (hw : (r : ℤ)+s ≤ 2*b*W)
    (he : w = (M : ℤ)*(b*(c^2-x^2)-i*(c^2-y^2))+(b-i)*z)
    (hd : ((2001*M : ℕ) : ℤ) ∣ U-T-w) :
    Kernel.D (2001*M) r s w = 0 ∧ ∀ j, ¬ Tilt.passes (2001*M) r s a d C U T j := by
  have h (t : ℤ) : ¬ |w - ((2001*M : ℕ) : ℤ)*t| ≤ (r : ℤ)+s := by
    rw [he]
    push_cast
    exact fun hlt => resonance hc hx hy hxy hb hi hib hg hm hz hM (hlt.trans hw)
  constructor
  · refine le_antisymm (le_of_not_gt ?_) (by unfold Kernel.D; positivity)
    intro hp
    obtain ⟨t, ht⟩ := support hp
    exact h t ht
  · intro j hp
    obtain ⟨t, ht⟩ := pass_support hd hp
    exact h t ht

end NTL157.Short

#print axioms NTL157.Short.resonance_delete
