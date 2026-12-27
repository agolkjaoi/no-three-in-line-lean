import Mathlib.Algebra.Field.ZMod
import Mathlib.RingTheory.Coprime.Lemmas

/-!
# D3. Removing a common signed factor

Orient a primitive pair so its second coordinate is positive. In this
orientation the exact denominator for the directional estimate is the
larger absolute displacement divided by the common gcd.
-/

set_option autoImplicit false

namespace NTL157.Factors

/-- Removing the common sign does not affect coprimality. -/
theorem oriented {i j : ℤ} (hi : 0 < i.natAbs) (hj : 0 < j.natAbs) :
    ∃ g a b : ℤ, i = g*a ∧ j = g*b ∧ 0 < b ∧ IsCoprime a b ∧
      g.natAbs = Nat.gcd i.natAbs j.natAbs := by
  have hg : 0 < Int.gcd i j := Nat.gcd_pos_of_pos_left _ hi
  obtain ⟨a,b,hab,hia,hjb⟩ := Int.exists_gcd_one hg
  have hb : b ≠ 0 := by
    intro h
    rw [hjb, h, zero_mul, Int.natAbs_zero] at hj
    exact Nat.lt_irrefl _ hj
  rcases lt_or_gt_of_ne hb with h | h
  · refine ⟨-(Int.gcd i j : ℤ), -a, -b, ?_, ?_, neg_pos.mpr h, ?_, ?_⟩
    · rw [neg_mul_neg, mul_comm]
      exact hia
    · rw [neg_mul_neg, mul_comm]
      exact hjb
    · simpa only [Int.isCoprime_iff_gcd_eq_one, Int.gcd_def, Int.natAbs_neg] using hab
    · rw [Int.natAbs_neg, Int.natAbs_natCast, Int.gcd_def]
  · exact ⟨Int.gcd i j, a, b, hia.trans (mul_comm _ _), hjb.trans (mul_comm _ _), h,
      Int.isCoprime_iff_gcd_eq_one.mpr hab, rfl⟩

/-- A small nonzero signed displacement stays nonzero in the slope field. -/
theorem cast_ne_zero {z : ℤ} {M : ℕ} (hz : 0 < z.natAbs) (hlt : z.natAbs < M) :
    (z : ZMod M) ≠ 0 := by
  rw [Ne, ZMod.intCast_zmod_eq_zero_iff_dvd, Int.natCast_dvd]
  exact fun h => Nat.not_le.mpr hlt (Nat.le_of_dvd hz h)

/-- The reduced coordinates and the removed factor all act by bijections
in the prime slope field. The bound on b holds also for opposite signs
and for pairs with equal absolute displacements. -/
theorem split_pair {i j : ℤ} {N M : ℕ} [Fact M.Prime]
    (hi : 0 < i.natAbs) (hij : i.natAbs ≤ j.natAbs)
    (hj : j.natAbs ≤ N) (hm : N < M) :
    ∃ g a b : ℤ, i = g*a ∧ j = g*b ∧ a ≠ 0 ∧ 0 < b ∧ |a| ≤ b ∧ IsCoprime a b ∧
      IsUnit (a : ZMod M) ∧ IsUnit (b : ZMod M) ∧ IsUnit (g : ZMod M) ∧
      b.natAbs = j.natAbs / Nat.gcd i.natAbs j.natAbs ∧ b.natAbs ≤ N := by
  have hjpos := lt_of_lt_of_le hi hij
  obtain ⟨g,a,b,hia,hjb,hb,hcop,hg⟩ := oriented hi hjpos
  have hgpos : 0 < g.natAbs := hg.symm ▸ Nat.gcd_pos_of_pos_left _ hi
  have hic := cast_ne_zero hi (lt_of_le_of_lt (hij.trans hj) hm)
  have hjc := cast_ne_zero hjpos (lt_of_le_of_lt hj hm)
  rw [hia, Int.cast_mul, mul_ne_zero_iff] at hic
  rw [hjb, Int.cast_mul, mul_ne_zero_iff] at hjc
  have ha : a ≠ 0 := by
    intro h
    exact hic.2 (by rw [h, Int.cast_zero])
  have hle : |a| ≤ b := by
    rw [hia, hjb, Int.natAbs_mul, Int.natAbs_mul] at hij
    have h := Nat.le_of_mul_le_mul_left hij hgpos
    rw [← Int.natCast_natAbs, ← abs_of_pos hb, ← Int.natCast_natAbs]
    exact Int.ofNat_le.mpr h
  have hden : b.natAbs = j.natAbs / Nat.gcd i.natAbs j.natAbs := by
    rw [← hg, hjb, Int.natAbs_mul, Nat.mul_div_cancel_left _ hgpos]
  exact ⟨g, a, b, hia, hjb, ha, hb, hle, hcop, isUnit_iff_ne_zero.mpr hic.2,
    isUnit_iff_ne_zero.mpr hjc.2, isUnit_iff_ne_zero.mpr hic.1, hden,
    hden.le.trans ((Nat.div_le_self _ _).trans hj)⟩

end NTL157.Factors

#print axioms NTL157.Factors.oriented
#print axioms NTL157.Factors.cast_ne_zero
#print axioms NTL157.Factors.split_pair
