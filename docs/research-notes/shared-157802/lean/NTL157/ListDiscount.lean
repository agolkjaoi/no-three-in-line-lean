import NTL157.Discount

/-!
# Part E. Bounds for the three types of witness lists

A pair of updated factors can be charged either to the off-line counter
of that pair, or to a trial on its common line. The latter set is empty
when one factor omits that line. Throughout this file the root is counted
as one of the factors, and the pairs are ordered.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset
open scoped Classical

variable {α ι : Type*} {T : Finset ι} {F : Finset α} {k : ℕ}
    {A : ι → Finset α} {p : ι → ℝ} {K t C L : ℝ}

/-- A pointwise cover suffices even when an alarm has already frozen
one of the two endpoints. The two charging sets may overlap. -/
theorem overlap_bound {x y : α} {outside inside : Finset ι}
    (hp : ∀ i ∈ T, 0 ≤ p i)
    (cover : ∀ i ∈ T, x ∈ A i → y ∈ A i → i ∈ outside ∨ i ∈ inside)
    (off : (∑ i ∈ T, if i ∈ outside then p i else 0) ≤ C)
    (onl : (∑ i ∈ T, if i ∈ inside then p i else 0) ≤ L) :
    (∑ i ∈ T, if x ∈ A i ∧ y ∈ A i then p i else 0) ≤ C + L := by
  apply le_trans _ (add_le_add off onl)
  rw [← sum_add_distrib]
  refine sum_le_sum fun i hi => ?_
  have h := hp i hi
  by_cases hx : x ∈ A i ∧ y ∈ A i
  · rw [if_pos hx]
    rcases cover i hi hx.1 hx.2 with ho|ho
    · rw [if_pos ho]
      exact le_add_of_nonneg_right (by split <;> first | exact h | exact le_rfl)
    · rw [if_pos ho]
      exact le_add_of_nonneg_left (by split <;> first | exact h | exact le_rfl)
  · rw [if_neg hx]
    exact add_nonneg (by split <;> first | exact h | exact le_rfl)
      (by split <;> first | exact h | exact le_rfl)

/-- At most c*k block sites and one root give at most c*(c+1)*k²
ordered off-diagonal pairs. This includes the empty list of factors. -/
theorem ordered_count {c : ℕ} (hk : 0 < k) (hc : F.card ≤ c*k+1) :
    (F.offDiag.card : ℝ) ≤ (c:ℝ)*(c+1)*(k:ℝ)^2 := by
  have aux : F.offDiag.card ≤ c*(c+1)*k^2 := by
    rw [offDiag_card, show F.card*F.card - F.card = (F.card-1)*F.card by
      rw [Nat.sub_mul, one_mul]]
    have a : F.card-1 ≤ c*k := by omega
    have b : F.card ≤ (c+1)*k := by rw [add_mul, one_mul]; omega
    exact (Nat.mul_le_mul a b).trans_eq (by ring)
  exact_mod_cast aux

/-- Common bound with c appended sites per block, specialized below. -/
theorem discount_uniform {c : ℕ}
    (hp : ∀ i ∈ T, 0 ≤ p i ∧ p i ≤ 1/2)
    (sub : ∀ i ∈ T, A i ⊆ F)
    (hk : 0 < k) (hc : F.card ≤ c*k+1) (hn : 0 ≤ C)
    (pairs : ∀ x ∈ F, ∀ y ∈ F, x ≠ y →
      (∑ i ∈ T, if x ∈ A i ∧ y ∈ A i then p i else 0) ≤ C)
    (cost : (c:ℝ)*(c+1)* (2*C) ≤ L) :
    Real.exp (-(L*(k:ℝ)^2)) ≤ ∏ i ∈ T, Score.discount (p i) (A i).card := by
  apply discount_path (B := fun _ _ => C) hp sub pairs
  rw [sum_const, nsmul_eq_mul]
  calc
    _ ≤ (c:ℝ)*(c+1)*(k:ℝ)^2 * (2*C) :=
      mul_le_mul_of_nonneg_right (ordered_count hk hc) (by positivity)
    _ = (c:ℝ)*(c+1)*(2*C)*(k:ℝ)^2 := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right cost (sq_nonneg _)

/-- A line list has one omitted-line factor per block. Its pairs
only incur the off-line charge. -/
theorem discount_line (hp : ∀ i ∈ T, 0 ≤ p i ∧ p i ≤ 1/2)
    (sub : ∀ i ∈ T, A i ⊆ F)
    (hk : 0 < k) (hc : F.card ≤ k+1) (hK : 1 ≤ K) (ht : 0 ≤ t)
    (pairs : ∀ x ∈ F, ∀ y ∈ F, x ≠ y →
      (∑ i ∈ T, if x ∈ A i ∧ y ∈ A i then p i else 0) ≤ 3*t) :
    Real.exp (-(96*K*t*(k:ℝ)^2)) ≤ ∏ i ∈ T, Score.discount (p i) (A i).card := by
  apply discount_uniform (c := 1) hp sub hk (by simpa using hc) (by positivity) pairs
  norm_num
  nlinarith [mul_le_mul_of_nonneg_right hK ht]

/-- A pair list can have three factors per block. On its common line
a pair of factors may require the entire trial bound 2K. -/
theorem discount_pair (hp : ∀ i ∈ T, 0 ≤ p i ∧ p i ≤ 1/2)
    (sub : ∀ i ∈ T, A i ⊆ F)
    (hk : 0 < k) (hc : F.card ≤ 3*k+1) (hK : 4 ≤ K) (ht : 0 ≤ t) (ht' : t ≤ 1)
    (pairs : ∀ x ∈ F, ∀ y ∈ F, x ≠ y →
      (∑ i ∈ T, if x ∈ A i ∧ y ∈ A i then p i else 0) ≤ 3*t + 2*K) :
    Real.exp (-(96*K*(k:ℝ)^2)) ≤ ∏ i ∈ T, Score.discount (p i) (A i).card := by
  apply discount_uniform hp sub hk hc (by linarith) pairs
  norm_num
  linarith

/-- A retirement list uses two factors per block, and every pair
lies on a line with trial bound 5Kt. -/
theorem discount_retirement (hp : ∀ i ∈ T, 0 ≤ p i ∧ p i ≤ 1/2)
    (sub : ∀ i ∈ T, A i ⊆ F)
    (hk : 0 < k) (hc : F.card ≤ 2*k+1) (hK : 1 ≤ K) (ht : 0 ≤ t)
    (pairs : ∀ x ∈ F, ∀ y ∈ F, x ≠ y →
      (∑ i ∈ T, if x ∈ A i ∧ y ∈ A i then p i else 0) ≤ 3*t + 5*K*t) :
    Real.exp (-(96*K*t*(k:ℝ)^2)) ≤ ∏ i ∈ T, Score.discount (p i) (A i).card := by
  apply discount_uniform hp sub hk hc (by positivity) pairs
  norm_num
  nlinarith [mul_le_mul_of_nonneg_right hK ht]

/-- Convert the path bound into the terminal leaf inequality in
Score.penalty_cover. The realized weight w may be zero. -/
theorem discount_leaf {J D w φ : ℝ} (hw : 0 ≤ w) (hd : Real.exp (-J) ≤ D)
    (hφ : D * w ≤ φ) : w ≤ Real.exp J * φ := by
  rw [Real.exp_neg, inv_le_iff_one_le_mul₀' (Real.exp_pos _)] at hd
  calc
    w = 1*w := (one_mul w).symm
    _ ≤ Real.exp J * D * w := mul_le_mul_of_nonneg_right hd hw
    _ ≤ Real.exp J * φ := by
      rw [mul_assoc]
      exact mul_le_mul_of_nonneg_left hφ (Real.exp_pos _).le

end NTL157.Sweep

#print axioms NTL157.Sweep.overlap_bound
#print axioms NTL157.Sweep.ordered_count
#print axioms NTL157.Sweep.discount_uniform
#print axioms NTL157.Sweep.discount_line
#print axioms NTL157.Sweep.discount_pair
#print axioms NTL157.Sweep.discount_retirement
#print axioms NTL157.Sweep.discount_leaf
