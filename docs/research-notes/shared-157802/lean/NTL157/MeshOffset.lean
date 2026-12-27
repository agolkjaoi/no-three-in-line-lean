import NTL157.MeshPlaneGrid
import NTL157.ShortResidual
import NTL157.Kernel

/-! Project each fixed offset to 2001 M. The larger periods only
matter for the quadratic lifts, which vanish under this projection. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Label JointLift Finset
open scoped Classical

variable {M P p q p₀ : ℕ} [Fact M.Prime] [NeZero P] [NeZero p]
    {E : Type}

/-- On the pivot window the affine offset has a single formula
modulo 2001 M for every label and external draw. -/
theorem offset_tick (s : Data 2001 M P p₀ E) (x : Data 2001 M P p E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window) (e : E) :
    (offset s x hP θ u e : ZMod (2001*M)) =
      ((site s hP θ).signed u : ZMod (2001*M)) + M*((s.c:ZMod (2001*M))^2-x.c^2)
        + 2001*((s.c:ZMod (2001*M))-x.c)*(θ e).val := by
  have hc : ZMod.castHom (dvd_mul_right (2001*M) p) (ZMod (2001*M))
      (project (2001*M) x.divides u) = ((site s hP θ).signed u : ZMod (2001*M)) := by
    have hh : ZMod.castHom (dvd_mul_right (2001*M) p) (ZMod (2001*M))
        (project (2001*M) x.divides u) =
        ZMod.castHom (dvd_mul_right (2001*M) P) (ZMod (2001*M)) u := by
      rw [← ZMod.natCast_zmod_val u,map_natCast,map_natCast,map_natCast]
    rw [hh,← Cyclic.projected_val,eq_comm,ZMod.intCast_eq_intCast_iff_dvd_sub]
    exact dvd_trans (show ((2001*M:ℕ):ℤ) ∣ ((2001*M*p₀:ℕ):ℤ) by
      rw [Nat.cast_mul (2001*M) p₀]; exact dvd_mul_right _ _) ((site s hP θ).signed_spec hu).2
  let v := ((s.c:ZMod M)-x.c)*θ e
  have hv : ((2001*v.val:ℕ) : ZMod (2001*M)) =
      2001*((s.c:ZMod (2001*M))-x.c)*(θ e).val := by
    have hm : (M:ℤ) ∣ (v.val:ℤ) - ((s.c:ℤ)-x.c)*(θ e).val := by
      rw [← ZMod.intCast_eq_intCast_iff_dvd_sub]
      simp [v]
    have ht := mul_dvd_mul_left (2001:ℤ) hm
    rw [mul_sub] at ht
    have hz := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ (2001*M)).mpr
      (by simpa only [Nat.cast_mul,Nat.cast_ofNat] using ht)
    push_cast at hz ⊢
    rw [← hz]
    ring
  rw [offset,Cyclic.projected_val (dvd_mul_right (2001*M) p)]
  simp only [Distinct.base,Distinct.delta,whole,map_add,map_sub,map_natCast,hc,project_base]
  rw [hv]
  push_cast
  have hz : (2001:ZMod (2001*M))*M = 0 := by
    simpa only [Nat.cast_mul, Nat.cast_ofNat] using ZMod.natCast_self (2001*M)
  rw [hz]
  ring

variable [NeZero q] (d : Short.Triple) (s : Data 2001 M P p₀ E)
    (x : Data 2001 M P p E) (y : Data 2001 M P q E)
    (hc : d.c = s.c) (hx : d.x = x.c) (hy : d.y = y.c)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window) (e : E) (b i : ℤ)
include hc hx hy hu

/-- The signed difference in the mesh is the phase from the short-pair
analysis modulo the common period. No size cutoff is needed. -/
theorem offset_pair :
    ((b*offset s x hP θ u e - i*offset s y hP θ u e:ℤ):ZMod (2001*M)) =
      (d.phase b i ((site s hP θ).signed u) (θ e):ZMod (2001*M)) := by
  rw [Short.Triple.phase,Short.Triple.freq,Short.Triple.offset,hc,hx,hy]
  push_cast
  rw [offset_tick s x hP θ hu e,offset_tick s y hP θ hu e]
  ring

/-- Kernel equality at all radii. -/
theorem kernel_offset (r t : ℕ) :
    Kernel.D (2001*M) r t (b*offset s x hP θ u e - i*offset s y hP θ u e) =
    Kernel.D (2001*M) r t (d.phase b i ((site s hP θ).signed u) (θ e)) :=
  Kernel.periodic ((ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp
    (offset_pair d s x y hc hx hy hP θ hu e b i).symm) r t

end NTL157.Mesh

#print axioms NTL157.Mesh.offset_tick
#print axioms NTL157.Mesh.offset_pair
#print axioms NTL157.Mesh.kernel_offset
