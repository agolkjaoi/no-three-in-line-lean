import NTL157.LabelTarget

/-! The middle and thin ranges can be charged by original weight.
The scalar estimate includes coefficients with negative sign. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable (d : l.Phase F) {j : Tag a.q}

variable (b : Short.Batch) (s : Shift.Batch)

def term (x : Grid n) (k : Code) (z : ℤ) (θ : ZMod M) : ℝ :=
  a.pairWeight x k * l.kernel x b (a.tag x k) z θ

theorem term_nn (x : Grid n) (k : Code) (z : ℤ) (θ : ZMod M) :
    0 ≤ l.term b x k z θ := mul_nonneg (a.pairWeight_nn _ _) (l.kernel_nn _ _ _ _ _)

theorem on_of_wide (hc : ∀ r, 1 ≤ l.c r ∧ l.c r ≤ 9) (hk : k ∈ a.codes x)
    (hw : 8 < k.1) (h : ¬l.Skip x b (a.tag x k)) : l.On x (a.tag x k) := by
  by_cases he : l.c (a.layout.role (first x k)) = l.c (a.layout.role (last x k))
  · exact of_not_not fun hn => h (.inr ⟨he,hn⟩)
  left
  have hn := l.frequency_ne (x := x) (k := k) hc he hk hw
  intro hd
  have hz := (ZMod.intCast_zmod_eq_zero_iff_dvd _ _).mpr hd
  apply hn
  simpa only [Short.Triple.freq,phases,tag,Int.cast_sub,Int.cast_mul,Int.cast_natCast,
    frequency] using hz

theorem main_average (hj : j ∈ a.tags x (a.codes x)) (ha : l.On x j) :
    (∑ z ∈ Cyclic.ticks (a.site x).radius, ∑ θ, l.mainKernel x j z θ) ≤
      11 * (2*((a.site x).radius:ℝ)*M) := by
  have hp := a.tag_primitive (Subset.refl _) hj
  have hr : 0 < a.leftTicks j := Nat.mul_pos (by have := hp.pos; omega)
    (Nat.mul_pos (Nat.mul_pos (by decide) (a.layout.pos _)) (a.layout.ticks _))
  have hs : 0 < a.rightTicks j := Nat.mul_pos (Int.natAbs_pos.mpr hp.index)
    (Nat.mul_pos (Nat.mul_pos (by decide) (a.layout.pos _)) (a.layout.ticks _))
  have hh := Partner.joint_mean (by decide : 0 < 2001) (a.site x).positive hr hs
    (left_div a j) ha ((M:ℤ)*(l.phases x j).offset j.1 j.2.1)
  simp_rw [l.phase_arg] at hh
  exact hh

theorem term_average (hc : ∀ r, 1 ≤ l.c r ∧ l.c r ≤ 9) (hk : k ∈ a.codes x)
    (hw : 8 < k.1 ∨ l.Covered x b (a.tag x k)) :
    (∑ z ∈ Cyclic.ticks (a.site x).radius, ∑ θ, l.term b x k z θ) ≤
      a.pairWeight x k * (11 * (2*((a.site x).radius:ℝ)*M)) := by
  unfold term
  simp only [← mul_sum]
  apply mul_le_mul_of_nonneg_left _ (a.pairWeight_nn _ _)
  by_cases h : l.Skip x b (a.tag x k)
  · simp only [kernel,if_pos h,sum_const_zero]
    positivity
  · have ha := l.on_of_wide b hc hk (hw.resolve_right fun he => h (.inl he)) h
    simp only [kernel,if_neg h]
    exact l.main_average (mem_image_of_mem _ hk) ha

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.term_nn
#print axioms NTL157.GridLine.Design.Labels.on_of_wide
#print axioms NTL157.GridLine.Design.Labels.main_average
#print axioms NTL157.GridLine.Design.Labels.term_average
