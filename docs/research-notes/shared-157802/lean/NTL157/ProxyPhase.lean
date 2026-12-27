import NTL157.ProxyKernel
import NTL157.AtlasRawCross
import NTL157.MeshOffset

/-! The different-label proxy uses just the signed pivot tick, phase,
and role data from a group. It also covers equal-distance ties. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}

def phases (x : Grid n) (j : Tag a.q) : Short.Triple :=
  ⟨l.c (a.layout.role x),l.c j.2.2.1,l.c j.2.2.2,0,0⟩

def mainKernel (x : Grid n) (j : Tag a.q) (z : ℤ) (θ : ZMod M) :=
  Kernel.D (2001*M)
    (j.1 * (2001 * a.layout.p j.2.2.1 * a.layout.k j.2.2.1))
    (j.2.1.natAbs * (2001 * a.layout.p j.2.2.2 * a.layout.k j.2.2.2))
    ((l.phases x j).phase j.1 j.2.1 z θ)

variable (d : l.Phase F)

theorem cost_phase {r s : Fin a.q} (hr : a.layout.role (first x k) = r)
    (hs : a.layout.role (last x k) = s)
    {u : ZMod (2001*M*P)} (hu : u ∈ (a.site x).window) (t : E) :
    l.cost hr hs (2001*M) u t =
    a.pairWeight x k *
      (l.mainKernel x (a.tag x k) ((a.site x).signed u) (d.split t).1 + 4/(n:ℝ)^8) := by
  subst r s
  let r := a.layout.role (first x k)
  let s := a.layout.role (last x k)
  letI : NeZero (a.layout.p r) := ⟨(a.layout.pos r).ne'⟩
  letI : NeZero (a.layout.p s) := ⟨(a.layout.pos s).ne'⟩
  rw [l.site x rfl] at hu
  have he := Mesh.kernel_offset (l.phases x (a.tag x k)) (l.point x rfl)
    (l.point (first x k) rfl) (l.point (last x k) rfl) rfl rfl rfl l.unit l.theta hu t
    k.1 k.2.1 (k.1 * (a.site (first x k)).radius)
      (k.2.1.natAbs * (a.site (last x k)).radius)
  rw [cost,he,l.radius (first x k) rfl,l.radius (last x k) rfl,d.value,l.site x rfl]
  rfl

variable [Fintype E] [Fintype F] [Nonempty E]

theorem cross_test {j : Tag a.q} (h : a.Parameters role) (hU : 2 ≤ a.U) (hM : n^12 ≤ M)
    (hc : ∀ i, 1 ≤ l.c i ∧ l.c i ≤ 9) (hp : ∀ i, 8 < a.layout.p i)
    (hne : l.c j.2.2.1 ≠ l.c j.2.2.2) (hd : a.layout.p j.2.2.1 ≠ a.layout.p j.2.2.2)
    (b : Short.Batch) {V : Proxy a.q M}
    (hv : ∀ z θ, a.boxWeight x j * l.mainKernel x j z θ ≤ V j z θ) :
    a.LocalTest d.split b x V j := by
  refine a.group_kernel d.split b h (l.mainKernel x j)
    (fun _ _ => by unfold mainKernel Kernel.D; positivity) ?_ hv
  intro u hu t c hk ht
  subst j
  exact (l.kept_cross (k := c) (x := x) rfl rfl d h hc hne hk hd (hp _) (hp _)
    hU hM u t).trans_eq (l.cost_phase d rfl rfl hu t)

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.cost_phase
#print axioms NTL157.GridLine.Design.Labels.cross_test
