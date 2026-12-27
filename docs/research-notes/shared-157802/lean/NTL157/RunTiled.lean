import NTL157.RangeTiled
import NTL157.RunGlue
import NTL157.RunFits

/-! Construct all comparisons and both budgets from the runs. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

namespace Runs
variable {r : a.Runs x u} {g : Cuts a.q} {m : Motion a.q} {l : a.Labels}
    {role : Fin a.q → Table.Role}

theorem Exact.bounds (h : r.Exact) (hp : a.Parameters role)
    (hm : m.Valid l x g u) (i : r.Tiles g) :
    0 ≤ r.price i.val.1 i.val.2 ∧ r.price i.val.1 i.val.2 ≤ Exceptional.unit n := by
  obtain ⟨c,hc⟩ := r.exists_part g m l i
  rw [← (h.data hm.cuts i hc).2.2]
  exact ⟨a.pairWeight_nn _ _,a.unit_bound hp _ _⟩

theorem Exact.tiled (h : r.Exact) (hp : a.Parameters role)
    (hm : m.Valid l x g u) : l.Tiled x g (r.pack g m l).batch := by
  let p := r.pack g m l
  refine ⟨hm.cuts,hm.short,p.checks hm.minError hm.maxError hm.level hm.checks
    (fun i => r.block_fits hm i (h.bounds hp hm i).1),?_,
    p.vec,Fintype.card (Slot u),?_,h.tiling hm.cuts,?_,h.all_long hm.cuts⟩
  · have hc : Fintype.card (Fin a.q × Fin a.q) = 441 := by
      simp only [Fintype.card_prod,Fintype.card_fin,hp.roles]
    rw [(r.pack g m l).allowance,hc]
    exact hm.fee
  · refine p.sparse (fun i => i.val.2)
      (fun _ _ he hi => Subtype.ext (Prod.ext (Subtype.ext he) hi))
      (fun i => a.ray_bounds i.val.1.property) (fun _ => le_rfl)
      hm.minError.le (fun i => (h.bounds hp hm i).2) ?_
    have he : Fintype.card (Slot u) = 2*u^2 := by
      simp [Slot,Fintype.card_prod,sq]
    rw [he]
    push_cast
    exact hm.padding
  · intro c hc
    obtain ⟨i,hi⟩ := p.mem_tiles.mp hc
    have hs := (r.mem_part g m l (thin_pos hm.cuts) i).mp hi
    rw [(h.data hm.cuts i hi).2.1]
    exact hs.2.2.2.2.1.2.1

end Runs

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Runs.Exact.bounds
#print axioms NTL157.GridLine.Design.Runs.Exact.tiled
