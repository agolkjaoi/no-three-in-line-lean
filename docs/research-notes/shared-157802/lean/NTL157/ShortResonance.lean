import NTL157.Tilt

/-!
# D4. Exclusion at zero frequency

Integer coefficients need only be primitive before the two label primes
are inserted. In particular the argument applies to exceptional indices too.
The offsets use the label squares divided by 2001.
-/

set_option autoImplicit false
namespace NTL157.Short

variable {b i c x y z t : ℤ} {M W V : ℕ}

/-- The primitive denominator is at most eight. The residual quadratic
coefficient is a nonzero integer strictly between -2001 and 2001. -/
theorem resonance_gap
    (hc : 1 ≤ c ∧ c ≤ 9) (hx : 1 ≤ x ∧ x ≤ 9) (hy : 1 ≤ y ∧ y ≤ 9)
    (hxy : x ≠ y) (hb : 0 < b) (hi : i ≠ 0) (hg : IsCoprime b i)
    (hm : b*(c-x)-i*(c-y) = 0) :
    b ≤ 8 ∧ ∀ t : ℤ, b*(c^2-x^2)-i*(c^2-y^2) ≠ 2001*t := by
  have hm' := sub_eq_zero.mp hm
  have hcx : c-x ≠ 0 := by
    intro e
    rw [e, mul_zero] at hm'
    have := (mul_eq_zero.mp hm'.symm).resolve_left hi
    omega
  have hcy : c-y ≠ 0 := by
    intro e
    rw [e, mul_zero] at hm'
    exact mul_ne_zero hb.ne' hcx hm'
  have hd : b ∣ c-y := hg.dvd_of_dvd_mul_left ⟨_, hm'.symm⟩
  have hb' : b ≤ 8 := by
    by_contra! h
    exact hcy (Int.eq_zero_of_dvd_of_natAbs_lt_natAbs hd (by omega))
  refine ⟨hb', ?_⟩
  have he : b*(c^2-x^2)-i*(c^2-y^2) = b*(c-x)*(x-y) := by
    calc
      _ = b*(c-x)*(c+x)-i*(c-y)*(c+y) := by ring
      _ = _ := by rw [← hm']; ring
  rw [he]
  have hn := mul_ne_zero (mul_ne_zero hb.ne' hcx) (sub_ne_zero.mpr hxy)
  have hu : |b*(c-x)*(x-y)| ≤ 8*8*8 := by
    rw [abs_mul, abs_mul, abs_of_pos hb]
    exact mul_le_mul (mul_le_mul hb' (abs_le.mpr (by omega)) (abs_nonneg _) (by decide))
      (abs_le.mpr (by omega)) (abs_nonneg _) (by decide)
  intro t
  rw [abs_le] at hu
  omega

/-- A passing pair requires an integer translate within the two window
radii. This is impossible at zero frequency even allowing the pivot
residual to move by V ticks and either predecessor by W ticks. -/
theorem resonance
    (hc : 1 ≤ c ∧ c ≤ 9) (hx : 1 ≤ x ∧ x ≤ 9) (hy : 1 ≤ y ∧ y ≤ 9)
    (hxy : x ≠ y) (hb : 0 < b) (hi : i ≠ 0) (hib : |i| ≤ b)
    (hg : IsCoprime b i) (hm : b*(c-x)-i*(c-y) = 0) (hz : |z| ≤ V)
    (hM : 18*(W+V) < M) :
    ¬ |(M : ℤ)*(b*(c^2-x^2)-i*(c^2-y^2))+(b-i)*z - 2001*M*t| ≤ 2*b*W := by
  obtain ⟨hb', hg'⟩ := resonance_gap hc hx hy hxy hb hi hg hm
  have hp : 0 < (M : ℤ) := by omega
  have hv : |(b-i)*z| ≤ 16*(V : ℤ) := by
    rw [abs_mul]
    rw [abs_le] at hib
    exact mul_le_mul (abs_le.mpr (by omega)) hz (abs_nonneg _) (by decide)
  have hw := mul_le_mul_of_nonneg_right (show 2*b ≤ 16 by omega) (Int.natCast_nonneg W)
  let D := b*(c^2-x^2)-i*(c^2-y^2)-2001*t
  have hD : D ≠ 0 := sub_ne_zero.mpr (hg' t)
  have h₁ : (M : ℤ) ≤ |(M : ℤ)*D| := by
    rw [abs_mul, abs_of_pos hp]
    have hd := abs_pos.mpr hD
    exact le_mul_of_one_le_right hp.le (by omega)
  rw [show (M : ℤ)*(b*(c^2-x^2)-i*(c^2-y^2))+(b-i)*z - 2001*M*t =
      (M : ℤ)*D + (b-i)*z by unfold D; ring]
  rw [le_abs] at h₁
  rw [abs_le] at hv ⊢
  omega

end NTL157.Short

#print axioms NTL157.Short.resonance_gap
#print axioms NTL157.Short.resonance
