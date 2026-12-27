import NTL157.LowRole
import NTL157.Plane

/-!
# D2 to D3. A projected line shift for an arbitrary pair of sites

The pivot and target need not have the same role. Everything except
the slope is absorbed into the projected intercept. In particular this
identity is pointwise in the external data and the pivot residual.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.LowRole
open scoped Classical

variable {B M p L : ℕ} [Fact M.Prime] [NeZero L] {E : Type}
    (s t : Plane.Site L E (ZMod M)) (ℓ : ZMod M →+ ZMod L)

/-- The raw target mass equals its compensated weight times the exact
cyclic test used in the line variance bound. -/
theorem raw {d : ZMod M × ZMod M} {j : ℤ} {k : ℕ}
    (hu : IsUnit (p:ZMod M))
    (hd : t.pos - s.pos = ((j:ZMod M)*d.1,(j:ZMod M)*d.2))
    (period : t.period = B*M*p) (radius : t.radius = B*p*k)
    (proj : B*M*p ∣ L)
    (hl : ∀ v, ZMod.castHom proj (ZMod (B*M*p)) (ℓ v) = JointLift.lift B p hu v)
    (u : ZMod L) (z : E) (V : ZMod M × ZMod M) :
    t.mass ℓ ((s.atPivot ℓ).symm (u,z,V)) =
      t.b*((M:ℝ)/(2*k))*LineVariance.pass hu k
        (ZMod.castHom proj (ZMod (B*M*p)) (u+(t.offset z - s.offset z)))
        j (Slope.dot d V) := by
  have hq := Nat.pos_of_dvd_of_pos proj (NeZero.pos L)
  letI : NeZero (B*M*p) := ⟨hq.ne'⟩
  have hB : B ≠ 0 := by intro h; simp [h] at hq
  have hp : p ≠ 0 := by intro h; simp [h] at hq
  have gain : t.gain = (M:ℝ)/(2*k) := by
    rw [Plane.Site.gain, period, radius]
    push_cast
    field_simp
  have hit (a : ZMod L) (v : ZMod M) :
      Cyclic.hit t.period t.radius (a + ℓ v) ↔
      Cyclic.hit (B*M*p) (B*p*k)
        (ZMod.castHom proj (ZMod (B*M*p)) a + JointLift.lift B p hu v) := by
    rw [period, radius, Cyclic.hit_iff proj, Cyclic.hit_iff (dvd_refl (B*M*p)),
      ZMod.castHom_self, RingHom.id_apply, map_add, hl]
  rw [Plane.Site.mass_along s ℓ t hd, Plane.Site.along, LineVariance.pass, gain]
  simp only [hit, mul_ite, mul_one, mul_zero]

end NTL157.LowRole

#print axioms NTL157.LowRole.raw
