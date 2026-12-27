import NTL157.AnglePlan

/-! Each open triangle uses four strict pixel boundaries and one
strict diagonal. In a half-open pixel the missing points are on the
lower coordinate walls or on the common diagonal. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open NoThreeLine Tune Angle GridLine.Design

def holds (fs : List Face) (z : ℝ × ℝ) :=
  ∀ f ∈ fs, evalKey f.key z < f.bound ∨ (evalKey f.key z = f.bound ∧ f.strict = false)

theorem holds_append (fs gs : List Face) (z : ℝ × ℝ) :
    holds (fs ++ gs) z ↔ holds fs z ∧ holds gs z := by
  simp only [holds,List.forall_mem_append]

def triFaces (i : Grid 160) (s : Bool) : List Face :=
  [⟨⟨-160,0,0⟩,-(i.1.val:ℝ),true⟩,
   ⟨⟨160,0,0⟩,(i.1.val:ℝ)+1,true⟩,
   ⟨⟨0,-160,0⟩,-(i.2.val:ℝ),true⟩,
   ⟨⟨0,160,0⟩,(i.2.val:ℝ)+1,true⟩,
   if s then ⟨⟨160,-160,0⟩,(i.1.val:ℝ)-i.2.val,true⟩
   else ⟨⟨-160,160,0⟩,(i.2.val:ℝ)-i.1.val,true⟩]

theorem tri_spec (i : Grid 160) (s : Bool) (z : ℝ × ℝ) :
    holds (triFaces i s) z ↔
      (i.1.val:ℝ) < 160*z.1 ∧ 160*z.1 < (i.1.val:ℝ)+1 ∧
      (i.2.val:ℝ) < 160*z.2 ∧ 160*z.2 < (i.2.val:ℝ)+1 ∧
      (if s then 160*z.1-i.1.val < 160*z.2-i.2.val
       else 160*z.2-i.2.val < 160*z.1-i.1.val) := by
  cases s <;> simp [holds,triFaces,evalKey,neg_mul] <;>
    intro _ _ _ _ <;> constructor <;> intro h <;> linarith only [h]

theorem tri_cell (i : Grid 160) (s : Bool) (z : ℝ × ℝ) (h : holds (triFaces i s) z) :
    inCell i z.1 z.2 := by
  obtain ⟨hx,hx',hy,hy',_⟩ := (tri_spec i s z).mp h
  exact ⟨hx.le,hx',hy.le,hy'⟩

private theorem same_index {i j : Fin 160} {x : ℝ}
    (hi : (i.val:ℝ) ≤ x) (hi' : x < (i.val:ℝ)+1)
    (hj : (j.val:ℝ) ≤ x) (hj' : x < (j.val:ℝ)+1) : i = j := by
  have h₁ : i.val < j.val + 1 := by exact_mod_cast hi.trans_lt hj'
  have h₂ : j.val < i.val + 1 := by exact_mod_cast hj.trans_lt hi'
  exact Fin.ext (by omega)

theorem tri_unique (i j : Grid 160) (s t : Bool) (z : ℝ × ℝ)
    (h : holds (triFaces i s) z) (g : holds (triFaces j t) z) : i = j ∧ s = t := by
  obtain ⟨hi,hi',hj,hj'⟩ := tri_cell i s z h
  obtain ⟨ha,ha',hb,hb'⟩ := tri_cell j t z g
  have he : i = j := Prod.ext (same_index hi hi' ha ha') (same_index hj hj' hb hb')
  subst j
  have hs := ((tri_spec i s z).mp h).2.2.2.2
  have ht := ((tri_spec i t z).mp g).2.2.2.2
  refine ⟨rfl,?_⟩
  cases s <;> cases t <;> simp at hs ht ⊢ <;> linarith only [hs,ht]

theorem tri_cover (i : Grid 160) (z : ℝ × ℝ) (h : inCell i z.1 z.2) :
    (∃ s, holds (triFaces i s) z) ∨
    (160*z.1 = (i.1.val:ℝ) ∨ 160*z.2 = (i.2.val:ℝ) ∨ 160*z.1-i.1.val = 160*z.2-i.2.val) := by
  obtain ⟨hx,hx',hy,hy'⟩ := h
  rcases hx.eq_or_lt with he|hx
  · exact .inr (.inl he.symm)
  rcases hy.eq_or_lt with he|hy
  · exact .inr (.inr (.inl he.symm))
  rcases lt_trichotomy (160*z.1-i.1.val) (160*z.2-i.2.val) with hd|hd|hd
  · exact .inl ⟨true,(tri_spec i true z).mpr ⟨hx,hx',hy,hy',by simpa using hd⟩⟩
  · exact .inr (.inr (.inr hd))
  · exact .inl ⟨false,(tri_spec i false z).mpr ⟨hx,hx',hy,hy',by simpa using hd⟩⟩

end NTL157.Knot

#print axioms NTL157.Knot.holds_append
#print axioms NTL157.Knot.tri_spec
#print axioms NTL157.Knot.tri_cell
#print axioms NTL157.Knot.tri_unique
#print axioms NTL157.Knot.tri_cover
