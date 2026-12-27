import NTL157.Plane

/-!
# Part D5. Joint distribution of the signed tick and external phase

Under the uniform law on the passing pivot window and the external
space, each pair of signed tick and phase value occurs equally often.
Only the external factorization is needed. The rest of the external
data and the lift of the common intercept may be left unspecified.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane.Site
open Finset
open scoped Classical

variable {L : ℕ} [NeZero L] {E K : Type} (s : Site L E K)

private theorem representative {u : ZMod L} (hu : u ∈ s.window) :
    ∃! z ∈ Cyclic.ticks s.radius, (s.period:ℤ) ∣ (u.val:ℤ) - z :=
  (Cyclic.hit_unique s.divides s.fits u).mp (mem_filter.mp hu).2

/-- The signed representative in the half-open pivot window, extended
by zero outside the window. -/
def signed (u : ZMod L) : ℤ :=
  if h : u ∈ s.window then Classical.choose (s.representative h).exists else 0

theorem signed_spec {u : ZMod L} (hu : u ∈ s.window) :
    s.signed u ∈ Cyclic.ticks s.radius ∧ (s.period:ℤ) ∣ (u.val:ℤ) - s.signed u := by
  rw [signed, dif_pos hu]
  exact Classical.choose_spec (s.representative hu).exists

theorem signed_eq {u : ZMod L} (hu : u ∈ s.window)
    {t : ℤ} (ht : t ∈ Cyclic.ticks s.radius) (hd : (s.period:ℤ) ∣ (u.val:ℤ) - t) :
    s.signed u = t :=
  (s.representative hu).unique (s.signed_spec hu) ⟨ht,hd⟩

/-- Summation over the pivot window projected from the common period. -/
theorem signed_sum (g : ℤ → ℝ) :
    (s.period:ℝ) * (∑ u ∈ s.window, g (s.signed u)) =
      (L:ℝ) * ∑ t ∈ Cyclic.ticks s.radius, g t := by
  have hp : 0 < s.period := lt_of_lt_of_le (Nat.mul_pos (by decide) s.positive) s.fits
  have h := Cyclic.hit_filter_signed hp s.divides s.fits (0:ZMod L)
    (fun u => g (s.signed u)) g (by
      intro u t ht hd
      rw [add_zero] at hd
      have hu : u ∈ s.window := mem_filter.mpr
        ⟨mem_univ _,t,(mem_Ico.mp ht).1,(mem_Ico.mp ht).2,hd⟩
      rw [s.signed_eq hu ht hd])
  simpa only [window, add_zero, nsmul_eq_mul] using h

variable {M : ℕ} [Fact M.Prime] [Fintype E] [Nonempty E]

/-- The two normalized expectations agree for every function of the
signed tick and external phase, even for a full-period pivot window. -/
theorem signed_law (s : Site L E (ZMod M)) {F : Type} [Fintype F]
    (e : E ≃ ZMod M × F) (f : ℤ → ZMod M → ℝ) :
    (∑ u ∈ s.window, ∑ z : E, f (s.signed u) (e z).1) /
      ((s.window.card:ℝ)*Fintype.card E) =
    (∑ t ∈ Cyclic.ticks s.radius, ∑ θ : ZMod M, f t θ) / (2*(s.radius:ℝ)*M) := by
  have hp : 0 < s.period := lt_of_lt_of_le (Nat.mul_pos (by decide) s.positive) s.fits
  have hc : s.window.card * s.period = L*(2*s.radius) :=
    Cyclic.hit_count hp s.divides s.fits
  have hw : 0 < s.window.card := Nat.pos_of_mul_pos_right
    (hc.symm ▸ Nat.mul_pos (NeZero.pos L) (Nat.mul_pos (by decide) s.positive))
  have hw' : (s.window.card:ℝ) * s.period = (L:ℝ)*(2*s.radius) := by exact_mod_cast hc
  have he : Fintype.card E = M * Fintype.card F := by
    rw [Fintype.card_congr e,Fintype.card_prod,ZMod.card]
  have hf (t : ℤ) : (∑ z : E, f t (e z).1) = (Fintype.card F:ℝ) * ∑ θ, f t θ := by
    rw [Fintype.sum_equiv e _ (fun p => f t p.1) (fun _ => rfl),
      Fintype.sum_prod_type]
    simp only [sum_const,card_univ,nsmul_eq_mul,mul_sum]
  have hs := s.signed_sum (fun t => ∑ θ, f t θ)
  have hl : (s.window.card:ℝ) * Fintype.card E ≠ 0 :=
    (mul_pos (Nat.cast_pos.mpr hw) (Nat.cast_pos.mpr Fintype.card_pos)).ne'
  have hr : (2:ℝ) * s.radius * M ≠ 0 :=
    (mul_pos (mul_pos (by norm_num) (Nat.cast_pos.mpr s.positive))
      (Nat.cast_pos.mpr (NeZero.pos M))).ne'
  rw [div_eq_div_iff hl hr, he, Nat.cast_mul]
  simp_rw [hf, ← mul_sum]
  apply mul_left_cancel₀ (show (s.period:ℝ) ≠ 0 by exact_mod_cast hp.ne')
  calc
    _ = ((s.period:ℝ) * ∑ u ∈ s.window, ∑ θ, f (s.signed u) θ)
        * (Fintype.card F * (2*(s.radius:ℝ)*M)) := by ring
    _ = ((s.window.card:ℝ)*s.period) *
        (∑ t ∈ Cyclic.ticks s.radius, ∑ θ, f t θ) * M * Fintype.card F := by
      rw [hs, hw']
      ring
    _ = _ := by ring

end NTL157.Plane.Site

#print axioms NTL157.Plane.Site.signed_spec
#print axioms NTL157.Plane.Site.signed_eq
#print axioms NTL157.Plane.Site.signed_sum
#print axioms NTL157.Plane.Site.signed_law
