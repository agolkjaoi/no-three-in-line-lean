import NTL157.Kernel

/-! Part D5. Buffer each translated coefficient by twice the maximum
index shift. The larger window can then absorb the entire phase error,
while the two radii grow by a controlled factor. -/
set_option autoImplicit false
namespace NTL157.Shift

private theorem buffer {E H : ℕ} {x u : ℤ} (a : ℕ)
    (hh : 0 < H) (hx : H ≤ x.natAbs) (hu : u.natAbs ≤ E) :
    x.natAbs*a + E*a ≤ ((x+u).natAbs+2*E)*a ∧
    ((((x+u).natAbs+2*E)*a:ℕ):ℝ) ≤ (1+3*(E:ℝ)/H)*(↑(x.natAbs*a:ℕ):ℝ) := by
  constructor
  · rw [← Nat.add_mul]
    exact Nat.mul_le_mul_right _ (by omega)
  · have hb : ((x+u).natAbs:ℝ) + 2*E ≤ x.natAbs + 3*(E:ℝ) := by
      exact_mod_cast (show (x+u).natAbs + 2*E ≤ x.natAbs + 3*E by omega)
    have hh' : (0:ℝ) < H := by positivity
    have he : 3*(E:ℝ) ≤ 3*(E:ℝ)/H * x.natAbs := by
      rw [div_mul_eq_mul_div, le_div_iff₀ hh']
      exact mul_le_mul_of_nonneg_left (Nat.cast_le.mpr hx) (by positivity)
    simp only [Nat.cast_mul, Nat.cast_add, Nat.cast_ofNat]
    rw [← mul_assoc, add_mul (1:ℝ), one_mul]
    exact mul_le_mul_of_nonneg_right (hb.trans (add_le_add le_rfl he)) (by positivity)

theorem compare_window {N a b E H : ℕ} {x y u v w w' c : ℤ}
    (ha : 0 < a) (hb : 0 < b) (hh : 0 < H)
    (hx : H ≤ x.natAbs) (hy : H ≤ y.natAbs) (hu : u.natAbs ≤ E) (hv : v.natAbs ≤ E)
    (hc : c.natAbs ≤ E * max a b) (hw : (N:ℤ) ∣ w+c-w') :
    Kernel.D N (x.natAbs*a) (y.natAbs*b) w ≤ (1+3*(E:ℝ)/H)^2 *
      Kernel.D N (((x+u).natAbs+2*E)*a) (((y+v).natAbs+2*E)*b) w' := by
  obtain ⟨hx₁,hx₂⟩ := buffer a hh hx hu
  obtain ⟨hy₁,hy₂⟩ := buffer b hh hy hv
  have hr := Nat.mul_pos (lt_of_lt_of_le hh hx) ha
  have hs := Nat.mul_pos (lt_of_lt_of_le hh hy) hb
  obtain ⟨i,j,hi,hj,he⟩ : ∃ i j : ℤ, i.natAbs ≤ E*a ∧ j.natAbs ≤ E*b ∧
      (N:ℤ) ∣ w+i-j-w' := by
    rcases le_total b a with h|h
    · rw [max_eq_left h] at hc
      exact ⟨c,0,hc,by simp,by simpa using hw⟩
    · rw [max_eq_right h] at hc
      exact ⟨0,-c,by simp,by simpa using hc,by simpa using hw⟩
  apply le_trans (Kernel.enlarge ((Nat.add_le_add_left hi _).trans hx₁)
    ((Nat.add_le_add_left hj _).trans hy₁) he hr hs)
  apply mul_le_mul_of_nonneg_right _ (by unfold Kernel.D; positivity)
  apply (div_le_iff₀ (by positivity)).mpr
  rw [pow_two, mul_mul_mul_comm]
  exact mul_le_mul hx₂ hy₂ (by positivity) (by positivity)

end NTL157.Shift

#print axioms NTL157.Shift.compare_window
