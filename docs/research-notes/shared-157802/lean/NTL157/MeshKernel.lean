import NTL157.MeshKernelProduct
import NTL157.MeshPlane

/-! Common and distinct periods of the D4 kernel comparison, applied
directly to original site products. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Label JointLift Finset
open scoped Classical

variable {n M B P p q p₀ : ℕ} [Fact M.Prime] [NeZero B] [NeZero p]
    [NeZero P] {E : Type}
    (s : Data B M P p₀ E) (x : Data B M P p E)

/-- The equal-period comparison. -/
theorem kernel_same (y : Data B M P p E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M*P)) (e : E) {D : ZMod M × ZMod M} {i b : ℤ}
    (hD : D ≠ 0) (hd : x.position-s.position = (i*D.1,i*D.2))
    (he : y.position-s.position = (b*D.1,b*D.2))
    (hn : 0 < n) (hM : n^12 ≤ M)
    (ht : 1/(n:ℝ) ≤ width B M p x.radius) (hu : 1/(n:ℝ) ≤ width B M p y.radius)
    (hi : i ≠ 0) (hi' : i.natAbs ≤ n^2) (hb : 0 < b) (hb' : b.natAbs ≤ n^2)
    (hg : IsCoprime i b) :
    (∑ V, Distinct.raw s x y hP θ u e V)/(M:ℝ)^2 ≤
      x.mass*y.mass * (Kernel.D (B*M*p) (b.natAbs*x.radius) (i.natAbs*y.radius)
        (b*offset s x hP θ u e-i*offset s y hP θ u e) + 4/(n:ℝ)^8) := by
  rw [raw_same s x hP θ u e y hD hd he]
  exact kernel_product _ _ _ _ hn (NeZero.pos (B*M*p)) hM
    (dvd_mul_of_dvd_left (dvd_mul_left M B) p)
    x.nonneg y.nonneg x.positive y.positive x.fits y.fits ht hu hi hi' hb hb' hg rfl rfl

/-- After multiplying the steps by the opposite label primes,
the kernel period reduces to the common period B*M. -/
theorem kernel_cross [NeZero q] (y : Data B M P q E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M*P)) (e : E) {D : ZMod M × ZMod M} {i b : ℤ}
    (hD : D ≠ 0) (hd : x.position-s.position = (i*D.1,i*D.2))
    (he : y.position-s.position = (b*D.1,b*D.2))
    (hn : 0 < n) (hM : n^12 ≤ M)
    (ht : 1/(n:ℝ) ≤ width B M p x.radius) (hu : 1/(n:ℝ) ≤ width B M q y.radius)
    (hi : i ≠ 0) (hi' : i.natAbs*q ≤ n^2) (hb : 0 < b) (hb' : b.natAbs*p ≤ n^2)
    (hg : IsCoprime (i*q) (b*p)) :
    (∑ V, Distinct.raw s x y hP θ u e V)/(M:ℝ)^2 ≤
      x.mass*y.mass * (Kernel.D (B*M) (b.natAbs*x.radius) (i.natAbs*y.radius)
        (b*offset s x hP θ u e-i*offset s y hP θ u e) + 4/(n:ℝ)^8) := by
  rw [raw_cross s x y hP θ u e hD hd he]
  refine kernel_product _ _ _ _ hn (NeZero.pos (B*M)) hM (dvd_mul_left M B)
    x.nonneg y.nonneg x.positive y.positive x.fits y.fits ht hu
    (mul_ne_zero hi (by exact_mod_cast NeZero.ne q)) ?_
    (mul_pos hb (by exact_mod_cast NeZero.pos p)) ?_ hg ?_ ?_
  · simpa only [Int.natAbs_mul, Int.natAbs_natCast] using hi'
  · simpa only [Int.natAbs_mul, Int.natAbs_natCast] using hb'
  · push_cast
    ring
  · push_cast
    ring

end NTL157.Mesh

#print axioms NTL157.Mesh.kernel_same
#print axioms NTL157.Mesh.kernel_cross
