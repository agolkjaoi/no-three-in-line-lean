import NTL157.RunSlice

/-! D5. A signed rectangle recovers actual predecessors, their two
roles and their weight. A code determines at most one such rectangle
on the displacement, even when different runs have identical data. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Runs
open NoThreeLine

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}
    {r : a.Runs x u} {g : Cuts a.q} {W : Dir} {y : Slot u} {c : Code}

private theorem signed_offset {s : Bool} {i : ℤ} (h : if s then i < 0 else 0 < i) :
    i ≠ 0 ∧ signed s i.natAbs = i := by
  cases s <;> simp only [signed, Bool.false_eq_true, if_false, if_true] at h ⊢ <;> omega

private theorem slice_gt (hg : g.Good n) (hc : r.slice g W y c) : 1 < c.1 :=
  lt_trans (by decide : 1 < 8) (lt_of_le_of_lt (hg.first (r.roles W y)) hc.2.2.2.2.1.1)

theorem Exact.actual (h : r.Exact) (hg : g.Good n) (hw : W ∈ a.rays x)
    (hc : r.slice g W y c) :
    c ∈ a.codes x ∧ a.group x c = r.roles W y ∧ a.pairWeight x c = r.price W y := by
  have hb := slice_gt hg hc
  obtain ⟨he,hs,hn,hf,_,_,hle,hcop⟩ := hc
  obtain ⟨hi,hsgn⟩ := signed_offset hs
  have hnear := h.read W hw y.1 y.2.1 c.2.1.natAbs (Int.natAbs_pos.mpr hi) hn
  have hfar := h.read W hw false y.2.2 c.1 (by omega) hf
  rw [hsgn] at hnear
  rw [show signed false c.1 = (c.1:ℤ) from rfl] at hfar
  constructor
  · change (c.1,c.2.1,c.2.2) ∈ a.codes x
    rw [he]
    exact (a.ray_codes hb).mpr ⟨hw,hnear.1,hfar.1,hi,hle,hcop⟩
  · simp only [group,tag,first,last,pairWeight,he,hnear.2.1,hfar.2.1,
      hnear.2.2,hfar.2.2,roles,near,far,price,and_self]

theorem Exact.separate (h : r.Exact) (hg : g.Good n) (hw : W ∈ a.rays x)
    {z : Slot u} (hc : r.slice g W y c) (hc' : r.slice g W z c) : y = z := by
  have hb := slice_gt hg hc
  have hi := Int.natAbs_pos.mpr (signed_offset hc.2.1).1
  have hs : y.1 = z.1 := by
    have hy := hc.2.1
    have hz := hc'.2.1
    cases ey : y.1 <;> cases ez : z.1 <;> simp [ey,ez] at hy hz ⊢ <;> omega
  refine Prod.ext hs (Prod.ext ?_ ?_)
  · apply h.unique W hw y.1 c.2.1.natAbs hi _ _ hc.2.2.1
    rw [hs]
    exact hc'.2.2.1
  · exact h.unique W hw false c.1 (by omega) _ _ hc.2.2.2.1 hc'.2.2.2.1

end NTL157.GridLine.Design.Runs

#print axioms NTL157.GridLine.Design.Runs.Exact.actual
#print axioms NTL157.GridLine.Design.Runs.Exact.separate
