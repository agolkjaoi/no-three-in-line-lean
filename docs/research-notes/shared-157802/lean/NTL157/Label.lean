import NTL157.Plane
import NTL157.JointLift

/-!
# D1--D2 in the period of a single label

Write G = B*M. A site's radius in this file is G times the window
radius in D1. The label c contributes M*c² ticks. The quadratic value
is stored modulo P for the site, with each label projection taken
from the same polynomial, as in JointLift.quadratic_assembly.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Label
open Plane JointLift
open scoped Classical

/-- The local geometric and arithmetic data at one point. The common
draw E holds the external data, including forms and the phase. -/
structure Data (B M P p : ℕ) (E : Type) where
  divides : p ∣ P
  c : ℕ
  position : ZMod M × ZMod M
  quad : E → ZMod P
  radius : ℕ
  positive : 0 < radius
  fits : 2 * radius ≤ B*M*p
  mass : ℝ
  nonneg : 0 ≤ mass

variable {B M P p p₀ : ℕ} {E : Type}

/-- Project a whole integer term, in units of G ticks, to a smaller period. -/
theorem project_integer [NeZero P] [NeZero p] (G : ℕ) (d : p ∣ P) (q : ZMod P) :
    ZMod.castHom (Nat.mul_dvd_mul_left G d) (ZMod (G*p))
      ((G*q.val : ℕ) : ZMod (G*P)) =
      ((G*(ZMod.castHom d (ZMod p) q).val : ℕ) : ZMod (G*p)) := by
  rw [map_natCast]
  apply scale_eq G
  rw [ZMod.natCast_zmod_val, ← map_natCast (ZMod.castHom d (ZMod p)), ZMod.natCast_zmod_val]

/-- The lift of an integer residue in units of G ticks. -/
def whole (G : ℕ) {p : ℕ} (q : ZMod p) : ZMod (G*p) :=
  ((G*q.val : ℕ) : ZMod (G*p))

variable [Fact M.Prime]

def site (s : Data B M P p E) (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M) :
    Site (B*M*P) E (ZMod M) where
  period := B*M*p
  radius := s.radius
  pos := s.position
  b := s.mass
  offset e := lift B P hP (-(s.c * θ e)) -
    ((M*s.c^2 : ℕ) : ZMod (B*M*P)) - whole (B*M) (s.quad e)
  divides := Nat.mul_dvd_mul_left (B*M) s.divides
  positive := s.positive
  fits := s.fits
  nonneg := s.nonneg

/-- The one-label expression is independent of P and of all other labels. -/
def localResidual (B : ℕ) (hu : IsUnit (p : ZMod M)) (c : ℕ)
    (z : ZMod M × ZMod M) (u : ZMod (B*M*p)) (Q : ZMod p)
    (θ : ZMod M) (V : ZMod M × ZMod M) : ZMod (B*M*p) :=
  u + lift B p hu (Slope.dot z V - c*θ) -
    ((M*c^2 : ℕ) : ZMod (B*M*p)) - whole (B*M) Q

def project (G : ℕ) (d : p ∣ P) : ZMod (G*P) →+* ZMod (G*p) :=
  ZMod.castHom (Nat.mul_dvd_mul_left G d) (ZMod (G*p))

variable [NeZero P] [NeZero p]

/-- In ticks the entire offset, including the quadratic term, projects
for *any* label divisor. This will also apply at a different pivot. -/
theorem project_offset (s : Data B M P p₀ E) (d : p ∣ P)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M) (e : E) :
    project (B*M) d ((site s hP θ).offset e) =
      lift B p (divisor_unit hP d) (-(s.c * θ e)) -
        ((M*s.c^2 : ℕ) : ZMod (B*M*p)) -
        whole (B*M) (ZMod.castHom d (ZMod p) (s.quad e)) := by
  unfold project
  simp only [site, whole, map_sub]
  rw [project_lift B hP d, project_integer (B*M) d, map_natCast]

theorem project_residual (s : Data B M P p E) (hP : IsUnit (P : ZMod M))
    (θ : E → ZMod M) (u : ZMod (B*M*P)) (e : E) (V : ZMod M × ZMod M) :
    project (B*M) s.divides ((site s hP θ).residual (lift B P hP) (u,e,V)) =
      localResidual B (divisor_unit hP s.divides) s.c s.position
        (project (B*M) s.divides u) (ZMod.castHom s.divides (ZMod p) (s.quad e))
        (θ e) V := by
  rw [Site.residual, Site.shift, map_add, map_add, project_offset, localResidual, map_sub]
  simp only [project, map_neg]
  rw [project_lift B hP s.divides, show (site s hP θ).pos = s.position from rfl]
  abel

variable [NeZero B]

def inWindow {L : ℕ} (r : ℕ) (z : ZMod L) : Prop :=
  ∃ x ∈ Cyclic.ticks r, (x : ZMod L) = z

/-- Direct equality of tests. The window on the right belongs to the smaller
label period even when the common intercept has a much longer period. -/
theorem pass_iff (s : Data B M P p E) (hP : IsUnit (P : ZMod M))
    (θ : E → ZMod M) (u : ZMod (B*M*P)) (e : E) (V : ZMod M × ZMod M) :
    Cyclic.hit (B*M*p) s.radius ((site s hP θ).residual (lift B P hP) (u,e,V)) ↔
      inWindow s.radius (localResidual B (divisor_unit hP s.divides) s.c s.position
        (project (B*M) s.divides u) (ZMod.castHom s.divides (ZMod p) (s.quad e))
        (θ e) V) := by
  rw [← project_residual s hP θ u e V]
  exact Cyclic.hit_iff (Nat.mul_dvd_mul_left (B*M) s.divides) _ _

/-- Local pass indicator times the exact compensated mass. -/
def localMass (B M p r : ℕ) (b : ℝ) (x : ZMod (B*M*p)) : ℝ :=
  if inWindow r x then b * (((B*M*p : ℕ) : ℝ) / (2*r)) else 0

theorem raw_projection (s : Data B M P p E) (hP : IsUnit (P : ZMod M))
    (θ : E → ZMod M) (u : ZMod (B*M*P)) (e : E) (V : ZMod M × ZMod M) :
    (site s hP θ).mass (lift B P hP) (u,e,V) =
      localMass B M p s.radius s.mass
        (localResidual B (divisor_unit hP s.divides) s.c s.position
          (project (B*M) s.divides u) (ZMod.castHom s.divides (ZMod p) (s.quad e))
          (θ e) V) := by
  rw [Site.raw_formula, localMass]
  exact if_congr (pass_iff s hP θ u e V) rfl rfl

section Joint

variable {ι : Type} [Fintype ι] (R : ι → ℕ) [NeZero (∏ i, R i)]
    (hp : ∀ i, (R i).Prime) (hinj : Function.Injective R)

/-- D1 with a common fractional tick u and the tuple of independent integer
intercepts j. Only j i is needed by the test at label i. -/
theorem raw_joint (i : ι) (s : Data B M (∏ k, R k) (R i) E)
    (hP : IsUnit ((∏ k, R k : ℕ) : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M)) (j : (k : ι) → ZMod (R k)) (e : E) (V : ZMod M × ZMod M) :
    (site s hP θ).mass (lift B _ hP) (joint (B*M) R hp hinj (u,j),e,V) =
      localMass B M (R i) s.radius s.mass
        (localResidual B (divisor_unit hP (label_dvd R i)) s.c s.position
          (combine (B*M) (R i) (u,j i)) (residues R (s.quad e) i) (θ e) V) := by
  letI : NeZero (R i) := ⟨(hp i).ne_zero⟩
  rw [raw_projection]
  unfold project
  rw [project_joint (B*M) R hp hinj u j i]
  rfl

/-- The substitution in raw_joint is a reindexing of the full draw at fixed
external data and slope. It preserves sums of arbitrary joint observables. -/
theorem joint_sum [DecidableEq ι] [∀ i, NeZero (R i)] {A : Type*} [AddCommMonoid A]
    (f : ZMod (B*M*(∏ i, R i)) → A) :
    (∑ x : ZMod (B*M) × ((i : ι) → ZMod (R i)), f (joint (B*M) R hp hinj x)) =
      ∑ u, f u :=
  Fintype.sum_bijective _ (joint_bijective (B*M) R hp hinj (NeZero.ne _)) _ _ (fun _ => rfl)

end Joint

/-- D2, equation (F), expressed on the predecessor's period. Both quadratic
values are read at label p, even when the pivot itself uses label p₀. -/
def relativeResidual (B : ℕ) (hu : IsUnit (p : ZMod M)) (c₀ c : ℕ)
    (d : ZMod M × ZMod M) (u : ZMod (B*M*p)) (Q₀ Q : ZMod p)
    (θ : ZMod M) (V : ZMod M × ZMod M) : ZMod (B*M*p) :=
  u + ((M*c₀^2 : ℕ) : ZMod (B*M*p)) - ((M*c^2 : ℕ) : ZMod (B*M*p)) +
    lift B p hu (Slope.dot d V + ((c₀ : ZMod M) - c)*θ) -
    (whole (B*M) Q - whole (B*M) Q₀)

omit [NeZero B] in
theorem project_relative (s : Data B M P p₀ E) (t : Data B M P p E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M) (u : ZMod (B*M*P))
    (e : E) (V : ZMod M × ZMod M) :
    project (B*M) t.divides ((site t hP θ).residual (lift B P hP)
      (((site s hP θ).atPivot (lift B P hP)).symm (u,e,V))) =
      relativeResidual B (divisor_unit hP t.divides) s.c t.c (t.position - s.position)
        (project (B*M) t.divides u)
        (ZMod.castHom t.divides (ZMod p) (s.quad e))
        (ZMod.castHom t.divides (ZMod p) (t.quad e)) (θ e) V := by
  rw [Site.relative, map_add, map_add, map_sub, project_offset, project_offset,
    relativeResidual]
  simp only [project, map_neg]
  rw [project_lift B hP t.divides, show (site s hP θ).pos = s.position from rfl,
    show (site t hP θ).pos = t.position from rfl, sub_mul, map_add, map_sub]
  abel

theorem raw_relative (s : Data B M P p₀ E) (t : Data B M P p E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M) (u : ZMod (B*M*P))
    (e : E) (V : ZMod M × ZMod M) :
    (site t hP θ).mass (lift B P hP)
      (((site s hP θ).atPivot (lift B P hP)).symm (u,e,V)) =
      localMass B M p t.radius t.mass
        (relativeResidual B (divisor_unit hP t.divides) s.c t.c (t.position - s.position)
          (project (B*M) t.divides u)
          (ZMod.castHom t.divides (ZMod p) (s.quad e))
          (ZMod.castHom t.divides (ZMod p) (t.quad e)) (θ e) V) := by
  rw [Site.raw_formula, localMass, ← project_relative s t hP θ u e V]
  exact if_congr (Cyclic.hit_iff (Nat.mul_dvd_mul_left (B*M) t.divides) t.radius _) rfl rfl

end NTL157.Label

#print axioms NTL157.Label.project_integer
#print axioms NTL157.Label.project_offset
#print axioms NTL157.Label.project_residual
#print axioms NTL157.Label.pass_iff
#print axioms NTL157.Label.raw_projection
#print axioms NTL157.Label.raw_joint
#print axioms NTL157.Label.joint_sum
#print axioms NTL157.Label.project_relative
#print axioms NTL157.Label.raw_relative
