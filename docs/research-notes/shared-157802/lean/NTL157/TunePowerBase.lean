import NTL157.TuneSpec
import Mathlib.Analysis.SpecialFunctions.Pow.Real

/-! Integer exponents use the denominator F from the discount table.
A window comparable with the reciprocal of one power has a one-sided
bound for every power on the appropriate side of that exponent. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

variable {n e f M V : ℕ}

def power (n e : ℕ) := (n:ℝ)^((e:ℝ)/Table.F)

theorem power_mono (hn : 1 ≤ n) (he : e ≤ f) : power n e ≤ power n f :=
  Real.rpow_le_rpow_of_exponent_le (by exact_mod_cast hn)
    (div_le_div_of_nonneg_right (Nat.cast_le.mpr he) (by positivity))

theorem power_mul (n k e : ℕ) : power n (k*e) = power n e ^ k := by
  unfold power
  rw [Nat.cast_mul,show (k:ℝ)*e/Table.F = (e:ℝ)/Table.F*k by ring,
    Real.rpow_mul (by positivity : 0 ≤ (n:ℝ)),Real.rpow_natCast]

def Bracket (n M e V : ℕ) : Prop :=
  (M:ℝ) ≤ 2 * power n e * V ∧ power n e * V ≤ 2*(M:ℝ)

theorem Bracket.lower (h : Bracket n M e V) (hn : 1 ≤ n) {k : ℕ}
    (he : e ≤ k*f) : (M:ℝ) ≤ 2 * power n f ^ k * V := by
  rw [← power_mul]
  exact h.1.trans (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (power_mono hn he) (by norm_num)) (by positivity))

theorem Bracket.upper (h : Bracket n M e V) (hn : 1 ≤ n) {k : ℕ}
    (he : k*f ≤ e) : power n f ^ k * V ≤ 2*(M:ℝ) := by
  rw [← power_mul]
  exact (mul_le_mul_of_nonneg_right (power_mono hn he) (by positivity)).trans h.2

theorem Bracket.pair {W : ℕ} (h : Bracket n M e V) (g : Bracket n M f W)
    (hn : 1 ≤ n) : Bracket n M (min e f) (max V W) := by
  constructor
  · rcases le_total e f with he|he
    · rw [min_eq_left he]
      exact h.1.trans (mul_le_mul_of_nonneg_left
        (Nat.cast_le.mpr (le_max_left _ _)) (by unfold power; positivity))
    · rw [min_eq_right he]
      exact g.1.trans (mul_le_mul_of_nonneg_left
        (Nat.cast_le.mpr (le_max_right _ _)) (by unfold power; positivity))
  · rcases le_total V W with hw|hw
    · rw [max_eq_right hw]
      exact (mul_le_mul_of_nonneg_right
        (power_mono hn (min_le_right _ _)) (by positivity)).trans g.2
    · rw [max_eq_left hw]
      exact (mul_le_mul_of_nonneg_right
        (power_mono hn (min_le_left _ _)) (by positivity)).trans h.2

theorem width_eq (n : ℕ) (r : Table.Role) :
    powWidth n r = power n (6 * Table.width r) := by
  simp only [powWidth,power,Nat.cast_mul,Nat.cast_ofNat]

theorem Window.bracket {r : Table.Role} (h : Window n M V r) :
    Bracket n M (6*Table.width r) V := by
  unfold Bracket
  rw [← width_eq]
  exact ⟨h.low,h.high⟩

theorem powDiscount_le (hn : 1 ≤ n) (v i j : Table.Role) :
    powDiscount n v i j ≤ powWidth n i ∧ powDiscount n v i j ≤ powWidth n j := by
  have he : Table.discount v i j ≤ 6 * min (Table.width i) (Table.width j) := by
    unfold Table.discount Table.common
    dsimp only
    split <;> try split
    all_goals omega
  rw [width_eq,width_eq]
  exact ⟨power_mono hn (he.trans (Nat.mul_le_mul_left _ (min_le_left _ _))),
    power_mono hn (he.trans (Nat.mul_le_mul_left _ (min_le_right _ _)))⟩

end NTL157.Tune

#print axioms NTL157.Tune.power_mono
#print axioms NTL157.Tune.power_mul
#print axioms NTL157.Tune.Bracket.lower
#print axioms NTL157.Tune.Bracket.upper
#print axioms NTL157.Tune.Bracket.pair
#print axioms NTL157.Tune.width_eq
#print axioms NTL157.Tune.Window.bracket
#print axioms NTL157.Tune.powDiscount_le
