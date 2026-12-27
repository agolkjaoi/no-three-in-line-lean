import NTL157.MirrorDataCheck

/-! Decode the transposition and diagonal variation tests. The difference
between the endpoint ticks controls the sum of the two affine gradients,
so the same test works on both halves of each pixel. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Knot NoThreeLine Angle

private theorem symm_sound (n b : ℕ) (f : List ℕ) (h : symmetricDigits n b f = true)
    (x y : ℕ) (hx : x < n) (hy : y < n) :
    digit b (f.getD y 0) x = digit b (f.getD x 0) y := by
  unfold symmetricDigits at h
  exact beq_iff_eq.mp (allBelow_sound _ _ (allBelow_sound _ _ h x hx) y hy)

theorem g_symm (i : Grid 160) : actual.g i.swap = actual.g i := by
  have h : decode words i.swap = decode words i :=
    symm_sound _ _ _ density_check _ _ i.1.isLt i.2.isLt
  exact congrArg (fun n : ℕ => (n:ℝ)/1000000000000) h

variable (f : List ℕ) (hf : f = fields.T ∨ f = fields.U ∨ f = fields.S)
include hf

private theorem clocks_ok : clockChecks f = true := by
  rcases hf with rfl | rfl | rfl
  · exact t_check
  · exact u_check
  · exact s_check

theorem tick_symm (x y : ℕ) (hx : x ≤ 160) (hy : y ≤ 160) : tickAt f y x = tickAt f x y := by
  have hc := Bool.and_eq_true_iff.mp (clocks_ok f hf)
  have h := symm_sound _ _ _ hc.1 x y (Nat.lt_succ_of_le hx) (Nat.lt_succ_of_le hy)
  exact congrArg (fun n : ℕ => (n:ℝ)-2^48) h

theorem diagonal_ne (i : Grid 160) :
    tickAt f i.1.val i.2.val ≠ tickAt f (i.1.val+1) (i.2.val+1) := by
  have ht : varyingDigits f = true := (Bool.and_eq_true_iff.mp (clocks_ok f hf)).2
  unfold varyingDigits at ht
  have h := allBelow_sound _ _ (allBelow_sound _ _ ht _ i.1.isLt) _ i.2.isLt
  simp only [Bool.not_eq_true',beq_eq_false_iff_ne] at h
  intro he
  apply h
  unfold tickAt at he
  exact Nat.cast_injective (sub_left_inj.mp he)

theorem field_nonflat (i : Grid 160) (s : Bool) :
    (fieldKey f i s).X ≠ 0 ∨ (fieldKey f i s).Y ≠ 0 := by
  have h : (fieldKey f i s).X + (fieldKey f i s).Y =
      160*(tickAt f (i.1.val+1) (i.2.val+1) - tickAt f i.1.val i.2.val) := by
    cases s <;> simp only [fieldKey,Bool.false_eq_true,if_false,if_true] <;> ring
  by_contra! he
  apply diagonal_ne f hf i
  linarith only [h,he.1,he.2]

end NTL157.Mirror

#print axioms NTL157.Mirror.g_symm
#print axioms NTL157.Mirror.tick_symm
#print axioms NTL157.Mirror.diagonal_ne
#print axioms NTL157.Mirror.field_nonflat
