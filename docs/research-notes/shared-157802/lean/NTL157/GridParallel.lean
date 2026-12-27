import NTL157.GridLine

/-!
# Primitive grid directions remain distinct in the slope field

The sign convention on the lattice removes the negative multiple,
including for horizontal lines. Bounding the integer determinant before
reducing modulo M avoids a separate argument about modular slopes.
-/

set_option autoImplicit false
namespace NTL157.GridLine

/-- A primitive oriented direction is uniquely determined by its line. -/
theorem parallel_eq {d e : Dir} (hd : good d) (he : good e)
    (h : d.1*e.2 = d.2*e.1) : d = e := by
  obtain ⟨a,b,hab⟩ := hd.1
  obtain ⟨x,y,hxy⟩ := he.1
  let k := a*e.1+b*e.2
  have h₁ : k*d.1 = e.1 := by
    calc
      _ = a*e.1*d.1 + b*(d.1*e.2) := by unfold k; ring
      _ = (a*d.1+b*d.2)*e.1 := by rw [h]; ring
      _ = _ := by rw [hab, one_mul]
  have h₂ : k*d.2 = e.2 := by
    calc
      _ = a*(d.2*e.1) + b*e.2*d.2 := by unfold k; ring
      _ = (a*d.1+b*d.2)*e.2 := by rw [← h]; ring
      _ = _ := by rw [hab, one_mul]
  have hu : k*(x*d.1+y*d.2) = 1 := by
    rw [← h₁, ← h₂] at hxy
    exact (show k*(x*d.1+y*d.2) = x*(k*d.1)+y*(k*d.2) by ring).trans hxy
  rcases Int.eq_one_or_neg_one_of_mul_eq_one hu with hpos | hneg
  · rw [hpos, one_mul] at h₁ h₂
    exact Prod.ext h₁ h₂
  · rw [hneg, neg_one_mul] at h₁ h₂
    rcases hd.2 with h|h <;> rcases he.2 with h'|h' <;> omega

/-- The magnitude estimate holds without primitivity. -/
theorem det_bound {n : ℕ} {d e : Dir} (dh : ht d ≤ n) (eh : ht e ≤ n) :
    (d.1*e.2 - d.2*e.1).natAbs ≤ 2*n^2 := by
  obtain ⟨hd₁,hd₂⟩ := max_le_iff.mp dh
  obtain ⟨he₁,he₂⟩ := max_le_iff.mp eh
  have h₁ : (d.1*e.2).natAbs ≤ n^2 := by
    rw [Int.natAbs_mul, sq]
    exact Nat.mul_le_mul hd₁ he₂
  have h₂ : (d.2*e.1).natAbs ≤ n^2 := by
    rw [Int.natAbs_mul, sq]
    exact Nat.mul_le_mul hd₂ he₁
  omega

/-- Distinct oriented grid directions of height at most n have independent
slope evaluations when the prime field size exceeds twice n squared. -/
theorem det_ne {n M : ℕ} [Fact M.Prime] {d e : Dir}
    (hd : good d) (he : good e) (dh : ht d ≤ n) (eh : ht e ≤ n)
    (hne : d ≠ e) (large : 2*n^2 < M) :
    Slope.det (vec M d) (vec M e) ≠ 0 := by
  have hn : d.1*e.2 - d.2*e.1 ≠ 0 :=
    fun h => hne (parallel_eq hd he (sub_eq_zero.mp h))
  have h := Factors.cast_ne_zero (Int.natAbs_pos.mpr hn) ((det_bound dh eh).trans_lt large)
  simpa only [Int.cast_sub, Int.cast_mul, Slope.det, vec] using h

end NTL157.GridLine

#print axioms NTL157.GridLine.parallel_eq
#print axioms NTL157.GridLine.det_bound
#print axioms NTL157.GridLine.det_ne
