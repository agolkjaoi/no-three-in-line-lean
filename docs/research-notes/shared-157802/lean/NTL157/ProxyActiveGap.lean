import NTL157.AtlasRawForm

/-! Exact common-label obstruction, independent of the short cutoff.
Both site windows keep their own radius. The pivot contributes a third
window with coefficient b-i, and the quadratic lift is nonzero modulo p. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Short
open Label Finset

variable {M P p : ℕ} [Fact M.Prime] [NeZero P] [Fact p.Prime] {E : Type}

theorem common_raw_zero (s x y : Data 2001 M P p E)
    (hx : x.c = s.c) (hy : y.c = s.c)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window)
    (e : E) (L D : ZMod M × ZMod M) (b : ℕ) (i : ℤ)
    (hd : x.position - s.position = (i*D.1, i*D.2))
    (hd' : y.position - s.position = ((b:ℤ)*D.1, (b:ℤ)*D.2))
    (hn : ¬ (p:ℤ) ∣ quadDiff s x y e b i)
    (hg : b*x.radius + i.natAbs*y.radius + ((b:ℤ)-i).natAbs*s.radius < 2001*M) :
    Distinct.raw s x y hP θ u e L = 0 := by
  by_contra h
  unfold Distinct.raw at h
  obtain ⟨v,hv,hv'⟩ := common_tick s x hx hP θ hu e L D i hd (left_ne_zero_of_mul h)
  obtain ⟨w,hw,hw'⟩ := common_tick s y hy hP θ hu e L D b hd' (right_ne_zero_of_mul h)
  let z := (site s hP θ).signed u
  have hz : |z| ≤ s.radius := by
    obtain ⟨hl,hr⟩ := mem_Ico.mp ((site s hP θ).signed_spec hu).1
    exact abs_le.mpr ⟨hl,hr.le⟩
  have hg' : ((b*x.radius:ℕ):ℤ) + ((i.natAbs*y.radius:ℕ):ℤ) +
      |((b:ℤ)-i)*z| < ((2001*M:ℕ):ℤ) := by
    rw [abs_mul,← Int.natCast_natAbs]
    refine lt_of_le_of_lt (add_le_add le_rfl (mul_le_mul_of_nonneg_left hz (by positivity))) ?_
    exact_mod_cast hg
  have eq : ((((b:ℤ)-i)*z + ((2001*M:ℕ):ℤ)*quadDiff s x y e b i : ℤ) :
      ZMod (2001*M*p)) = ((b*v-i*w : ℤ) : ZMod (2001*M*p)) := by
    unfold quadDiff z
    push_cast
    rw [hv',hw']
    push_cast
    ring
  obtain ⟨t, ht⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp eq.symm
  apply gap hg' hn t
  rw [Nat.mul_comm p, show ((b:ℤ)-i)*z + ((2001*M:ℕ):ℤ)*quadDiff s x y e b i
    - ((2001*M*p:ℕ):ℤ)*t = b*v-i*w by omega]
  refine (abs_sub _ _).trans ?_
  rw [abs_mul,abs_mul,abs_of_nonneg (by positivity : 0 ≤ (b:ℤ)),
    Nat.cast_mul,Nat.cast_mul,Int.natCast_natAbs]
  exact add_le_add (mul_le_mul_of_nonneg_left hv (by positivity))
    (mul_le_mul_of_nonneg_left hw (abs_nonneg _))

end NTL157.Short

#print axioms NTL157.Short.common_raw_zero
