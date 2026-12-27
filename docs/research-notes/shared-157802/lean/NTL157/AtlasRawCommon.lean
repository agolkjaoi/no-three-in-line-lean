import NTL157.AtlasRawMesh
import NTL157.ExceptionKeep

/-! # D4. Retained codes with one label and two possibly different roles

The two roles can have different widths even when the modulus is
identical. The first width suffices for the exceptional bound.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical

variable {n B M P : ℕ} [Fact M.Prime] [NeZero B] [NeZero P] {E : Type}
    {a : Design n (B*M*P) M E}

namespace Labels
variable (l : Labels a) {x : Grid n} {r s : Fin a.q} {k : Code}
    (hr : a.layout.role (first x k) = r) (hs : a.layout.role (last x k) = s)

variable {role : Fin a.q → Table.Role}

private theorem common_kernel {p q p₀ : ℕ} [NeZero p]
    (t : Label.Data B M P p₀ E) (y : Label.Data B M P p E) (z : Label.Data B M P q E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M*P)) (e : E) {D : ZMod M × ZMod M} {i b : ℤ}
    (hD : D ≠ 0) (hd : y.position-t.position = (i*D.1,i*D.2))
    (he : z.position-t.position = (b*D.1,b*D.2))
    (hn : 0 < n) (hM : n^12 ≤ M)
    (ht : 1/(n:ℝ) ≤ Mesh.width B M p y.radius) (hu : 1/(n:ℝ) ≤ Mesh.width B M q z.radius)
    (hi : i ≠ 0) (hi' : i.natAbs ≤ n^2) (hb : 0 < b) (hb' : b.natAbs ≤ n^2)
    (hg : IsCoprime i b) (hpq : p = q) :
    (∑ V, Distinct.raw t y z hP θ u e V)/(M:ℝ)^2 ≤
      y.mass*z.mass * (Kernel.D (B*M*p) (b.natAbs*y.radius) (i.natAbs*z.radius)
        (b*Mesh.offset t y hP θ u e-i*Mesh.offset t z hP θ u e) + 4/(n:ℝ)^8) := by
  subst q
  exact Mesh.kernel_same t y z hP θ u e hD hd he hn hM ht hu hi hi' hb hb' hg

theorem common (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (hk : k ∈ a.codes x) (heq : a.layout.p r = a.layout.p s)
    (u : ZMod (B*M*P)) (e : E) :
    a.codeMean x u e k ≤ l.cost hr hs (B*M*a.layout.p r) u e := by
  letI : NeZero (a.layout.p r) := ⟨(a.layout.pos r).ne'⟩
  obtain ⟨hp,h₁,h₂⟩ := limits hk
  obtain ⟨hD,hy,hz⟩ := l.aligned hr hs hk (by omega)
  have hn : 0 < n := by omega
  have hsq : n ≤ n^2 := Nat.le_self_pow (by decide) _
  have hi := abs_le.mp hp.bound
  rw [l.raw hr hs]
  exact common_kernel (l.point x rfl) (l.point (first x k) hr)
    (l.point (last x k) hs) l.unit l.theta u e hD hy hz hn hM
    (l.width h hU _ hr) (l.width h hU _ hs) hp.index (by omega)
    hp.pos (by omega) hp.reduced.symm heq

include l hr hs in
theorem kept_same [Fintype E] (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (hk : k ∈ a.keep x) (heq : a.layout.p r = a.layout.p s)
    (hw : M ≤ a.layout.p r ^ 2 * a.layout.k r) :
    ¬ Exceptional.Bad (a.layout.p r) k := by
  have hc := (a.kept hk).1
  have hn : 2 ≤ n := by
    obtain ⟨hp,h₁,_⟩ := limits hc
    have := hp.pos
    omega
  have hlen : B*M ≤ a.layout.p r * (a.site (first x k)).radius := by
    rw [l.radius _ hr]
    exact (Nat.mul_le_mul_left B hw).trans_eq (by ring)
  let w := fun u e =>
    (k.1:ℤ) * Mesh.offset (l.point x rfl) (l.point (first x k) hr) l.unit l.theta u e -
      k.2.1 * Mesh.offset (l.point x rfl) (l.point (last x k) hs) l.unit l.theta u e
  exact a.kept_same h hk r hn (a.layout.pos r) (NeZero.pos (B*M))
    (a.site (first x k)).positive (a.site (last x k)).positive hlen w
    (fun u _ e => l.common hr hs h hU hM hc heq u e)

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.common
#print axioms NTL157.GridLine.Design.Labels.kept_same
