import NTL157.LineBalance

/-!
# Part E. Omitted-line budgets and total trial probabilities

S accumulates the omitted-line terms p/F with the pre-trial product F.
P is the sum of the trial probabilities p on the same line. One extra
increment past the alarm threshold is allowed, including on a terminal
second success. The bounds also apply after the line freezes, since it
then makes no further updates.
-/
set_option autoImplicit false
noncomputable section

namespace NTL157.Sweep

def lineThreshold (ε t A : ℝ) := (1+ε/8)*A+2*t
def lineLimit (ε t A : ℝ) := (1+ε/8)*A+3*t

structure LineParams (heavy : Bool) (ε t A : ℝ) : Prop where
  pos : 0 < ε
  small : ε ≤ 1
  nonneg : 0 ≤ t
  fit : t ≤ ε/16
  mass : 0 ≤ A
  capacity : A ≤ 2-ε
  light : heavy = false → A ≤ 1/4

structure LineLedger (heavy : Bool) (hits : ℕ) (F S P ε t A : ℝ) : Prop where
  balance : Balance heavy hits F S
  sum_nonneg : 0 ≤ S
  sum_le : S ≤ lineLimit ε t A
  paid : P ≤ (4/ε)*S

variable {heavy : Bool} {hits : ℕ} {F S P ε t A p : ℝ}

namespace LineParams

theorem of_mass (he : 0 < ε) (he1 : ε ≤ 1) (ht : 0 ≤ t) (ht1 : t ≤ ε/16)
    (hA : 0 ≤ A) (hA1 : A ≤ 2-ε) : LineParams (decide (1/4 < A)) ε t A := by
  exact ⟨he,he1,ht,ht1,hA,hA1,fun h => le_of_not_gt (of_decide_eq_false h)⟩

theorem full (a : LineParams heavy ε t A) : lineLimit ε t A ≤ 2-ε/2 := by
  have h2 : A ≤ 2 := by linarith only [a.capacity,a.pos]
  unfold lineLimit
  linarith only [a.capacity,a.pos,a.fit,mul_le_mul_of_nonneg_left h2 a.pos.le]

theorem half (a : LineParams heavy ε t A) (hl : heavy = false) :
    lineLimit ε t A ≤ 1/2 := by
  have h := a.light hl
  unfold lineLimit
  linarith only [a.fit,a.small,h,mul_le_mul_of_nonneg_left h a.pos.le]

theorem short (a : LineParams heavy ε t A) (hA : A ≤ t) :
    lineLimit ε t A ≤ 5*t := by
  unfold lineLimit
  linarith only [hA,a.nonneg,mul_le_mul_of_nonneg_right a.small a.mass]

theorem K_nonneg (a : LineParams heavy ε t A) : 0 ≤ 4/ε :=
  div_nonneg (by norm_num) a.pos.le

end LineParams

namespace LineLedger

theorem init (a : LineParams heavy ε t A) : LineLedger heavy 0 1 0 0 ε t A := by
  refine ⟨Balance.init heavy,le_rfl,?_,by rw [mul_zero]⟩
  unfold lineLimit
  exact add_nonneg (mul_nonneg (by linarith only [a.pos]) a.mass)
    (mul_nonneg (by norm_num) a.nonneg)

variable (h : LineLedger heavy hits F S P ε t A) (a : LineParams heavy ε t A)

include h a

theorem bounds (hh : hits ≤ 1) : 1/2 ≤ F ∧ F ≤ 4/ε :=
  h.balance.bounds hh a.pos a.small h.sum_nonneg (h.sum_le.trans a.full)
    (fun hl => h.sum_le.trans (a.half hl))

theorem saturated (hh : hits = 2) : F = 0 := by
  have eq := h.balance.2
  subst hits
  cases heavy
  · simpa using eq
  · have hs : 0 < 2-S := by linarith only [a.pos,h.sum_le,a.full]
    have he : F*(2-S) = 0 := by simpa using eq
    exact (mul_eq_zero.mp he).resolve_right hs.ne'

theorem increment (hh : hits ≤ 1) (hp : 0 ≤ p) :
    0 ≤ p/F ∧ p/F ≤ 2*p ∧ p ≤ (4/ε)*(p/F) := by
  obtain ⟨lo,hi⟩ := h.bounds a hh
  have hF : 0 < F := by linarith only [lo]
  have hd := div_nonneg hp hF.le
  refine ⟨hd, (div_le_iff₀ hF).mpr ?_, ?_⟩
  · linarith only [mul_le_mul_of_nonneg_left lo hp]
  · calc
      _ = F*(p/F) := by field_simp
      _ ≤ _ := mul_le_mul_of_nonneg_right hi hd

theorem step (hh : hits ≤ 1) (hS : S ≤ lineThreshold ε t A)
    (hp : 0 ≤ p) (hp1 : p < 1) (hcost : 2*p ≤ t) (X : Bool) :
    LineLedger heavy (hits + if X then 1 else 0)
      (F * Score.factor p (coeff heavy hits) (if X then 1 else 0))
      (S+p/F) (P+p) ε t A := by
  obtain ⟨hn,hi,hp'⟩ := h.increment a hh hp
  refine ⟨h.balance.step hh (h.bounds a hh).1 h.sum_nonneg hp hp1 X,
    add_nonneg h.sum_nonneg hn,?_,?_⟩
  · unfold lineThreshold at hS
    unfold lineLimit
    linarith only [hS,hi,hcost]
  · rw [mul_add]
    exact add_le_add h.paid hp'

theorem total : P ≤ 2*(4/ε) := by
  rw [mul_comm]
  exact h.paid.trans (mul_le_mul_of_nonneg_left
    ((h.sum_le.trans a.full).trans (by linarith only [a.pos])) a.K_nonneg)

theorem short (hA : A ≤ t) : P ≤ 5*(4/ε)*t := by
  rw [show 5*(4/ε)*t = (4/ε)*(5*t) by ring]
  exact h.paid.trans (mul_le_mul_of_nonneg_left (h.sum_le.trans (a.short hA)) a.K_nonneg)

end LineLedger
end NTL157.Sweep

#print axioms NTL157.Sweep.LineParams.of_mass
#print axioms NTL157.Sweep.LineLedger.init
#print axioms NTL157.Sweep.LineLedger.bounds
#print axioms NTL157.Sweep.LineLedger.saturated
#print axioms NTL157.Sweep.LineLedger.increment
#print axioms NTL157.Sweep.LineLedger.step
#print axioms NTL157.Sweep.LineLedger.total
#print axioms NTL157.Sweep.LineLedger.short
