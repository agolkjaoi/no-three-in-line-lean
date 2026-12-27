import NTL157.Phase
import NTL157.Cyclic

/-!
# Part D5. Shifts for a common label

Outside the central pivot ticks a single signed multiple of the tick
suffices. Integer division places the remainder in the target window
for every shift, with no averaging over the phase or the shift.
-/
set_option autoImplicit false
namespace NTL157.Phase
open Finset
open scoped Classical
variable {M B Q A r V T : ℕ} [NeZero M]

/-- When twice the radius spans the period, no change is needed. -/
theorem allows_wide (A B Q : ℕ) (X Y : ℤ) (hr : M ≤ 2*r) (j : ZMod M) :
    allows A B Q X Y ((B:ℤ)*r) j := by
  refine ⟨0,0,0,dvd_zero _,dvd_zero _,?_,?_,?_⟩
  · rw [abs_zero]
    exact mul_nonneg (by omega) (by omega)
  · rw [abs_zero]
    exact mul_nonneg (by omega) (by omega)
  · simp only [zero_mul, sub_zero, zero_add, mul_zero]
    rw [abs_of_nonneg (mul_nonneg (by omega) (by omega))]
    have hj : (j.val:ℤ) ≤ 2 * r := by have := j.val_lt; omega
    linarith only [mul_le_mul_of_nonneg_left hj (show (0:ℤ) ≤ B by omega)]

/-- Use the signed quotient of the shift by Q times the absolute pivot
tick. The residual displacement is the nonnegative remainder. -/
theorem allows_same (hB : 0 < B) (hQ : 0 < Q)
    (reach : B*M ≤ Q*A*T) (step : Q*V ≤ 2*B*r)
    {z : ℤ} (hz : z ∈ Cyclic.ticks V) (ht : T ≤ z.natAbs) (j : ZMod M) :
    allows A B Q z z ((B:ℤ)*r) j := by
  rw [Cyclic.ticks, mem_Ico] at hz
  have ht' : 0 < T := by
    have hm := Nat.mul_pos hB (NeZero.pos M)
    by_contra! h
    rw [show T = 0 by omega, Nat.mul_zero] at reach
    omega
  let d := Q*z.natAbs
  let w := B*j.val
  let a := w/d
  have hd : 0 < d := Nat.mul_pos hQ (ht'.trans_le ht)
  have ha : a < A := by
    apply (Nat.div_lt_iff_lt_mul hd).mpr
    calc
      w < B*M := Nat.mul_lt_mul_of_pos_left j.val_lt hB
      _ ≤ Q*A*T := reach
      _ ≤ Q*A*z.natAbs := Nat.mul_le_mul_left _ ht
      _ = A*d := by unfold d; ring
  have hsmall : (Q:ℤ)*a ≤ (Q:ℤ)*A :=
    mul_le_mul_of_nonneg_left (by omega) (by omega)
  have hd' : d ≤ 2*B*r := le_trans (Nat.mul_le_mul_left Q (by omega)) step
  have rem : (w % d:ℕ) < 2*B*r := (Nat.mod_lt w hd).trans_le hd'
  have hrem : ((w%d:ℕ):ℤ) ≤ 2*((B:ℤ)*r) := by
    rw [← mul_assoc]
    exact_mod_cast rem.le
  have eq : ((w%d:ℕ):ℤ) + (Q:ℤ)*z.natAbs*a = (B:ℤ)*j.val := by
    exact_mod_cast (Nat.mod_add_div w d)
  suffices ∃ u : ℤ, (Q:ℤ) ∣ u ∧ |u| ≤ (Q:ℤ)*A ∧
      u*z = -((Q:ℤ)*z.natAbs*a) by
    obtain ⟨u,hu,hs,he⟩ := this
    refine ⟨u,0,0,hu,dvd_zero _,hs,?_,?_⟩
    · rw [abs_zero]
      exact mul_nonneg (by omega) (by omega)
    · rw [he, zero_mul, sub_zero, mul_zero, sub_zero, ← eq,
        add_comm ((w%d:ℕ):ℤ), neg_add_cancel_left, abs_of_nonneg (Int.natCast_nonneg _)]
      exact hrem
  have hpos : 0 ≤ (Q:ℤ)*a := mul_nonneg (Int.natCast_nonneg _) (Int.natCast_nonneg _)
  by_cases h : 0 ≤ z
  · refine ⟨-((Q:ℤ)*a), dvd_neg.mpr (dvd_mul_right _ _), ?_, ?_⟩
    · rwa [abs_neg, abs_of_nonneg hpos]
    · rw [show (z.natAbs:ℤ) = z by omega]
      ring
  · refine ⟨(Q:ℤ)*a, dvd_mul_right _ _, ?_, ?_⟩
    · rwa [abs_of_nonneg hpos]
    · rw [show (z.natAbs:ℤ) = -z by omega]
      ring

/-- At most twice the cutoff many pivot ticks can fail the simultaneous
shift test. The actual number of shifts does not multiply the bound. -/
theorem same_failure (hB : 0 < B) (hQ : 0 < Q)
    (reach : B*M ≤ Q*A*T) (step : Q*V ≤ 2*B*r) :
    ((Cyclic.ticks V).filter (fun z =>
      ¬∀ j : ZMod M, allows A B Q z z ((B:ℤ)*r) j)).card ≤ 2*T := by
  rw [← Cyclic.card_ticks T]
  apply card_le_card
  intro z hz
  obtain ⟨him,hfail⟩ := mem_filter.mp hz
  have hlt : z.natAbs < T := lt_of_not_ge fun h =>
    hfail (allows_same hB hQ reach step him h)
  rw [Cyclic.ticks, mem_Ico]
  omega

end NTL157.Phase

#print axioms NTL157.Phase.allows_wide
#print axioms NTL157.Phase.allows_same
#print axioms NTL157.Phase.same_failure
