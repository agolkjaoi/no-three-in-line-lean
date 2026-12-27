import NTL157.Atlas

/-! The signed reduction is unique. Conversely the ordered pair of sites
is determined by the pivot and the code, irrespective of the direction. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Plane
open scoped Classical

variable {n : ℕ} {x y z : Grid n} {d : Dir}

variable {e : Dir} {c c' : Code}

private theorem cross {i b j k w v : ℤ}
    (hw : w ≠ 0) (hi : i*w=j*v) (hb : b*w=k*v) : i*k = b*j := by
  apply mul_right_cancel₀ hw
  calc
    _ = (i*w)*k := by ring
    _ = (b*w)*j := by rw [hi,hb]; ring
    _ = _ := by ring

theorem Encoded.unique (h : Encoded x y z d c) (h' : Encoded x y z e c') : c = c' := by
  have hg : good (c.2.1,c.1) := ⟨h.primitive.reduced.symm,Or.inl h.primitive.pos⟩
  have hg' : good (c'.2.1,c'.1) := ⟨h'.primitive.reduced.symm,Or.inl h'.primitive.pos⟩
  have he : (c.2.1,(c.1:ℤ)) = (c'.2.1,(c'.1:ℤ)) := by
    apply parallel_eq hg hg'
    by_cases h₁ : c.2.2.1 = 0
    · have h₂ : c.2.2.2 ≠ 0 := fun hx => h.nonzero (Prod.ext h₁ hx)
      exact cross h₂ (h.near.2.symm.trans h'.near.2) (h.far.2.symm.trans h'.far.2)
    · exact cross h₁ (h.near.1.symm.trans h'.near.1) (h.far.1.symm.trans h'.far.1)
  obtain ⟨hi,hb⟩ := Prod.mk.inj he
  refine Prod.ext (Int.ofNat_inj.mp hb) (Prod.ext hi (Prod.ext ?_ ?_))
  · apply mul_left_cancel₀ h.primitive.pos.ne'
    exact (h.far.1.symm.trans h'.far.1).trans (by rw [hb])
  · apply mul_left_cancel₀ h.primitive.pos.ne'
    exact (h.far.2.symm.trans h'.far.2).trans (by rw [hb])

theorem Encoded.decoded {v w : Grid n} (h : Encoded x y z d c)
    (h' : Encoded x v w e c) : y = v ∧ z = w := by
  have h₁ := h.near
  have h₂ := h'.near
  have h₃ := h.far
  have h₄ := h'.far
  unfold step at *
  exact ⟨Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega)),
    Prod.ext (Fin.ext (by omega)) (Fin.ext (by omega))⟩

theorem Encoded.field {M : ℕ} (h : Encoded x y z d c) (hm : n < M) :
    vec M c.2.2 ≠ 0 :=
  Slope.reduce_ne_zero h.nonzero (max_le_iff.mp (h.upper.trans (Nat.div_le_self _ _))) hm

end NTL157.GridLine

#print axioms NTL157.GridLine.Encoded.unique
#print axioms NTL157.GridLine.Encoded.decoded
#print axioms NTL157.GridLine.Encoded.field
