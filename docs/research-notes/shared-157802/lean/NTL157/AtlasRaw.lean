import NTL157.AtlasGroups
import NTL157.DistinctDraw

/-! # D4. Recover the label interpretation from the actual layout

Only the lift, label divisors and the per-site offset formula are supplied.
A role equality specializes a point to the common label period of a box
without transporting a dependent pair of sites between equal moduli.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical

variable {n B M P : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (B*M*P) M E}

/-- The same external data are used for every site. -/
structure Labels (a : Design n (B*M*P) M E) where
  base : a.layout.B = B
  unit : IsUnit (P : ZMod M)
  lift : a.lift = JointLift.lift B P unit
  divides : ∀ r, a.layout.p r ∣ P
  theta : E → ZMod M
  c : Fin a.q → ℕ
  quad : Grid n → E → ZMod P
  offset : ∀ y e, (a.site y).offset e =
    a.lift (-(c (a.layout.role y) * theta e)) -
    ((M*(c (a.layout.role y))^2 : ℕ) : ZMod (B*M*P)) - Label.whole (B*M) (quad y e)

namespace Labels
variable (l : Labels a) {x : Grid n} {r s : Fin a.q} {k : Code}

include l in
theorem period (y : Grid n) (hr : a.layout.role y = r) :
    (a.site y).period = B*M*a.layout.p r := by
  rw [a.layout.per,hr,l.base]

include l in
theorem radius (y : Grid n) (hr : a.layout.role y = r) :
    (a.site y).radius = B*a.layout.p r*a.layout.k r := by
  rw [a.layout.rad,hr,l.base]

def point (y : Grid n) (hr : a.layout.role y = r) :
    Label.Data B M P (a.layout.p r) E where
  divides := l.divides r
  c := l.c r
  position := pos M y
  quad := l.quad y
  radius := (a.site y).radius
  positive := (a.site y).positive
  fits := (l.period y hr) ▸ (a.site y).fits
  mass := (a.site y).b
  nonneg := (a.site y).nonneg

private theorem site_eq {L : ℕ} {K : Type} {u v : Site L E K}
    (hp : u.period = v.period) (hr : u.radius = v.radius)
    (hz : u.pos = v.pos) (hb : u.b = v.b) (ho : u.offset = v.offset) : u = v := by
  cases u
  cases v
  simp only at *
  subst_vars
  rfl

theorem site (y : Grid n) (hr : a.layout.role y = r) :
    a.site y = Label.site (l.point y hr) l.unit l.theta := by
  refine site_eq (l.period y hr) rfl (a.positions y) rfl ?_
  funext e
  rw [l.offset,hr,DFunLike.congr_fun l.lift]
  rfl

variable (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)

/-- Grid coordinates give the signed mesh steps before averaging. -/
theorem aligned (hk : k ∈ a.codes x) (hm : n < M) :
    vec M k.2.2 ≠ 0 ∧
    (l.point (first x k) hr).position - (l.point x rfl).position =
      (k.2.1 * (vec M k.2.2).1, k.2.1 * (vec M k.2.2).2) ∧
    (l.point (last x k) hs).position - (l.point x rfl).position =
      ((k.1:ℤ) * (vec M k.2.2).1, (k.1:ℤ) * (vec M k.2.2).2) := by
  obtain ⟨_,_,_,_,_,_,he⟩ := a.mem_codes.mp hk
  exact ⟨he.field hm, displacement M he.near, displacement M he.far⟩

variable [NeZero B] [NeZero P]

theorem raw (u : ZMod (B*M*P)) (e : E) :
    a.codeMean x u e k =
      (∑ V, Distinct.raw (l.point x rfl) (l.point (first x k) hr)
        (l.point (last x k) hs) l.unit l.theta u e V)/(M:ℝ)^2 := by
  unfold codeMean rawAt
  conv_lhs => rw [l.lift]
  rw [l.site (first x k) hr,l.site (last x k) hs,l.site x rfl]
  rfl

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.period
#print axioms NTL157.GridLine.Design.Labels.radius
#print axioms NTL157.GridLine.Design.Labels.site
#print axioms NTL157.GridLine.Design.Labels.aligned
#print axioms NTL157.GridLine.Design.Labels.raw
