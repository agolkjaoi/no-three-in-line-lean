import NTL157.MeshOffset
import NTL157.ShortCommonForm

/-! Split the lifted phase from the quadratic part over the predecessor
prime. A site of a different pivot label uses the same projection here. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Label JointLift Finset
open scoped Classical

variable {M P p p₀ : ℕ} [Fact M.Prime] {E : Type}

/-- The intercept and phase part in the predecessor period. The fallback
at nonunits makes this a total function of the prime and role data. -/
def fixedTick (p : ℕ) (c x u : ℤ) (t : ZMod M) : ℤ :=
  u + M*(c^2-x^2) +
    if hp : IsUnit (p:ZMod M) then
      ((lift 2001 p hp (((c:ZMod M)-x)*t)).val:ℤ)
    else 0

def fixedPair (p : ℕ) (d : Short.Triple) (b i u : ℤ) (t : ZMod M) : ℤ :=
  b*fixedTick p d.c d.x u t - i*fixedTick p d.c d.y u t

/-- Integer shift of the phase in multiples of 2001 M. The inputs include
the intercept representative u and its signed pivot tick z. They require
no displacement vector, line origin, form, or site position. -/
def carry (p : ℕ) (d : Short.Triple) (b i u z : ℤ) (t : ZMod M) : ℤ :=
  (fixedPair p d b i u t - d.phase b i z t) / ((2001*M:ℕ):ℤ)

def qdiff (hp : p ∣ P) (v v₀ : ZMod P) : ℤ :=
  ((ZMod.castHom hp (ZMod p) v).val:ℤ) - (ZMod.castHom hp (ZMod p) v₀).val

variable [NeZero P] [NeZero p]

/-- The role-dependent fixed tick minus the change in the quadratic,
measured in whole multiples of the common base period. -/
theorem offset_full (s : Data 2001 M P p₀ E) (x : Data 2001 M P p E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (2001*M*P)) (e : E) :
    (offset s x hP θ u e : ZMod (2001*M*p)) =
    ((fixedTick p s.c x.c u.val (θ e) - (2001*M:ℕ) * qdiff x.divides (x.quad e) (s.quad e)
      : ℤ) : ZMod (2001*M*p)) := by
  have hc : project (2001*M) x.divides u = ((u.val:ℤ) : ZMod (2001*M*p)) :=
    (Cyclic.projected_val (Nat.mul_dvd_mul_left (2001*M) x.divides) u).symm
  rw [offset,Int.cast_natCast,ZMod.natCast_zmod_val,fixedTick,
    dif_pos (divisor_unit hP x.divides),Distinct.base,hc,Distinct.delta,qdiff,whole,whole]
  push_cast
  rw [ZMod.natCast_zmod_val]
  ring

omit [Fact M.Prime] [NeZero P] in
theorem qdiff_mod (hp : p ∣ P) (v v₀ : ZMod P) :
    (qdiff hp v v₀ : ZMod p) =
    ZMod.castHom hp (ZMod p) v - ZMod.castHom hp (ZMod p) v₀ := by
  simp [qdiff]

end NTL157.Mesh

#print axioms NTL157.Mesh.offset_full
#print axioms NTL157.Mesh.qdiff_mod
