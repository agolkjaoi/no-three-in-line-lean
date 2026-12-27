import NTL157.KnotInterp

/-! Integer overlap samples form a shifted convolution of two constant
blocks. The offset of one puts the first positive coefficient at f+1. -/
set_option autoImplicit false
namespace NTL157.Knot
open Finset

def widthSum (B b : ℕ) := ∑ a ∈ range b, B^a

private theorem one_row (k q f a : ℕ) :
    (∑ c ∈ range k, if f+a+c+1 = q then 1 else 0) =
      if q-f-k ≤ a ∧ a < q-f then 1 else 0 := by
  by_cases h : q-f-k ≤ a ∧ a < q-f
  · have hm : q-(f+a+1) ∈ range k := mem_range.mpr (by omega)
    rw [if_pos h, sum_eq_single_of_mem _ hm, if_pos (by omega)]
    intro c _ hc
    exact if_neg (by omega)
  · rw [if_neg h]
    apply sum_eq_zero
    intro c hc
    have := mem_range.mp hc
    exact if_neg (by omega)

theorem tick_pairs (b k q f : ℕ) :
    ticks b k q f = ∑ a ∈ range b, ∑ c ∈ range k, if f+a+c+1 = q then 1 else 0 := by
  have hr : ((range b).filter fun a => q-f-k ≤ a ∧ a < q-f) = Ico (q-f-k) (min b (q-f)) := by
    ext a
    simp only [mem_filter, mem_range, mem_Ico]
    omega
  simp_rw [one_row]
  rw [← sum_filter,hr,sum_const,Nat.card_Ico,smul_eq_mul,mul_one]
  rfl

theorem tick_poly (B b k f n : ℕ) (h : f+b+k ≤ n) :
    (∑ q ∈ range n, ticks b k q f * B^q) = B^f * B * widthSum B b * widthSum B k := by
  simp only [tick_pairs,sum_mul]
  rw [sum_comm (s := range n)]
  conv_rhs =>
    rw [widthSum, widthSum]
    lhs
    rw [mul_sum]
  rw [sum_mul]
  refine sum_congr rfl fun a ha => ?_
  rw [sum_comm (s := range n),mul_sum]
  refine sum_congr rfl fun c hc => ?_
  have ha' := mem_range.mp ha
  have hc' := mem_range.mp hc
  have hm : f+a+c+1 ∈ range n := mem_range.mpr (by omega)
  rw [sum_eq_single_of_mem _ hm, if_pos rfl, one_mul, pow_add, pow_add, pow_add, pow_one]
  · ring
  · intro q _ hq
    rw [if_neg (Ne.symm hq),zero_mul]

end NTL157.Knot

#print axioms NTL157.Knot.tick_pairs
#print axioms NTL157.Knot.tick_poly
