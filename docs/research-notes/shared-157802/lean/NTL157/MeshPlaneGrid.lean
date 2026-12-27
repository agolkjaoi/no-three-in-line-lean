import NTL157.DistinctDraw
import Mathlib.Algebra.GroupWithZero.Units.Equiv

/-! Change of slope coordinate for the two D4 mesh comparisons. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Label JointLift Finset
open scoped Classical

variable {M B P p p₀ : ℕ} [Fact M.Prime] {E : Type}

/-- With the label modulus in the slope multiplier, the additive lift
becomes an ordinary integer translation. Negative steps are allowed. -/
theorem lift_step (B : ℕ) (hp : IsUnit (p : ZMod M)) (i a : ℤ)
    (h : ZMod M) (ha : (i:ZMod M)*h = p*(a:ZMod M)) (j : ZMod M) :
    lift B p hp ((i:ZMod M)*(h*j)) =
      (((B:ℤ)*p*a*j.val : ℤ) : ZMod (B*M*p)) := by
  have hc : coordinate hp (p:ZMod M) = 1 := by
    apply hp.mul_left_cancel
    rw [mul_coordinate,mul_one]
  have he : (i:ZMod M)*(h*j) = (a*j.val:ℤ) • (p:ZMod M) := by
    rw [← mul_assoc,ha,zsmul_eq_mul]
    push_cast
    rw [ZMod.natCast_zmod_val]
    ring
  rw [he,map_zsmul,zsmul_eq_mul,lift_apply,hc,ZMod.val_one]
  push_cast
  ring

variable (s : Data B M P p₀ E) (x : Data B M P p E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M*P)) (e : E)

/-- An integer representative of the fixed part of the projected residual. -/
def offset : ℤ :=
  (Distinct.base s x u e + lift B p (divisor_unit hP x.divides)
    (((s.c:ZMod M)-x.c)*θ e)).val

/-- The projected residual on the reparametrized mesh. -/
theorem step [NeZero B] [NeZero p] (i a : ℤ) (h : ZMod M) (ha : (i:ZMod M)*h = p*(a:ZMod M))
    (j : ZMod M) :
    Distinct.response s x hP u e ((i:ZMod M)*(h*j)+((s.c:ZMod M)-x.c)*θ e) =
    localMass B M p x.radius x.mass
      (((offset s x hP θ u e+(B:ℤ)*p*a*j.val:ℤ) : ZMod (B*M*p))) := by
  unfold Distinct.response offset
  rw [lift_add,lift_step B _ i a h ha]
  congr 1
  rw [Int.cast_add, Int.cast_natCast, ZMod.natCast_zmod_val]
  abel

end NTL157.Mesh

#print axioms NTL157.Mesh.lift_step
#print axioms NTL157.Mesh.step
