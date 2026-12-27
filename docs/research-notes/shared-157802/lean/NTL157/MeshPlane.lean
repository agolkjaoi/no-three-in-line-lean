import NTL157.MeshPlaneGrid
import NTL157.MeshCount

/-! Exact change from the original slope plane to the signed affine mesh.
The two sites may use the same label prime or different primes. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Label JointLift Finset
open scoped Classical

variable {M B P p q p₀ : ℕ} [Fact M.Prime] [NeZero B] [NeZero p] [NeZero q]
    [NeZero P] {E : Type}
    (s : Data B M P p₀ E) (x : Data B M P p E) (y : Data B M P q E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M*P)) (e : E)

/-- At every fixed intercept and external draw, the raw slope mean of
the two masses is the discrete average of the mesh values. -/
theorem raw_plane {D : ZMod M × ZMod M} {i b a d : ℤ} {h : ZMod M}
    (hD : D ≠ 0) (hd : x.position-s.position = (i*D.1,i*D.2))
    (he : y.position-s.position = (b*D.1,b*D.2)) (hh : h ≠ 0)
    (ha : (i:ZMod M)*h = p*(a:ZMod M)) (hb : (b:ZMod M)*h = q*(d:ZMod M)) :
    (∑ V, Distinct.raw s x y hP θ u e V)/(M:ℝ)^2 =
      (∑ j : ZMod M, val B M p x.radius x.mass a (offset s x hP θ u e) j *
        val B M q y.radius y.mass d (offset s y hP θ u e) j) / M := by
  let f := fun v : ZMod M =>
    Distinct.response s x hP u e (i*v+((s.c:ZMod M)-x.c)*θ e) *
    Distinct.response s y hP u e (b*v+((s.c:ZMod M)-y.c)*θ e)
  have hv (V : ZMod M × ZMod M) :
      Distinct.raw s x y hP θ u e V = f (Slope.dot D V) := by
    unfold Distinct.raw f
    rw [Distinct.raw_response s x hP θ u hd e e rfl,
        Distinct.raw_response s y hP θ u he e e rfl]
  have hp : (∑ j, f j) =
      (∑ j : ZMod M, val B M p x.radius x.mass a (offset s x hP θ u e) j *
        val B M q y.radius y.mass d (offset s y hP θ u e) j) := by
    symm
    refine Fintype.sum_equiv (Equiv.mulLeft₀ h hh) _ _ fun j => ?_
    change _ = f (h*j)
    unfold f
    rw [step s x hP θ u e i a h ha,step s y hP θ u e b d h hb]
    rfl
  simp_rw [hv]
  rw [Slope.single hD f,ZMod.card,hp]
  have hm : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  field_simp

/-- When both periods use p, permute the slope by p, giving steps i and b. -/
theorem raw_same (z : Data B M P p E) {D : ZMod M × ZMod M} {i b : ℤ}
    (hD : D ≠ 0) (hd : x.position-s.position = (i*D.1,i*D.2))
    (he : z.position-s.position = (b*D.1,b*D.2)) :
    (∑ V, Distinct.raw s x z hP θ u e V)/(M:ℝ)^2 =
      (∑ j : ZMod M, val B M p x.radius x.mass i (offset s x hP θ u e) j *
        val B M p z.radius z.mass b (offset s z hP θ u e) j) / M :=
  raw_plane s x z hP θ u e hD hd he (divisor_unit hP x.divides).ne_zero
    (mul_comm _ _) (mul_comm _ _)

/-- For the two-period comparison permute the slope by pq. This identity
does not require the two labels to be different. -/
theorem raw_cross {D : ZMod M × ZMod M} {i b : ℤ}
    (hD : D ≠ 0) (hd : x.position-s.position = (i*D.1,i*D.2))
    (he : y.position-s.position = (b*D.1,b*D.2)) :
    (∑ V, Distinct.raw s x y hP θ u e V)/(M:ℝ)^2 =
      (∑ j : ZMod M, val B M p x.radius x.mass (i*q) (offset s x hP θ u e) j *
        val B M q y.radius y.mass (b*p) (offset s y hP θ u e) j) / M := by
  refine raw_plane s x y hP θ u e hD hd he
    (mul_ne_zero (divisor_unit hP x.divides).ne_zero
      (divisor_unit hP y.divides).ne_zero) ?_ ?_ <;> push_cast <;> ring

end NTL157.Mesh

#print axioms NTL157.Mesh.raw_same
#print axioms NTL157.Mesh.raw_cross

#print axioms NTL157.Mesh.raw_plane
