import NTL157.AngleBase

/-! The unrestricted numerator count costs at most one extra point per
denominator. The reciprocal powers are bounded by finite telescoping. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Finset

def intervalTerm (a b : ℝ) (k : Index) : ℝ :=
  (if a ≤ slope k ∧ slope k ≤ b then 1 else 0) / (k.1:ℝ)^2

def square (D : ℕ) : Finset Index := Icc 1 D ×ˢ Icc 1 D

private theorem count_row {m : ℕ} {a b : ℝ} (S : Finset ℕ)
    (hm : 0 < (m:ℝ)) (hab : a ≤ b) (hs : ∀ j ∈ S, a ≤ slope (m,j) ∧ slope (m,j) ≤ b) :
    (S.card:ℝ) ≤ (b-a)*m + 1 := by
  rcases S.eq_empty_or_nonempty with h|hne
  · rw [h,card_empty,Nat.cast_zero]
    exact add_nonneg (mul_nonneg (sub_nonneg.mpr hab) hm.le) zero_le_one
  obtain ⟨x,hx,hlo⟩ := exists_min_image S id hne
  obtain ⟨y,hy,hhi⟩ := exists_max_image S id hne
  have hc : S.card ≤ (Icc x y).card := card_le_card fun j hj =>
    mem_Icc.mpr ⟨hlo j hj,hhi j hj⟩
  rw [Nat.card_Icc] at hc
  have hxy : x ≤ y := hlo y hy
  have hh : (S.card:ℝ) + x ≤ (y:ℝ) + 1 := by
    exact_mod_cast (show S.card + x ≤ y + 1 by omega)
  have h₁ : a*m ≤ (x:ℝ) := (le_div_iff₀ hm).mp (hs x hx).1
  have h₂ : (y:ℝ) ≤ b*m := (div_le_iff₀ hm).mp (hs y hy).2
  linarith only [hh,h₁,h₂]

private theorem sum_row {m : ℕ} {a b : ℝ} (S : Finset ℕ)
    (hm : 0 < (m:ℝ)) (hab : a ≤ b) :
    ∑ j ∈ S, intervalTerm a b (m,j) ≤ (b-a)/m + 1/(m:ℝ)^2 := by
  let T := S.filter fun j => a ≤ slope (m,j) ∧ slope (m,j) ≤ b
  have hc := count_row T hm hab (fun _ hj => (mem_filter.mp hj).2)
  calc
    _ = (T.card:ℝ)/(m:ℝ)^2 := by
      simp only [intervalTerm, div_eq_mul_inv, ← sum_mul]
      rw [← sum_filter, sum_const, nsmul_eq_mul, mul_one]
    _ ≤ ((b-a)*m + 1)/(m:ℝ)^2 := div_le_div_of_nonneg_right hc (sq_nonneg _)
    _ = _ := by field_simp

private theorem harmonic_step {x : ℝ} (hx : 0 < x) :
    1/(x+1) ≤ Real.log (x+1) - Real.log x := by
  have h := Real.log_le_sub_one_of_pos (by positivity : 0 < x/(x+1))
  rw [Real.log_div hx.ne' (by positivity)] at h
  have he : x/(x+1) + 1/(x+1) = 1 := by rw [← add_div, div_self (by positivity)]
  linarith only [h,he]

private theorem harmonic_pair {D : ℕ} (hD : 1 ≤ D) {w : ℝ} (hw : 0 ≤ w) :
    ∑ m ∈ Icc 1 D, (w/m + 1/(m:ℝ)^2) ≤ w*(1 + Real.log D) + 2 - 1/(D:ℝ) := by
  induction D, hD using Nat.le_induction with
  | base => simp; linarith
  | succ D hD ih =>
    have hx : 0 < (D:ℝ) := by positivity
    have hs : 1/((D:ℝ)+1)^2 ≤ 1/(D:ℝ) - 1/((D:ℝ)+1) := by
      field_simp
      linarith
    have ht := mul_le_mul_of_nonneg_left (harmonic_step hx) hw
    have he : Icc 1 (D+1) = insert (D+1) (Icc 1 D) := by
      ext m
      simp only [mem_insert, mem_Icc]
      omega
    rw [he, sum_insert (by simp), Nat.cast_add, Nat.cast_one]
    rw [← mul_one_div w]
    linarith only [ih,ht,hs]

theorem square_estimate {D : ℕ} {a b : ℝ} (hD : 1 ≤ D) (hab : a ≤ b) :
    ∑ k ∈ square D, intervalTerm a b k ≤ (b-a)*(1+Real.log D)+2 := by
  rw [square, sum_product]
  refine le_trans (sum_le_sum fun m hm => sum_row (Icc 1 D) ?_ hab) ?_
  · exact Nat.cast_pos.mpr (mem_Icc.mp hm).1
  · exact (harmonic_pair hD (sub_nonneg.mpr hab)).trans (sub_le_self _ (by positivity))

end NTL157.Angle

#print axioms NTL157.Angle.square_estimate
