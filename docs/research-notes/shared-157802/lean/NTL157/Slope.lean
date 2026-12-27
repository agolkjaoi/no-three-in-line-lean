import Mathlib.Algebra.BigOperators.Ring.Finset
import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

/-!
# Part D2. One uniform slope vector, two independent evaluations

For nonparallel directions, taking the two dot products permutes the finite
plane. All the expectation statements here are unnormalized sums over that
plane. Real test functions can include any data fixed before the slope draw.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Slope

open Finset

def dot {K : Type*} [CommRing K] (d V : K × K) : K :=
  d.1 * V.1 + d.2 * V.2

def det {K : Type*} [CommRing K] (d e : K × K) : K :=
  d.1 * e.2 - d.2 * e.1

variable {K : Type*} [Field K] [Fintype K]

def avg (f : K → ℝ) : ℝ := (∑ x, f x) / (Fintype.card K : ℝ)

/-- The adjugate recovers both coordinates after multiplication by det d e. -/
theorem pair_bijective {d e : K × K} (h : det d e ≠ 0) :
    Function.Bijective (fun V => (dot d V, dot e V)) := by
  apply (Fintype.bijective_iff_injective_and_card _).mpr
  refine ⟨?_, rfl⟩
  intro U V hUV
  obtain ⟨hd, he⟩ := Prod.mk.inj hUV
  have a (W : K × K) :
      det d e * W.1 = e.2 * dot d W - d.2 * dot e W := by unfold det dot; ring
  have b (W : K × K) :
      det d e * W.2 = d.1 * dot e W - e.1 * dot d W := by unfold det dot; ring
  exact Prod.ext (mul_left_cancel₀ h (by rw [a, hd, he, a]))
    (mul_left_cancel₀ h (by rw [b, hd, he, b]))

/-- Product sums factor for any functions of the separate evaluations. -/
theorem factor {d e : K × K} (h : det d e ≠ 0) (f g : K → ℝ) :
    ∑ V : K × K, f (dot d V) * g (dot e V) = (∑ x, f x) * (∑ y, g y) := by
  calc
    _ = ∑ W : K × K, f W.1 * g W.2 :=
      Fintype.sum_equiv (Equiv.ofBijective _ (pair_bijective h)) _ _ fun _ => rfl
    _ = _ := by
      rw [Fintype.sum_prod_type, sum_mul]
      simp_rw [mul_sum]

/-- A nonzero row can always be completed to two nonparallel rows. -/
theorem single {d : K × K} (hd : d ≠ 0) (f : K → ℝ) :
    ∑ V : K × K, f (dot d V) = (∑ x, f x) * (Fintype.card K : ℝ) := by
  have aux : ∃ e, det d e ≠ 0 := by
    by_cases hx : d.1 = 0
    · have hy : d.2 ≠ 0 := fun he => hd (Prod.ext hx he)
      exact ⟨(1,0), by simp [det, hy]⟩
    · exact ⟨(0,1), by simp [det, hx]⟩
  obtain ⟨e,he⟩ := aux
  simpa using factor he f (fun _ => 1)

theorem sum_center (f : K → ℝ) :
    ∑ x, (f x - avg f) = 0 := by
  have hk : (Fintype.card K : ℝ) ≠ 0 := by
    exact_mod_cast (Fintype.card_pos (α := K)).ne'
  rw [sum_sub_distrib, sum_const, nsmul_eq_mul, card_univ, avg, mul_div_cancel₀ _ hk, sub_self]

theorem centered {d : K × K} (hd : d ≠ 0) (f : K → ℝ) :
    ∑ V : K × K, (f (dot d V) - avg f) = 0 := by
  simpa only [sum_center, zero_mul] using single hd (fun x => f x - avg f)

theorem cross {d e : K × K} (h : det d e ≠ 0) (f g : K → ℝ) :
    ∑ V : K × K, (f (dot d V) - avg f) * (g (dot e V) - avg g) = 0 := by
  simpa only [sum_center, zero_mul] using
    factor h (fun x => f x - avg f) (fun y => g y - avg g)

/-! ## Transfer from short integer vectors -/

def reduce (M : ℕ) (d : ℤ × ℤ) : ZMod M × ZMod M := (d.1, d.2)

def short (n : ℕ) (d : ℤ × ℤ) : Prop :=
  d.1.natAbs ≤ n ∧ d.2.natAbs ≤ n

variable {M n : ℕ} {a b : ℤ × ℤ}

theorem cast_ne_zero {z : ℤ} (hz : z ≠ 0) (h : z.natAbs < M) :
    (z : ZMod M) ≠ 0 := by
  intro he
  have hd := (ZMod.intCast_zmod_eq_zero_iff_dvd z M).mp he
  have hd' : M ∣ z.natAbs := by simpa using (Int.natAbs_dvd_natAbs.mpr hd)
  exact h.not_ge (Nat.le_of_dvd (Int.natAbs_pos.mpr hz) hd')

theorem reduce_ne_zero (ha : a ≠ 0) (hs : short n a) (hM : n < M) :
    reduce M a ≠ 0 := by
  intro he
  apply ha
  refine Prod.ext ?_ ?_
  · by_contra h
    exact cast_ne_zero h (hs.1.trans_lt hM) (congrArg Prod.fst he)
  · by_contra h
    exact cast_ne_zero h (hs.2.trans_lt hM) (congrArg Prod.snd he)

theorem det_bound (ha : short n a) (hb : short n b) :
    (det a b).natAbs ≤ 2 * n^2 := by
  apply le_trans (Int.natAbs_sub_le _ _)
  rw [Int.natAbs_mul, Int.natAbs_mul, two_mul, pow_two]
  exact Nat.add_le_add (Nat.mul_le_mul ha.1 hb.2) (Nat.mul_le_mul ha.2 hb.1)

/-- The integer determinant cannot disappear modulo M in the stated box.
This part alone does not require M to be prime. -/
theorem reduce_det_ne_zero (h : det a b ≠ 0) (ha : short n a) (hb : short n b)
    (hM : 2 * n^2 < M) : det (reduce M a) (reduce M b) ≠ 0 := by
  have hc := cast_ne_zero h ((det_bound ha hb).trans_lt hM)
  simpa [det, reduce] using hc

theorem grid_cross [Fact M.Prime] (h : det a b ≠ 0) (ha : short n a) (hb : short n b)
    (hM : 2 * n^2 < M) (f g : ZMod M → ℝ) :
    ∑ V : ZMod M × ZMod M,
      (f (dot (reduce M a) V) - avg f) * (g (dot (reduce M b) V) - avg g) = 0 :=
  cross (reduce_det_ne_zero h ha hb hM) f g

#print axioms centered
#print axioms cross
#print axioms reduce_ne_zero
#print axioms reduce_det_ne_zero
#print axioms grid_cross

end NTL157.Slope
