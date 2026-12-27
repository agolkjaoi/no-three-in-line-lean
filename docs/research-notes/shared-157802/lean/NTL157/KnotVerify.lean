import NTL157.KnotCompute
import NTL157.KnotStrips

/-! Connect the kernel's finite arithmetic to the sum over all grid cells,
and then to real line bounds in all directions of height at most four. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

variable (data : List ℕ)

theorem pack_eq (rev : Bool) (b k : ℕ) :
    pack data rev b k = packed (decode data) rev b k := by
  rw [pack,sumUp_fin,packed,Fintype.sum_prod_type]
  refine sum_congr rfl fun i _ => ?_
  rw [row,sumUp_fin,sum_mul]
  refine sum_congr rfl fun j _ => ?_
  simp only [decode,base,col,pow_add,mul_assoc]

theorem exact_sum (hc : Checks data) : ∑ i, decode data i = mass := by
  rw [← mass_eq,← pack_eq]
  exact hc.1

def table (hc : Checks data) : Density :=
  density (decode data) (decode_bound data) (exact_sum data hc).ge

theorem table_chords (hc : Checks data) : (table data hc).Chords := by
  obtain ⟨h₁,h₂⟩ := strips (decode data) (decode_bound data)
    (by rw [← pack_eq]; exact hc.2.1) (by rw [← pack_eq]; exact hc.2.2.1)
  refine all_chords _ (integer_axes _ _ _ h₁ h₂) ?_
  intro rev b k hv
  refine integer_test _ _ _ rev b k (diagonal _ (decode_bound data) rev b k hv ?_)
  rw [← pack_eq,← rep_eq,← rep_eq]
  exact hc.2.2.2 rev ⟨b,Nat.lt_succ_of_le hv.2.1⟩ ⟨k,Nat.lt_succ_of_le hv.2.2.2.1⟩ hv

end NTL157.Knot

#print axioms NTL157.Knot.pack_eq
#print axioms NTL157.Knot.exact_sum
#print axioms NTL157.Knot.table_chords
