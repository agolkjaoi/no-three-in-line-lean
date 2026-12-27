import NTL157.Anisotropic
import NTL157.Kernel
import Mathlib.Algebra.Field.ZMod
import Mathlib.Algebra.GroupWithZero.Units.Equiv

/-! # Exact kernel averages for the D4 phase comparison -/

set_option autoImplicit false
namespace NTL157.Partner

/-- Average the shared-label kernel over all residues of the quadratic form.
The coefficient l can be any integer prime to the label prime p. The caller
must discard the forbidden small equal-label terms before this averaging. -/
theorem lift_mean {p G : ℕ} [Fact p.Prime] (hg : 0 < G) (r s : ℕ) (w l : ℤ)
    (hl : ¬ (p : ℤ) ∣ l) :
    Anisotropic.mean (fun t : ZMod p => Kernel.D (p*G) r s (w + (l*t.val)*G)) =
      Kernel.D G r s w := by
  have h : (l : ZMod p) ≠ 0 := by
    rwa [Ne, ZMod.intCast_zmod_eq_zero_iff_dvd]
  rw [Anisotropic.mean, ZMod.card]
  refine Kernel.average_equiv hg r s w (Equiv.mulLeft₀ (l : ZMod p) h)
    (fun t => l*t.val) ?_
  intro t
  change ((l*t.val : ℤ) : ZMod p) = (l : ZMod p) * t
  simp

/-- A nonzero frequency distributes the external phase uniformly. The
remaining modulus B divides a radius, so its kernel is exactly one. -/
theorem phase_mean {M B r s : ℕ} [Fact M.Prime] (hb : 0 < B) (hr : 0 < r)
    (hs : 0 < s) (hd : B ∣ r) (w m : ℤ) (hm : ¬ (M : ℤ) ∣ m) :
    (∑ θ : ZMod M, Kernel.D (B*M) r s (w+B*m*θ.val)) / M = 1 := by
  have he := lift_mean hb r s w m hm
  rw [Anisotropic.mean, ZMod.card, Kernel.D_exact hb hr hs w
    (Or.inl (dvd_mul_of_dvd_right hd 2))] at he
  simpa only [mul_assoc, mul_comm, mul_left_comm] using he

end NTL157.Partner

#print axioms NTL157.Partner.lift_mean
#print axioms NTL157.Partner.phase_mean
