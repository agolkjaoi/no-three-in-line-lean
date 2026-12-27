import NTL157.RunTiled
import NTL157.RangeTarget
import NTL157.RayPatches
import NTL157.RunRoles

/-! # D5 with piecewise affine clocks

The input has one partition, a rank comparison, two unfiltered risk
sums and per-role tests. Both batches, the comparison pieces, the two
exceptional ranges and the discrepancy estimate are built in Lean. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine
open scoped Classical

namespace Design.Patches
variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} (v : a.Patches u)
    (l : a.Labels) (G : Fin a.q → Cuts a.q) (H : Fin a.q → Motion a.q)

def batch (x : Grid n) : Shift.Batch :=
  let i := a.layout.role x
  ((v.cut x).runs.pack (G i) (H i) l).batch

theorem tiled {role : Fin a.q → Table.Role} (p : a.Parameters role) (hv : v.Exact)
    (hm : Motion.PerRole l G H u) (x : Grid n) (hx : x ∈ a.sites) :
    l.Tiled x (G (a.layout.role x)) (v.batch l G H x) :=
  (hv.cut_exact hx).runs_exact.tiled p (hm.at_site hx)

end Design.Patches

def PatchInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (P M : ℕ) (_ : NeZero P) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n (2001*M*P) M E)
    (l : Design.Labels a) (F : Type) (_ : Fintype F) (d : l.Phase F)
    (r : Fin a.q → Table.Role) (u : ℕ) (v : a.Patches u)
    (G : Fin a.q → Design.Cuts a.q) (H : Fin a.q → Design.Motion a.q),
    l.Board d r (fun x => G (a.layout.role x)) ∧ v.Exact ∧ Design.Motion.PerRole l G H u

theorem target_of_patches (h : PatchInputs) : Target157802 := by
  apply target_of_tiling
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨P,M,nz,hp,E,fe,ne,a,l,F,ff,d,r,u,v,G,H,p,hv,hm⟩ := g n hn
  exact ⟨P,M,nz,hp,E,fe,ne,a,l,F,ff,d,r,fun x => G (a.layout.role x),
    v.batch l G H,p,v.tiled l G H p.toParameters hv hm⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.Patches.tiled
#print axioms NTL157.GridLine.target_of_patches
