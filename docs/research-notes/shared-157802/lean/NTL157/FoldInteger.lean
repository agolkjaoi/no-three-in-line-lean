import NTL157.FoldPlain

/-! Exact integer numerator for a direct angular bin. Symmetry permits
storing just the six upper-triangular entries. All sums use unbounded
natural numbers, independent of the accumulator in the external verifier. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Angle Finset

def entry (v : Table.Role) (B : Vectors) (a b : Fin 3) : ℕ :=
  ∑ i, ∑ j, Table.price v i j * (2*B i a 0*B j b 0 + B i a 0*B j b 1 +
    B i a 1*B j b 0 + 2*B i a 1*B j b 1)

theorem entry_eq {l r : ℝ} {h d : ℕ} (len : r-l = (h:ℝ)/d)
    (v : Table.Role) (B : Vectors) (a b : Fin 3) :
    directBill v l r B a b = ((h * entry v B a b:ℕ):ℝ)/(d*6*10^12*Table.F) := by
  simp only [entry,directBill,Nat.cast_mul,Nat.cast_sum,div_eq_mul_inv,sum_mul,mul_sum]
  refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
  norm_num [productCost,Table.coeff,Table.F,len,ticks,div_eq_mul_inv,mul_inv_rev]
  ring

theorem symmetric_price (v i j : Table.Role) : Table.price v i j = Table.price v j i := by
  by_cases h : Table.group i = Table.group j
  · simp [Table.price,Table.discount,h,min_comm (Table.width i) (Table.width j)]
  · simp [Table.price,Table.discount,h,Ne.symm h,min_comm (Table.width i) (Table.width j)]

theorem entry_symm (v : Table.Role) (B : Vectors) (a b : Fin 3) :
    entry v B a b = entry v B b a := by
  unfold entry
  rw [sum_comm]
  refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
  rw [symmetric_price v j i]
  ring

/-- Two matrix-vector products followed by the active-role loop. -/
def combine (v : Table.Role) (B : Vectors) (E : Finset Table.Role) (a b : Fin 3) : ℕ :=
  let m (e : Fin 2) (i : Table.Role) := ∑ j ∈ E, Table.price v i j * B j a e
  ∑ i ∈ E, (m 0 i * (2*B i b 0+B i b 1) + m 1 i * (B i b 0+2*B i b 1))

theorem combine_eq (v : Table.Role) (B : Vectors) (E : Finset Table.Role)
    (hz : ∀ i ∉ E, ∀ a e, B i a e = 0) (a b : Fin 3) :
    combine v B E a b = entry v B a b := by
  unfold combine entry
  rw [sum_comm (s := univ)]
  simp only [sum_mul,← sum_add_distrib]
  refine Eq.trans ?_ (sum_subset (subset_univ E) ?_)
  · refine sum_congr rfl fun i _ => ?_
    refine Eq.trans ?_ (sum_subset (subset_univ E) ?_)
    · refine sum_congr rfl fun j _ => ?_
      rw [symmetric_price v i j]
      ring
    · intro j _ h
      simp [hz j h]
  · intro i _ h
    simp [hz i h]

end NTL157.Fold

#print axioms NTL157.Fold.entry_eq
#print axioms NTL157.Fold.symmetric_price
#print axioms NTL157.Fold.entry_symm
#print axioms NTL157.Fold.combine_eq
