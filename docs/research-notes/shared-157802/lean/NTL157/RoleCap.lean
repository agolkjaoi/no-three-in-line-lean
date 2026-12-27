import NTL157.LowLayout

/-!
# Deterministic role and pivot bounds

The gain of a site is exactly half its role's inverse tick width.
Rounding the role threshold up costs at most a factor of two.
The pivot itself is bounded directly for every sample.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.LowRole.Layout

open Finset

variable {J E : Type} {M n L q : ℕ} [Fact M.Prime] {C R W U : ℝ}
    {site : J → Plane.Site L E (ZMod M)} {ℓ : ZMod M →+ ZMod L}

section Width

variable (a : Layout site ℓ n q C R)

/-- Inverse of the normalized half-width of role r. -/
def P (r : Fin q) : ℝ := (M : ℝ)/a.k r

theorem P_pos (r : Fin q) : 0 < a.P r := by
  have hM : 0 < M := (Fact.out : M.Prime).pos
  have hk := a.ticks r
  unfold P
  positivity

/-- Maximum compensated weight allotted to one site of role r. -/
def allow (r : Fin q) : ℝ := C*a.P r/(2*n)

theorem allow_nonneg (hc : 0 < C) (r : Fin q) : 0 ≤ a.allow r :=
  div_nonneg (mul_nonneg hc.le (a.P_pos r).le) (by positivity)

theorem gain (j : J) : (site j).gain = a.P (a.role j) / 2 := by
  have hB := a.base
  have hp := a.pos (a.role j)
  rw [Plane.Site.gain, a.per, a.rad, P]
  push_cast
  field_simp

theorem site_allow (j : J) : (site j).b * (site j).gain ≤ a.allow (a.role j) := by
  rw [a.gain, allow]
  calc
    _ ≤ C/n * (a.P (a.role j)/2) :=
      mul_le_mul_of_nonneg_right (a.weight j) (div_nonneg (a.P_pos _).le (by norm_num))
    _ = _ := by ring

end Width

variable (a : Layout site ℓ n q C (W*U^112))

/-- Number of marks for this role, with the same rounding as the alarm. -/
def m (r : Fin q) : ℕ := Four.marks n U (a.P r)

theorem fit (hU : 0 < U) (size : U^128 = (n:ℝ)) (hw : W ≤ U^15) (r : Fin q) :
    U*a.P r ≤ n := by
  calc
    _ ≤ U*(W*U^112) := mul_le_mul_of_nonneg_left (a.width r) hU.le
    _ ≤ U*(U^15*U^112) := mul_le_mul_of_nonneg_left
      (mul_le_mul_of_nonneg_right hw (by positivity)) hU.le
    _ = _ := by rw [← size]; ring

/-- Total role allowance when each role contributes at most four times
its rounded threshold. -/
theorem sum_allow (hU : 0 < U) (hc : 0 < C) (size : U^128 = (n:ℝ)) (hw : W ≤ U^15) :
    (∑ r, ((4*a.m r : ℕ):ℝ)*a.allow r) ≤ 4*q*C/U := by
  calc
    _ ≤ ∑ _ : Fin q, 8*(C/2)/U := by
      refine sum_le_sum fun r _ => ?_
      apply Four.ceiling_cap hU (a.P_pos r) (a.fit hU size hw r) (by positivity)
      unfold allow
      exact le_of_eq (by ring)
    _ = _ := by rw [sum_const, nsmul_eq_mul, card_univ, Fintype.card_fin]; ring

/-- The stronger product cutoff pays for the single pivot separately. -/
theorem allow_le (hU : 0 < U) (hc : 0 < C) (size : U^128 = (n:ℝ))
    (hcw : C*W ≤ U^15) (r : Fin q) : a.allow r ≤ 1/(2*U) := by
  have h : C*a.P r ≤ U^127 := by
    calc
      _ ≤ C*(W*U^112) := mul_le_mul_of_nonneg_left (a.width r) hc.le
      _ = C*W*U^112 := (mul_assoc _ _ _).symm
      _ ≤ U^15*U^112 := mul_le_mul_of_nonneg_right hcw (by positivity)
      _ = _ := by ring
  unfold allow
  apply (div_le_div_of_nonneg_right h (by positivity : 0 ≤ 2*(n:ℝ))).trans_eq
  rw [← size]
  field_simp

variable [NeZero L]

include a in
theorem pivot (hU : 0 < U) (hc : 0 < C) (size : U^128 = (n:ℝ))
    (hcw : C*W ≤ U^15) (j : J) (o : Plane.Draw L E (ZMod M)) :
    (site j).mass ℓ o - (site j).b ≤ 1/(2*U) := by
  apply (sub_le_self _ (site j).nonneg).trans
  rw [Plane.Site.raw_formula]
  split
  · exact (a.site_allow j).trans (a.allow_le hU hc size hcw _)
  · positivity

#print axioms allow_nonneg
#print axioms site_allow
#print axioms sum_allow
#print axioms pivot

end NTL157.LowRole.Layout
