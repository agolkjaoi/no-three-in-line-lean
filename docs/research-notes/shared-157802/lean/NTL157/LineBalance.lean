import NTL157.Score
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum

/-!
# Part E. Product balance on one line

A line starts with product one and an empty sum of omitted-line weights.
A heavy line uses the full capacity identity. A light line uses only the
tail after its first success. These invariants allow the second success
to set the product to zero, after which no future site on this line is live.
-/
set_option autoImplicit false
noncomputable section

namespace NTL157.Sweep

def coeff (heavy : Bool) (hits : ℕ) : ℝ :=
  if 0 < hits then 1 else if heavy then 1/2 else 0

theorem coeff_bounds (heavy : Bool) (hits : ℕ) :
    0 ≤ coeff heavy hits ∧ coeff heavy hits ≤ 1 := by
  unfold coeff
  split_ifs <;> norm_num

/-- In the light case we need only the part of the omitted-line sum
accumulated after the first hit. Bounding it by the total gives the
one-sided inequality below. -/
def Balance (heavy : Bool) (hits : ℕ) (F S : ℝ) : Prop :=
  0 ≤ F ∧ if heavy then F*(2-S) = 2-(hits:ℝ)
  else if hits = 0 then F = 1
  else if hits = 1 then 1 ≤ F ∧ F*(1-S) ≤ 1 else F = 0

namespace Balance

variable {heavy : Bool} {hits : ℕ} {F S p ε : ℝ}

theorem init (heavy : Bool) : Balance heavy 0 1 0 := by
  cases heavy <;> norm_num [Balance]

private theorem move (hF : 0 < F) (p r d : ℝ) :
    F*r*(d-(S+p/F)) = (F*(d-S)-p)*r := by
  field_simp
  ring

private theorem heavy_step (h : F*(2-S) = 2-(hits:ℝ)) (hh : hits ≤ 1)
    (hF : 0 < F) (hp : 0 ≤ p) (hp1 : p < 1) (X : Bool) :
    F * Score.factor p (coeff true hits) (if X then 1 else 0) * (2-(S+p/F)) =
      2 - ((hits + if X then 1 else 0 : ℕ):ℝ) := by
  have hd := Score.denom_pos hp hp1 (coeff_bounds true hits).2
  rw [move hF, h, Score.factor, ← mul_div_assoc, div_eq_iff hd.ne']
  rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hh with rfl | rfl <;>
    cases X <;> norm_num [coeff] <;> ring

private theorem light_miss (hF : 0 < F) (hp : 0 ≤ p) (hp1 : p < 1)
    (h : 1 ≤ F ∧ F*(1-S) ≤ 1) :
    1 ≤ F*(1/(1-p)) ∧ F*(1/(1-p))*(1-(S+p/F)) ≤ 1 := by
  have hd : 0 < 1-p := sub_pos.mpr hp1
  constructor
  · rw [← mul_div_assoc, le_div_iff₀ hd]
    linarith only [h.1,hp]
  · rw [move hF, ← mul_div_assoc, div_le_iff₀ hd]
    linarith only [h.2]

theorem step (h : Balance heavy hits F S) (hh : hits ≤ 1)
    (hF : 1/2 ≤ F) (hs : 0 ≤ S) (hp : 0 ≤ p) (hp1 : p < 1) (X : Bool) :
    Balance heavy (hits + if X then 1 else 0)
      (F * Score.factor p (coeff heavy hits) (if X then 1 else 0)) (S+p/F) := by
  have pos : 0 < F := by linarith only [hF]
  refine ⟨mul_nonneg h.1 (Score.factor_nonneg hp hp1 (coeff_bounds _ _).2
    (by split <;> norm_num) (by split <;> norm_num)), ?_⟩
  have eq := h.2
  cases heavy
  · rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hh with rfl | rfl
    · have he : F = 1 := by simpa using eq
      subst F
      cases X <;> norm_num [coeff, Score.factor]
      linarith only [hs,hp]
    · have he : 1 ≤ F ∧ F*(1-S) ≤ 1 := by simpa using eq
      cases X
      · simpa [coeff, Score.factor] using light_miss pos hp hp1 he
      · norm_num [coeff, Score.factor]
  · exact heavy_step (by simpa using eq) hh pos hp hp1 X

theorem bounds (h : Balance heavy hits F S) (hh : hits ≤ 1)
    (he : 0 < ε) (he1 : ε ≤ 1) (hs : 0 ≤ S)
    (hS : S ≤ 2-ε/2) (hl : heavy = false → S ≤ 1/2) :
    1/2 ≤ F ∧ F ≤ 4/ε := by
  rw [le_div_iff₀ he]
  have eq := h.2
  have ge := h.1
  cases heavy
  · have l := hl rfl
    rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hh with rfl | rfl
    · have h0 : F = 1 := by simpa using eq
      subst F
      constructor <;> linarith only [he1]
    · have h1 : 1 ≤ F ∧ F*(1-S) ≤ 1 := by simpa using eq
      have h2 := mul_le_mul_of_nonneg_left l ge
      refine ⟨by linarith only [h1.1],?_⟩
      linarith only [h2,h1.2,mul_le_mul_of_nonneg_left he1 ge]
  · have h0 : F*(2-S) = 2-(hits:ℝ) := by simpa using eq
    have hn : (hits:ℝ) ≤ 1 := by exact_mod_cast hh
    constructor
    · linarith only [h0,hn,mul_nonneg ge hs]
    · linarith only [h0,Nat.cast_nonneg (α := ℝ) hits,mul_le_mul_of_nonneg_left hS ge]

end Balance
end NTL157.Sweep

#print axioms NTL157.Sweep.coeff_bounds
#print axioms NTL157.Sweep.Balance.init
#print axioms NTL157.Sweep.Balance.step
#print axioms NTL157.Sweep.Balance.bounds
