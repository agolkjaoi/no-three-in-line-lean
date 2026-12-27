import NTL157.Stride

/-! A denominator interval costs one harmonic unit per doubling.
The lower cutoff is strictly positive, the upper cutoff may be smaller. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Middle
open Finset
open scoped Classical

variable {J : ℕ}

theorem dyadic (hJ : 0 < J) (k : ℕ) :
    ∑ b ∈ Ioc J (2^k*J), (b:ℝ)⁻¹ ≤ (k:ℝ) := by
  induction k with
  | zero => simp
  | succ k ih =>
    let m := 2^k*J
    have hm : J ≤ m := Nat.le_mul_of_pos_left _ (by positivity)
    have hr : (0:ℝ) < m := Nat.cast_pos.mpr (hJ.trans_le hm)
    have hsub : Ioc J m ⊆ Ioc J (2*m) := Ioc_subset_Ioc le_rfl (by omega)
    have hcard : (Ioc J (2*m) \ Ioc J m).card = m := by
      rw [card_sdiff_of_subset hsub, Nat.card_Ioc,Nat.card_Ioc]
      omega
    rw [pow_succ',mul_assoc,Nat.cast_succ,← sum_sdiff hsub,add_comm]
    apply add_le_add ih
    calc
      _ ≤ ∑ _ ∈ Ioc J (2*m) \ Ioc J m, (m:ℝ)⁻¹ := by
        refine sum_le_sum fun b hb => ?_
        simp only [mem_sdiff,mem_Ioc] at hb
        have hmb : (m:ℝ) ≤ b := Nat.cast_le.mpr (by omega)
        simpa only [one_div] using one_div_le_one_div_of_le hr hmb
      _ = 1 := by rw [sum_const,nsmul_eq_mul,hcard,mul_inv_cancel₀ hr.ne']

theorem harmonic (hJ : 0 < J) (B : ℕ) :
    ∑ b ∈ Ioc J B, (b:ℝ)⁻¹ ≤ (Nat.log 2 (B/J):ℝ) + 1 := by
  have h : B < 2^(Nat.log 2 (B/J)+1)*J :=
    (Nat.div_lt_iff_lt_mul hJ).mp (Nat.lt_pow_succ_log_self (by decide) _)
  have hs : Ioc J B ⊆ Ioc J (2^(Nat.log 2 (B/J)+1)*J) :=
    Ioc_subset_Ioc le_rfl h.le
  rw [← Nat.cast_succ]
  exact (sum_le_sum_of_subset_of_nonneg hs (fun _ _ _ => by positivity)).trans
    (dyadic hJ _)

end NTL157.Middle

#print axioms NTL157.Middle.dyadic
#print axioms NTL157.Middle.harmonic
