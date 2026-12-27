import NTL157.AtlasRawWide
import NTL157.MeshKernel

/-! # D4. The two mesh bounds applied to actual codes

Both the widths and the signed steps are recovered from each code and
the layout. The determinant and the distinct prime factors of the two
mesh steps are different tests.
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

omit [NeZero P] in
theorem width (h : a.Parameters role) (hU : 2 ≤ a.U)
    (y : Grid n) (hy : a.layout.role y = r) :
    1/(n:ℝ) ≤ Mesh.width B M (a.layout.p r) (l.point y hy).radius := by
  have hB := NeZero.pos B
  have hM := NeZero.pos M
  have hp := a.layout.pos r
  apply (Exceptional.mesh_width a h hU r).1.trans_eq
  change _ = Mesh.width B M (a.layout.p r) (a.site y).radius
  rw [Mesh.width,l.radius y hy]
  push_cast
  field_simp

/-- Common expression for the two periods, including the mesh error. -/
def cost (N : ℕ) (u : ZMod (B*M*P)) (e : E) :=
  (a.site (first x k)).b * (a.site (last x k)).b *
    (Kernel.D N (k.1 * (a.site (first x k)).radius)
      (k.2.1.natAbs * (a.site (last x k)).radius)
      (k.1 * Mesh.offset (l.point x rfl) (l.point (first x k) hr) l.unit l.theta u e -
       k.2.1 * Mesh.offset (l.point x rfl) (l.point (last x k) hs) l.unit l.theta u e) +
     4/(n:ℝ)^8)

theorem same (hs' : a.layout.role (last x k) = r)
    (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (hk : k ∈ a.codes x) (u : ZMod (B*M*P)) (e : E) :
    a.codeMean x u e k ≤ l.cost hr hs' (B*M*a.layout.p r) u e := by
  letI : NeZero (a.layout.p r) := ⟨(a.layout.pos r).ne'⟩
  obtain ⟨hp,h₁,h₂⟩ := limits hk
  obtain ⟨hD,hy,hz⟩ := l.aligned hr hs' hk (by omega)
  have hn : 0 < n := by omega
  have hsq : n ≤ n^2 := Nat.le_self_pow (by decide) _
  have hi := abs_le.mp hp.bound
  rw [l.raw hr hs']
  exact Mesh.kernel_same (l.point x rfl) (l.point (first x k) hr)
    (l.point (last x k) hs') l.unit l.theta u e hD hy hz hn hM
    (l.width h hU _ hr) (l.width h hU _ hs') hp.index (by omega)
    hp.pos (by omega) hp.reduced.symm

theorem cross (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (hk : k ∈ a.codes x) (hp : a.layout.p r ≤ n) (hq : a.layout.p s ≤ n)
    (hg : IsCoprime (k.2.1 * a.layout.p s) ((k.1:ℤ) * a.layout.p r))
    (u : ZMod (B*M*P)) (e : E) :
    a.codeMean x u e k ≤ l.cost hr hs (B*M) u e := by
  letI : NeZero (a.layout.p r) := ⟨(a.layout.pos r).ne'⟩
  letI : NeZero (a.layout.p s) := ⟨(a.layout.pos s).ne'⟩
  obtain ⟨hprim,h₁,h₂⟩ := limits hk
  obtain ⟨hD,hy,hz⟩ := l.aligned hr hs hk (by omega)
  have hn : 0 < n := by omega
  have hi := abs_le.mp hprim.bound
  rw [l.raw hr hs]
  exact Mesh.kernel_cross (l.point x rfl) (l.point (first x k) hr)
    (l.point (last x k) hs) l.unit l.theta u e hD hy hz hn hM
    (l.width h hU _ hr) (l.width h hU _ hs) hprim.index
    (by rw [sq]; exact Nat.mul_le_mul (by omega) hq) hprim.pos
    (by rw [sq]; exact Nat.mul_le_mul (by omega) hp) hg

end Labels
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Labels.width
#print axioms NTL157.GridLine.Design.Labels.same
#print axioms NTL157.GridLine.Design.Labels.cross
