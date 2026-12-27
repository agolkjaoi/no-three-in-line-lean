import NTL157.FourDraw

/-!
# D3. From a positive site mass to a same-role line test

Both sites use the same label, so both phase terms cancel. Only the
tested site's radius is needed once the projected pivot tick is given.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Excess JointLift

variable {p M B P : ℕ} [Fact p.Prime] [Fact M.Prime] [NeZero B] [NeZero P]
    {E : Type} (s t : Label.Data B M P p E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)

/-- In pivot coordinates the full sample gives exactly the line test
whenever the raw mass is positive. The external phase need not equal
the dummy phase stored in the single-role experiment. -/
theorem high_shift (a : Draw p M) (u : ZMod (B*M*P)) (e : E) (Q : Quad p)
    (j : ℤ) (D : Point M) (D' : Point p) (V : Point M)
    (hbase : a.base = B) (hc : s.c = t.c) (hr : t.radius = B*p*a.k)
    (hu : Label.project (B*M) t.divides u = (a.x : ZMod (B*M*p)))
    (hd : t.position - s.position = ((j:ZMod M)*D.1, (j:ZMod M)*D.2))
    (hs : ZMod.castHom s.divides (ZMod p) (s.quad e) = eval Q a.z)
    (ht : ZMod.castHom t.divides (ZMod p) (t.quad e) =
      eval Q (a.z.1+j*D'.1, a.z.2+j*D'.2))
    (hpos : 0 < (Label.site t hP θ).mass (lift B P hP)
      (((Label.site s hP θ).atPivot (lift B P hP)).symm (u,e,V))) :
    roleHit a.base a.k a.unit a.x a.c D a.θ Q a.z D' j V := by
  rw [hbase]
  rw [Label.raw_relative, Label.localMass] at hpos
  split at hpos
  · rename_i hw
    simpa only [roleHit, hc, hr, hu, hd, hs, ht, Label.relativeResidual,
      sub_self, zero_mul, add_zero, add_sub_cancel_right] using hw
  · exact (lt_irrefl _ hpos).elim

end NTL157.Four

#print axioms NTL157.Four.high_shift
