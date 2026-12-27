import NTL157.ProxyBox
import NTL157.ProxyPhase

/-! # D4. A projected quadratic difference on actual displacement vectors

The pivot need not have the label of the two predecessors. Every point
is evaluated at the same prime, including the pivot. This is automatic
for data assembled from common quadratic forms by CRT.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane Partner
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E}

namespace Labels
variable (l : Labels a) {x : Grid n} {r s : Fin a.q} {k : Code}
    (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)
    (d : l.Phase F)

theorem affine_step {p : ℕ} [Fact p.Prime] {y : Grid n} {W : Dir} {i : ℤ}
    (h : step W x y i) :
    pos p y = Short.point (pos p x) (residue p W) i := by
  rw [sub_eq_iff_eq_add.mp (displacement p h),add_comm]
  rfl

omit [NeZero P] in
theorem quad_pair {p : ℕ} [Fact p.Prime] (hk : k ∈ a.codes x)
    (Q : Grid n → ZMod p) (f : Excess.Form (ZMod p))
    (hf : ∀ y, Q y = Excess.eval f (pos p y)) :
    k.2.1 * (Q (last x k) - Q x) - k.1 * (Q (first x k) - Q x) =
      multiplier (a.tag x k) * Excess.eval f (residue p k.2.2) := by
  obtain ⟨_,_,_,_,_,_,h⟩ := a.mem_codes.mp hk
  rw [hf,hf,hf,affine_step h.near,affine_step h.far,Int.cast_natCast]
  change _ = ((k.2.1 * (k.1:ℤ) * ((k.1:ℤ) - k.2.1):ℤ):ZMod p) * _
  push_cast
  exact Short.line_difference f (pos p x) (residue p k.2.2) k.1 k.2.1

omit [NeZero P] in
/-- Use the common prime for the second point even if its role differs. -/
theorem offset_prime {y : Grid n} {p : ℕ} (hy : a.layout.role y = s)
    (hp : a.layout.p (a.layout.role y) = p) (x : Grid n) (u : ZMod (2001*M*P)) (t : E) :
    Mesh.offset (l.point x rfl) (l.point y hy) l.unit l.theta u t =
      Mesh.offset (l.point x rfl) (l.atPrime y hp) l.unit l.theta u t := by
  subst p s
  rfl

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.affine_step
#print axioms NTL157.GridLine.Design.Labels.quad_pair
#print axioms NTL157.GridLine.Design.Labels.offset_prime
