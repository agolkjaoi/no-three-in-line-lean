import NTL157.FoldBase

/-! Shared-bin costs in the integer units of the verifier.
A slope width h/d contributes h times the three-term endpoint charge.
A constant strip uses the same units and can replace one such charge. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Angle

def charge (E : Ends) (a : Fin 3) : ℕ :=
  E a 0 ^ 2 + E a 0 * E a 1 + E a 1 ^ 2

def amount (d : ℕ) (n : ℕ) : ℝ := (n:ℝ)/(d*3*10^12)

theorem bill_eq {l r : ℝ} {d h : ℕ} (hlen : r-l = (h:ℝ)/d)
    (E : Ends) (a : Fin 3) : bill l r E a = amount d (h * charge E a) := by
  unfold bill squareCost amount charge ticks
  rw [hlen]
  push_cast
  by_cases hd : d = 0
  · simp [hd]
  field_simp
  ring

theorem strip_eq {l r : ℝ} {d h : ℕ} (hlen : r-l = (h:ℝ)/d)
    (u : ℕ) : (r-l)*((u:ℝ)/ticks)^2 = amount d (h * (3*u^2)) := by
  unfold amount ticks
  rw [hlen]
  push_cast
  by_cases hd : d = 0
  · simp [hd]
  field_simp
  ring

theorem amount_add (d a b : ℕ) : amount d (a+b) = amount d a + amount d b := by
  unfold amount
  rw [Nat.cast_add,add_div]

theorem late_score (v : Table.Role) (hv : 18 ≤ v.val) (d n : ℕ) (hd : 0 < d)
    (h : 2*(Table.width v:ℝ)/10^12 + (n:ℝ)/(d*10^12)/(314159265358979 / 10^14 : ℝ)^2 ≤ 1) :
    amount d n ≤ 2*Slack.Q0*Table.alpha v := by
  have hm : Table.modulus v = Table.width v := by
    unfold Table.modulus Table.width
    rw [if_neg (by omega)]
  have ha : Table.alpha v = 1 - 2*(Table.width v:ℝ)/10^12 := by
    rw [Table.alpha,hm]
    ring
  have hs : (n:ℝ)/(d*10^12)/(314159265358979 / 10^14 : ℝ)^2 ≤ Table.alpha v := by
    rw [ha]
    linarith only [h]
  have he := (div_le_iff₀ (by norm_num : (0:ℝ) < (314159265358979 / 10^14 : ℝ)^2)).mp hs
  calc
    amount d n = ((n:ℝ)/(d*10^12))/3 := by
      unfold amount
      field_simp
    _ ≤ (Table.alpha v * (314159265358979 / 10^14 : ℝ)^2)/3 :=
      div_le_div_of_nonneg_right he (by norm_num)
    _ = 2*Slack.Q0*Table.alpha v := by unfold Slack.Q0; ring

end NTL157.Fold

#print axioms NTL157.Fold.bill_eq
#print axioms NTL157.Fold.strip_eq
#print axioms NTL157.Fold.amount_add
#print axioms NTL157.Fold.late_score
