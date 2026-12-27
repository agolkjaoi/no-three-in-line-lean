import NTL157.AtlasLift
import NTL157.MeshLift

/-! # D4. One kernel lift per tag and phase

The carry has no displacement or form argument. The sole evaluation at
the displacement is the quadratic value in the lifted kernel. Only the
two predecessor moduli must agree, even for different roles.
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

variable {role : Fin a.q → Table.Role} {u : ZMod (2001*M*P)}

/-- The same shift for every displacement in a group. -/
def carry (x : Grid n) (j : Tag a.q) (u : ZMod (2001*M*P)) (θ : ZMod M) : ℤ :=
  Mesh.carry (a.layout.p j.2.2.1) (l.phases x j) j.1 j.2.1 u.val ((a.site x).signed u) θ

include hr hs in
theorem code_lift (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (hk : k ∈ a.codes x) (hpq : a.layout.p r = a.layout.p s)
    (hu : u ∈ (a.site x).window) (t : E) :
    letI := a.prime r
    ∀ f : Excess.Form (ZMod (a.layout.p r)),
    (∀ y, ZMod.castHom (l.divides r) (ZMod (a.layout.p r)) (l.quad y t) =
      Excess.eval f (pos (a.layout.p r) y)) →
    a.codeMean x u t k ≤ a.pairWeight x k *
      (liftKernel (2001*M)
        (k.1 * (2001 * a.layout.p r * a.layout.k r))
        (k.2.1.natAbs * (2001 * a.layout.p s * a.layout.k s))
        ((l.phases x (a.tag x k)).phase k.1 k.2.1 ((a.site x).signed u) (d.split t).1 +
          ((2001*M:ℕ):ℤ) * l.carry x (a.tag x k) u (d.split t).1)
        (multiplier (a.tag x k)) (Excess.eval f (residue (a.layout.p r) k.2.2)) +
        4/(n:ℝ)^8) := by
  letI := a.prime r
  intro f hf
  refine (l.common hr hs h hU hM hk hpq u t).trans_eq ?_
  obtain ⟨_,_,_,_,_,_,he⟩ := a.mem_codes.mp hk
  have hy := congrArg a.layout.p hr
  have hz := (congrArg a.layout.p hs).trans hpq.symm
  have h₁ := (hf _).trans (congrArg (Excess.eval f) (affine_step he.near))
  have h₂ := (hf _).trans (congrArg (Excess.eval f) (affine_step he.far))
  rw [l.site x rfl] at hu
  have eq := Mesh.kernel_lift (l.phases x (a.tag x k)) (l.point x rfl)
    (l.atPrime (first x k) hy) (l.atPrime (last x k) hz) rfl rfl rfl l.unit l.theta hu t
    k.1 k.2.1 (k.1 * (a.site (first x k)).radius)
      (k.2.1.natAbs * (a.site (last x k)).radius) (hf x) h₁ h₂
  rw [cost,l.offset_prime hr hy x u t,l.offset_prime hs hz x u t,eq,
    l.radius (first x k) hr,l.radius (last x k) hs,d.value,carry,l.site x rfl]
  subst r
  rfl

variable [Fintype E] {j : Tag a.q}

theorem box_lift (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (_hxy : l.c j.2.2.1 = l.c j.2.2.2)
    (hpq : a.layout.p j.2.2.1 = a.layout.p j.2.2.2)
    (hu : u ∈ (a.site x).window) (t : E) {W : Dir} (hW : W ∈ a.box x (a.keep x) j) :
    letI := a.prime j.2.2.1
    ∀ f : Excess.Form (ZMod (a.layout.p j.2.2.1)),
    (∀ y, ZMod.castHom (l.divides j.2.2.1) (ZMod (a.layout.p j.2.2.1)) (l.quad y t) =
      Excess.eval f (pos (a.layout.p j.2.2.1) y)) →
    a.codeMean x u t (j.1,j.2.1,W) ≤ a.boxMass x j W *
      (liftKernel (2001*M)
        (j.1 * (2001 * a.layout.p j.2.2.1 * a.layout.k j.2.2.1))
        (j.2.1.natAbs * (2001 * a.layout.p j.2.2.2 * a.layout.k j.2.2.2))
        ((l.phases x j).phase j.1 j.2.1 ((a.site x).signed u) (d.split t).1 +
          ((2001*M:ℕ):ℤ) * l.carry x j u (d.split t).1)
        (multiplier j) (Excess.eval f (residue (a.layout.p j.2.2.1) W)) +
        4/(n:ℝ)^8) := by
  obtain ⟨hk,ht⟩ := a.mem_box.mp hW
  have hy := congrArg (fun i : Tag a.q => i.2.2.1) ht
  have hz := congrArg (fun i : Tag a.q => i.2.2.2) ht
  have hm := l.code_lift hy hz d h hU hM (a.kept hk).1 hpq hu t
  rw [ht] at hm
  exact hm

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.code_lift
#print axioms NTL157.GridLine.Design.Labels.box_lift
