import NTL157.RunMotion

/-! Build a concrete shift batch using only nonempty clipped rectangles.
Every tile consumes one of at most two signs times u squared slots. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

namespace Runs
variable (r : a.Runs x u) (g : Cuts a.q) (m : Motion a.q) (l : a.Labels)

def block (W : Dir) (y : Slot u) : Shift.Piece :=
  let t := r.roles W y
  let L := n / ht W
  (r.rect g W y).piece (L / g.D + 1) (m.edge t) m.cutoff (2*L)
    (2001*a.layout.p t.1*a.layout.k t.1)
    (2001*a.layout.p t.2*a.layout.k t.2)
    y.1 (r.price W y)

def pack : Shift.Pack (r.Tiles g) (Fin a.q × Fin a.q) where
  piece i := r.block g m i.val.1 i.val.2
  W i := i.val.1
  key i := r.roles i.val.1 i.val.2
  rule := m.rule l x
  η := m.η
  T := m.T

theorem mem_part (hd : 0 < g.D) (i : r.Tiles g) {c : Code} :
    c ∈ (r.pack g m l).part i ↔ r.slice g i.val.1 i.val.2 c :=
  r.member g hd _ _ (r.block g m i.val.1 i.val.2) rfl

theorem exists_part (i : r.Tiles g) : ((r.pack g m l).part i).Nonempty := by
  obtain ⟨p,hp⟩ := i.property
  exact ⟨_,mem_image_of_mem (((r.pack g m l).piece i).signedCode i.val.1) hp⟩

end Runs

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Runs.mem_part
#print axioms NTL157.GridLine.Design.Runs.exists_part
