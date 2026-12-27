import NTL157.MirrorData
import NTL157.KnotRole

/-! The flip exchanges the two open triangles, keeps their distance
class, and transposes all three interpolated fields. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

def source (f : List ℕ) := f = fields.T ∨ f = fields.U ∨ f = fields.S

theorem field_swap (f : List ℕ) (hf : source f) (i : Grid 160) (s : Bool) (z : ℝ × ℝ) :
    evalKey (fieldKey f i.swap (!s)) z.swap = evalKey (fieldKey f i s) z := by
  have hx : i.1.val+1 ≤ 160 := i.1.isLt
  have hy : i.2.val+1 ≤ 160 := i.2.isLt
  have hx' : i.1.val ≤ 160 := Nat.le_of_lt i.1.isLt
  have hy' : i.2.val ≤ 160 := Nat.le_of_lt i.2.isLt
  cases s
  · simp only [Bool.not_false,field_upper,field_lower,Prod.fst_swap,Prod.snd_swap]
    rw [tick_symm f hf _ _ hx' hy',tick_symm f hf _ _ hx hy',tick_symm f hf _ _ hx hy]
  · simp only [Bool.not_true,field_lower,field_upper,Prod.fst_swap,Prod.snd_swap]
    rw [tick_symm f hf _ _ hx' hy',tick_symm f hf _ _ hx' hy,tick_symm f hf _ _ hx hy]

theorem tri_swap (i : Grid 160) (s : Bool) (z : ℝ × ℝ) :
    holds (triFaces i.swap (!s)) z.swap ↔ holds (triFaces i s) z := by
  cases s <;> simp only [tri_spec,Prod.fst_swap,Prod.snd_swap,Bool.not_false,Bool.not_true,
    Bool.false_eq_true,if_false,if_true] <;> tauto

theorem distance_swap (i : Grid 160) (s : Bool) : distance i.swap (!s) = distance i s := by
  cases s <;> simp only [distance,Prod.fst_swap,Prod.snd_swap,Bool.not_false,Bool.not_true,
    Bool.false_eq_true,if_false,if_true] <;> omega

theorem class_swap (i : Grid 160) (s : Bool) (j : Fin 4) :
    classOf i.swap (!s) j = classOf i s j := by
  simp only [classOf,earlyRole,distance_swap]

theorem clock_swap (i : Grid 160) (s : Bool) (j : Fin 4) (z : ℝ × ℝ) :
    evalKey (clockKey fields i.swap (!s) j) z.swap = evalKey (clockKey fields i s j) z := by
  unfold clockKey
  apply field_swap
  unfold source
  split <;> tauto

theorem clock_nonflat (i : Grid 160) (s : Bool) (j : Fin 4) :
    (clockKey fields i s j).X ≠ 0 ∨ (clockKey fields i s j).Y ≠ 0 := by
  unfold clockKey
  apply field_nonflat
  split <;> tauto

end NTL157.Mirror

#print axioms NTL157.Mirror.field_swap
#print axioms NTL157.Mirror.tri_swap
#print axioms NTL157.Mirror.distance_swap
#print axioms NTL157.Mirror.class_swap
#print axioms NTL157.Mirror.clock_swap
#print axioms NTL157.Mirror.clock_nonflat
