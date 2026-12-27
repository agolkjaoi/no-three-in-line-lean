import NTL157.RoleCap
import NTL157.Covered

/-!
A common drift is allowed in all projected offsets of a role. The drift
may depend on every form as well as the auxiliary phase. Only the
projected quadratic varies across the sites of this role.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.LowRole.Layout
open Finset Four Plane Excess
open scoped Classical

variable {J E : Type} {M n L q : ℕ} [Fact M.Prime] [NeZero L] {C R : ℝ}
    {site : J → Site L E (ZMod M)} {ℓ : ZMod M →+ ZMod L}
    (a : Layout site ℓ n q C R) (r : Fin q)

def reduce := ZMod.castHom (a.proj r) (ZMod (a.B*M*a.p r))

theorem tick {x : J} (hx : a.role x = r) {u : ZMod L} (hu : u ∈ (site x).window) :
    ∃ t ∈ Cyclic.ticks (a.B*a.p r*a.k r), (t : ZMod (a.B*M*a.p r)) = a.reduce r u := by
  have hw := (mem_filter.mp hu).2
  rw [a.per x, a.rad x, hx] at hw
  exact (Cyclic.hit_iff (a.proj r) _ _).mp hw

variable [Fact (a.p r).Prime]

/-- The factorization is structural. It is prior to all conditioning. -/
structure FormData where
  F : Type
  finite : Fintype F
  factor : E ≃ F × GoodForm (a.p r)
  pos : J → Point (a.p r)
  drift : E → ZMod (a.B*M*a.p r)
  law : ∀ j, a.role j = r → ∀ e, a.reduce r ((site j).offset e) =
      drift e - Label.whole (a.B*M) (eval (factor e).2.val (pos j))

variable (b : a.FormData r)

def draw (x : J) (t : ℤ) (ht : t ∈ Cyclic.ticks (a.B*a.p r*a.k r)) :
    Four.Draw (a.p r) M where
  base := a.B
  k := a.k r
  x := t
  c := 0
  θ := 0
  z := b.pos x
  unit := a.unit r
  pos := a.base
  pivot := ht

theorem role_hit {x j : J} (hx : a.role x = r) (hj : a.role j = r)
    {u : ZMod L} {t : ℤ}
    (tickeq : (t : ZMod (a.B*M*a.p r)) = a.reduce r u)
    (e : E) (V : Point M) (s : Segment (a.p r) M) (i : ℤ)
    (hd : (site j).pos - (site x).pos = ((i:ZMod M)*s.D.1, (i:ZMod M)*s.D.2))
    (hv : b.pos j = ((b.pos x).1+i*s.v.1, (b.pos x).2+i*s.v.2))
    (hp : 0 < (site j).mass ℓ (((site x).atPivot ℓ).symm (u,e,V))) :
    roleHit a.B (a.k r) (a.unit r) t 0 s.D 0 (b.factor e).2.val (b.pos x) s.v i V := by
  rw [Site.raw_formula, Site.relative] at hp
  split at hp
  · rename_i hh
    rw [a.per j, a.rad j, hj] at hh
    have hh' := (Cyclic.hit_iff (a.proj r) _ _).mp hh
    change Label.inWindow _ (a.reduce r _) at hh'
    have hℓ (v : ZMod M) : a.reduce r (ℓ v) = JointLift.lift a.B (a.p r) (a.unit r) v :=
      a.lift r v
    rw [map_add, map_add, map_sub, b.law j hj e, b.law x hx e, hℓ, hd, hv] at hh'
    unfold roleHit Label.relativeResidual
    rw [tickeq, sub_self, zero_mul, add_zero, add_sub_cancel_right]
    convert hh' using 1
    abel
  · exact (lt_irrefl _ hp).elim

end NTL157.LowRole.Layout

#print axioms NTL157.LowRole.Layout.tick
#print axioms NTL157.LowRole.Layout.role_hit
