import NTL157.ShortCommonForm

/-!
# D4. At a common label retain the full period 2001 M p

The aligned displacement makes the linear slope contribution proportional
to the signed coefficient in this cyclic group. The quadratic terms are
retained exactly until after testing simultaneous support.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Short

open NTL157.Label NTL157.JointLift Finset

variable {M P p : ℕ} {E : Type} [Fact M.Prime] [NeZero P] [Fact p.Prime]

omit [Fact p.Prime] in
private lemma lift_int (a : ℤ) (v : ZMod M) (hp : IsUnit (p : ZMod M)) :
    lift 2001 p hp (a*v) = a * lift 2001 p hp v := by
  simpa only [zsmul_eq_mul] using map_zsmul (lift 2001 p hp) a v

theorem common_tick (s x : Data 2001 M P p E) (hx : x.c = s.c)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window)
    (e : E) (L D : ZMod M × ZMod M) (i : ℤ)
    (hd : x.position - s.position = (i*D.1, i*D.2))
    (h : (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) ≠ 0) :
    ∃ v : ℤ, |v| ≤ x.radius ∧ (v : ZMod (2001*M*p)) =
      ((site s hP θ).signed u : ZMod (2001*M*p)) +
        i * lift 2001 p (divisor_unit hP s.divides) (Slope.dot D L) -
        ((2001*M:ℕ) : ZMod (2001*M*p))*((localQuad x e : ZMod (2001*M*p))-localQuad s e) := by
  rw [Label.raw_relative,localMass] at h
  split at h
  case isFalse => exact (h rfl).elim
  case isTrue hp =>
    obtain ⟨v,hv,hv'⟩ := hp
    obtain ⟨hl,hr⟩ := mem_Ico.mp hv
    refine ⟨v,abs_le.mpr ⟨hl,hr.le⟩,?_⟩
    have hu' : project (2001*M) x.divides u =
        ((site s hP θ).signed u : ZMod (2001*M*p)) := by
      rw [project, ← Cyclic.projected_val]
      symm
      rw [ZMod.intCast_eq_intCast_iff_dvd_sub]
      exact ((site s hP θ).signed_spec hu).2
    have hd' : Slope.dot (x.position - s.position) L = (i : ZMod M) * Slope.dot D L := by
      rw [hd]
      unfold Slope.dot
      dsimp
      ring
    rw [hv', relativeResidual, hx, sub_self, zero_mul, add_zero, hd', lift_int, hu']
    unfold whole localQuad
    push_cast
    ring

end NTL157.Short

#print axioms NTL157.Short.common_tick
