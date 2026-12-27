import NTL157.KnotGuard
import NTL157.KnotInteger
import NTL157.KnotWeights
import NTL157.KnotWhole

/-! The two block factors perform the convolution for every cell at
once. Bounding the resulting coefficients first makes the packed test
sound even when many cells have the same initial exponent. -/
set_option autoImplicit false
namespace NTL157.Knot
open NoThreeLine Finset

def packed (g : Raw) (rev : Bool) (b k : ℕ) : ℕ :=
  ∑ i, g i * radix^(base rev b k i)

theorem packed_poly (g : Raw) (rev : Bool) (b k : ℕ) :
    ∑ q ∈ range (160*(b+k)), observed g rev b k q * radix^q =
      packed g rev b k * radix * widthSum radix b * widthSum radix k := by
  simp only [observed,packed,sum_mul]
  rw [sum_comm]
  refine sum_congr rfl fun i _ => ?_
  calc
    _ = g i * (∑ q ∈ range (160*(b+k)), ticks b k q (base rev b k i) * radix^q) := by
      rw [mul_sum]
      refine sum_congr rfl fun q _ => ?_
      ring
    _ = _ := by
      rw [tick_poly radix b k _ _ (base_range rev b k i)]
      ring

private theorem observed_small (g : Raw) (hg : ∀ i, g i ≤ 9000000000000)
    (rev : Bool) (b k : ℕ) (hb : b ≤ 4) (q : ℕ) : observed g rev b k q < half := by
  calc
    _ ≤ ∑ _i : Grid 160, 4 * 9000000000000 := by
      apply sum_le_sum
      intro i _
      exact Nat.mul_le_mul (by unfold ticks; omega) (hg i)
    _ < half := by
      rw [sum_const,card_univ,Fintype.card_prod,Fintype.card_fin,smul_eq_mul]
      decide

theorem diagonal (g : Raw) (hg : ∀ i, g i ≤ 9000000000000) (rev : Bool) (b k : ℕ)
    (hv : Valid b k)
    (ht : guard (160*(b+k)) (limit*b*k)
      (packed g rev b k * radix * widthSum radix b * widthSum radix k)) :
    ∀ q < 160*(b+k), observed g rev b k q ≤ limit*b*k := by
  have hl : limit*b*k < half :=
    (Nat.mul_le_mul (Nat.mul_le_mul_left limit hv.2.1) hv.2.2.2.1).trans_lt
      (by decide : limit*4*4 < half)
  rw [← packed_poly] at ht
  exact guard_bound (observed g rev b k) (fun q _ => observed_small g hg rev b k hv.2.1 q) hl ht

end NTL157.Knot

#print axioms NTL157.Knot.packed_poly
#print axioms NTL157.Knot.diagonal
