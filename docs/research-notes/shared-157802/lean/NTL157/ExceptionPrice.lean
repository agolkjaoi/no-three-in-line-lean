import NTL157.Stride

/-! D4. Prices for the three kinds of divisibility exceptions. A single
telescoping estimate starts at 1 for a zero displacement residue and for
the rescaled multiples of p, and at the ceiling of p/2 for a short tail. -/

set_option autoImplicit false
noncomputable section
namespace NTL157.Exceptional
open Finset

def price (p b : ℕ) : ℝ := (1 + (p:ℝ)^2/b)/(b:ℝ)^2

/-- Use the forward difference starting at the first eligible integer.
There is no separate first term, even at D = 1. -/
theorem square_tail {n D : ℕ} (hD : 0 < D) (Q : ℝ) (hq : 0 ≤ Q)
    (S : Finset ℕ) (hs : ∀ b ∈ S, D ≤ b ∧ b ≤ n) :
    (∑ b ∈ S, Q/(b:ℝ)^2) ≤ 2*Q/D := by
  let f (j : ℕ) := 2*Q/((D:ℝ)+j)
  have hsub : S ⊆ (range n).image (fun j => D+j) := by
    intro b hb
    have := hs b hb
    exact mem_image.mpr ⟨b-D, mem_range.mpr (by omega), by omega⟩
  apply (sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ => by positivity) :
    (∑ b ∈ S, Q/(b:ℝ)^2) ≤ _).trans
  rw [sum_image (by intro _ _ _ _ h; exact Nat.add_left_cancel h)]
  calc
    _ ≤ ∑ j ∈ range n, (f j - f (j+1)) := by
      refine sum_le_sum fun j _ => ?_
      have hl : 1 ≤ (D:ℝ)+j := le_trans
        (by exact_mod_cast (show 1 ≤ D from hD) : (1:ℝ) ≤ D) (le_add_of_nonneg_right (Nat.cast_nonneg _))
      have hpos : 0 < (D:ℝ)+j := zero_lt_one.trans_le hl
      simp only [f,Nat.cast_add,Nat.cast_one,← add_assoc]
      field_simp
      nlinarith only [mul_le_mul_of_nonneg_left hl hq]
    _ ≤ _ := by
      rw [sum_range_sub' f n]
      simpa only [f,Nat.cast_zero,add_zero] using sub_le_self (f 0)
        (show 0 ≤ f n by unfold f; positivity)

private theorem bound {n D : ℕ} (hD : 0 < D) {P Q : ℝ} (hp : 0 ≤ P) (hq : 0 ≤ Q)
    (S : Finset ℕ) (hs : ∀ b ∈ S, D ≤ b ∧ b ≤ n) :
    (∑ b ∈ S, ((b:ℝ)⁻¹/P + Q/(b:ℝ)^2)) ≤ Stride.harm n / P + 2*Q/D := by
  rw [sum_add_distrib]
  apply add_le_add _ (square_tail hD Q hq S hs)
  simp only [div_eq_mul_inv,← sum_mul]
  apply mul_le_mul_of_nonneg_right _ (inv_nonneg.mpr hp)
  have hsub : S ⊆ Icc 1 n := by
    intro b hb
    have := hs b hb
    exact mem_Icc.mpr ⟨by omega, this.2⟩
  exact sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ => by positivity)

variable {p : ℕ}

/-- Every multiple b = jp permits all nonzero numerators. -/
theorem denom (hp : 0 < p) (n : ℕ) :
    (∑ b ∈ Icc 1 n with p ∣ b, (b:ℝ)*price p b) ≤ Stride.harm n / p + 2 := by
  have hp' : 0 < (p:ℝ) := by positivity
  have hsub : (Icc 1 n).filter (fun b => p ∣ b) ⊆ (Icc 1 n).image (fun j => j*p) := by
    intro b hb
    obtain ⟨h₁, h₂⟩ := mem_filter.mp hb
    obtain ⟨hb₁, hb₂⟩ := mem_Icc.mp h₁
    exact mem_image.mpr ⟨b/p, mem_Icc.mpr ⟨Nat.div_pos (Nat.le_of_dvd hb₁ h₂) hp,
      (Nat.div_le_self b p).trans hb₂⟩, Nat.div_mul_cancel h₂⟩
  apply (sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ => by unfold price; positivity) :
    (∑ b ∈ Icc 1 n with p ∣ b, (b:ℝ)*price p b) ≤ _).trans
  rw [sum_image (by intro _ _ _ _ h; exact Nat.eq_of_mul_eq_mul_right hp h)]
  have h := bound (by decide : 0 < 1) hp'.le (by norm_num : (0:ℝ) ≤ 1)
    (Icc 1 n) (fun _ hb => mem_Icc.mp hb)
  rw [Nat.cast_one,mul_one,div_one] at h
  apply le_trans _ h
  refine sum_le_sum fun j hj => le_of_eq ?_
  have hj' : 0 < j := (mem_Icc.mp hj).1
  rw [price,Nat.cast_mul]
  field_simp

/-- A nonzero numerator or gap divisible by p forces p ≤ 2b. -/
theorem tail (hp : 0 < p) (n : ℕ) :
    (∑ b ∈ Icc 1 n with p ≤ 2*b, ((b:ℝ)/p)*price p b) ≤
      Stride.harm n / p + 4 := by
  let D := (p+1)/2
  have hd : 0 < D := by unfold D; omega
  have hp' : 0 < (p:ℝ) := by positivity
  let S := (Icc 1 n).filter (fun b => p ≤ 2*b)
  have hs (b : ℕ) (hb : b ∈ S) : D ≤ b ∧ b ≤ n := by
    obtain ⟨h₁,h₂⟩ := mem_filter.mp hb
    exact ⟨by unfold D; omega, (mem_Icc.mp h₁).2⟩
  have hlo : (p:ℝ) ≤ 2*D := by exact_mod_cast (show p ≤ 2*D by unfold D; omega)
  have hc : 2*(p:ℝ)/D ≤ 4 := (div_le_iff₀ (by positivity : (0:ℝ)<D)).mpr
    (by linarith only [hlo])
  apply le_trans _ ((bound hd hp'.le hp'.le S hs).trans (add_le_add le_rfl hc))
  refine sum_le_sum fun b hb => le_of_eq ?_
  have hb' : 0 < b := hd.trans_le (hs b hb).1
  unfold price
  field_simp

/-- Both displacement coordinates divisible by p give the factor p⁻². -/
theorem vector (hp : 0 < p) (n : ℕ) :
    (∑ b ∈ Icc 1 n, ((b:ℝ)/p^2)*price p b) ≤ Stride.harm n / p + 2 := by
  have hp' : (1:ℝ) ≤ p := by exact_mod_cast (show 1 ≤ p from hp)
  have h := bound (by decide : 0 < 1) (by positivity : (0:ℝ) ≤ p^2)
    (by norm_num : (0:ℝ) ≤ 1) (Icc 1 n) (fun _ hb => mem_Icc.mp hb)
  rw [Nat.cast_one,mul_one,div_one] at h
  have hh : 0 ≤ Stride.harm n := sum_nonneg fun _ _ => by positivity
  have hc : Stride.harm n / p^2 ≤ Stride.harm n / p :=
    div_le_div_of_nonneg_left hh (by positivity) (by rw [sq]; exact le_mul_of_one_le_right (by positivity) hp')
  apply le_trans _ (h.trans (add_le_add hc le_rfl))
  refine sum_le_sum fun b hb => le_of_eq ?_
  have hb' : 0 < b := (mem_Icc.mp hb).1
  unfold price
  field_simp

end NTL157.Exceptional

#print axioms NTL157.Exceptional.square_tail
#print axioms NTL157.Exceptional.denom
#print axioms NTL157.Exceptional.tail
#print axioms NTL157.Exceptional.vector
