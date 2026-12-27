import NTL157.RangeCut

/-! D5. Scalar estimates for a partition into runs. The extra unit
in the run length absorbs the floor. Two logarithmic factors absorb
the rounding of the first cutoff. -/
set_option autoImplicit false
namespace NTL157.GridLine.Design

theorem run_scale {B L D E : ℕ} {η : ℝ} (hb : B < L) (hd : 0 < D) (hs : η ≤ 1)
    (he : 0 < E) (hr : 64*(E:ℝ)*D ≤ η*((B:ℝ)+1)) :
    E ≤ L ∧ 64*(E:ℝ) ≤ η*↑(L/D+1 : ℕ) := by
  have hη : 0 < η := pos_of_mul_pos_left (lt_of_lt_of_le (by positivity) hr) (by positivity)
  have hb' : (B:ℝ)+1 ≤ L := by exact_mod_cast (show B+1 ≤ L from hb)
  have h := hr.trans (mul_le_mul_of_nonneg_left hb' hη.le)
  constructor
  · have hd' : (1:ℝ) ≤ D := by exact_mod_cast (show 1 ≤ D from hd)
    have h₁ := mul_le_mul_of_nonneg_right hs (Nat.cast_nonneg L : (0:ℝ) ≤ L)
    have h₂ := mul_le_mul_of_nonneg_left hd' (show (0:ℝ) ≤ 64*E by positivity)
    exact Nat.cast_le.mp (show (E:ℝ) ≤ L by linarith only [h,h₁,h₂,Nat.cast_nonneg E (α := ℝ)])
  · have hu : L ≤ (L/D+1)*D := by
      rw [add_mul,one_mul,mul_comm (L/D)]
      have := Nat.mod_add_div L D
      have := Nat.mod_lt L hd
      omega
    apply le_of_mul_le_mul_right _ (by positivity : (0:ℝ) < D)
    rw [mul_assoc η]
    exact h.trans (mul_le_mul_of_nonneg_left (by exact_mod_cast hu) hη.le)

theorem run_cuts {L J B : ℕ} {t : ℝ} (hl : (10:ℝ)^100 ≤ Real.log L)
    (hj : t < (J+1:ℝ)*(Real.log L)^32) (hb : (B:ℝ) ≤ t*(Real.log L)^32)
    (hJ : 8 ≤ J) : (B:ℝ) ≤ J*(Real.log L)^66 := by
  have h₂ : (2:ℝ) ≤ (Real.log L)^2 := by
    have h : (2:ℝ) ≤ Real.log L := le_trans (by norm_num) hl
    exact (show (2:ℝ) ≤ 2^2 by norm_num).trans (pow_le_pow_left₀ (by norm_num) h 2)
  have h₁ : (J:ℝ)+1 ≤ J*2 := by exact_mod_cast (show J+1 ≤ J*2 by omega)
  calc
    _ ≤ ((J:ℝ)+1)*(Real.log L)^32*(Real.log L)^32 :=
      hb.trans (mul_le_mul_of_nonneg_right hj.le (by positivity))
    _ = ((J:ℝ)+1)*(Real.log L)^64 := by ring
    _ ≤ (J*(Real.log L)^2)*(Real.log L)^64 :=
      mul_le_mul_of_nonneg_right (h₁.trans (mul_le_mul_of_nonneg_left h₂ (by positivity)))
        (by positivity)
    _ = _ := by ring

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.run_scale
#print axioms NTL157.GridLine.Design.run_cuts
