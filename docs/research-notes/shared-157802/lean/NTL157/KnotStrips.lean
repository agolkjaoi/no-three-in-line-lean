import NTL157.KnotDiagonal

/-! The zero exponent reads the total density. The two axis exponents
pack one strip sum into each digit, with the same carry guard as for
the non-axis projections. -/
set_option autoImplicit false
namespace NTL157.Knot
open NoThreeLine Finset

theorem mass_eq (g : Raw) : packed g false 0 0 = ∑ i, g i := by
  simp only [packed,base,zero_mul,zero_add,pow_zero,mul_one]

private theorem strip_guard (g : Fin 160 → Fin 160 → ℕ)
    (hg : ∀ i j, g i j ≤ 9000000000000)
    (ht : guard 160 limit (∑ i, (∑ j, g i j) * radix^i.val)) :
    ∀ i, (∑ j, g i j) ≤ limit := by
  let f (q : ℕ) := if h : q < 160 then ∑ j, g ⟨q,h⟩ j else 0
  have he (i : Fin 160) : f i.val = ∑ j, g i j := dif_pos i.isLt
  have hs : ∀ q < 160, f q < half := by
    intro q hq
    rw [he ⟨q,hq⟩]
    calc
      _ ≤ ∑ _j : Fin 160, 9000000000000 := sum_le_sum fun j _ => hg _ j
      _ < half := by
        rw [sum_const,card_univ,Fintype.card_fin,smul_eq_mul]
        decide
  have hh : guard 160 limit (∑ q ∈ range 160, f q * radix^q) := by
    rw [← Fin.sum_univ_eq_sum_range]
    simp only [he]
    exact ht
  intro i
  rw [← he i]
  exact guard_bound f hs (by decide) hh i.val i.isLt

theorem strips (g : Raw) (hg : ∀ i, g i ≤ 9000000000000)
    (ht : guard 160 limit (packed g false 0 1))
    (hu : guard 160 limit (packed g false 1 0)) :
    (∀ i, (∑ j, g (i,j)) ≤ limit) ∧ (∀ j, (∑ i, g (i,j)) ≤ limit) := by
  constructor
  · apply strip_guard (fun i j => g (i,j)) (fun i j => hg (i,j))
    rw [packed,Fintype.sum_prod_type] at ht
    simpa only [base,col,Bool.false_eq_true,if_false,zero_mul,zero_add,one_mul,sum_mul]
      using ht
  · apply strip_guard (fun j i => g (i,j)) (fun j i => hg (i,j))
    rw [packed,Fintype.sum_prod_type,sum_comm] at hu
    simpa only [base,zero_mul,add_zero,one_mul,sum_mul] using hu

end NTL157.Knot

#print axioms NTL157.Knot.mass_eq
#print axioms NTL157.Knot.strips
