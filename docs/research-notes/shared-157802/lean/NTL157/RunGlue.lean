import NTL157.RunPack
import NTL157.RunActual
import NTL157.RunFind

/-! The family of clipped rectangles is an exact decomposition of
the long pairs. Its keys and masses are read from the two bands. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

namespace Runs
variable {r : a.Runs x u} {g : Cuts a.q} {m : Motion a.q} {l : a.Labels}

theorem thin_pos {q : ℕ} {g : Cuts q} (hg : g.Good n) : 0 < g.D :=
  Nat.cast_pos.mp (lt_of_lt_of_le (by norm_num) hg.thin)

theorem Exact.data (h : r.Exact) (hg : g.Good n) (i : r.Tiles g) {c : Code}
    (hc : c ∈ (r.pack g m l).part i) :
    c ∈ a.codes x ∧ a.group x c = r.roles i.val.1 i.val.2 ∧
      a.pairWeight x c = r.price i.val.1 i.val.2 :=
  h.actual hg i.val.1.property ((r.mem_part g m l (thin_pos hg) i).mp hc)

theorem Exact.all_long (h : r.Exact) (hg : g.Good n) (c : Code)
    (hc : c ∈ a.codes x) (hl : g.long (a.group x) n c) :
    c ∈ (r.pack g m l).batch.tiles (r.pack g m l).vec := by
  obtain ⟨i,hi⟩ := h.locate hg hc hl
  exact (r.pack g m l).cover ((r.mem_part g m l (thin_pos hg) i).mpr hi)

theorem Exact.tiling (h : r.Exact) (hg : g.Good n) :
    l.Tiling x (r.pack g m l).batch (r.pack g m l).vec := by
  refine (r.pack g m l).tiling (fun i _ hc => (h.data hg i hc).1) ?_ ?_
  · intro i j c hi hj
    have fi := (r.mem_part g m l (thin_pos hg) i).mp hi
    have fj := (r.mem_part g m l (thin_pos hg) j).mp hj
    have ew := fi.1.symm.trans fj.1
    rw [← ew] at fj
    exact Subtype.ext (Prod.ext (Subtype.ext ew)
      (h.separate hg i.val.1.property fi fj))
  · intro i c hc
    obtain ⟨_,ht,hw⟩ := h.data hg i hc
    let t := r.roles i.val.1 i.val.2
    change (a.tag x c).2.2 = t at ht
    refine ⟨hw,?_,?_,?_⟩
    · rw [ht]
      rfl
    · rw [ht]
      rfl
    · unfold Labels.phases
      rw [ht]
      rfl

end Runs

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Runs.thin_pos
#print axioms NTL157.GridLine.Design.Runs.Exact.data
#print axioms NTL157.GridLine.Design.Runs.Exact.all_long
#print axioms NTL157.GridLine.Design.Runs.Exact.tiling
