import NTL157.KnotProject
import NTL157.KnotInterp

/-! A common real offset determines all pixel chords. At integer offsets
the maximal spans reduce to an integer stencil. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

def cost (a : Density) (rev : Bool) (b k : ℕ) (s : ℝ) :=
  ∑ i, overlap b k (s - base rev b k i) * a.g i

def Tested (a : Density) (rev : Bool) (b k : ℕ) : Prop :=
  ∀ q < 160*(b+k), (∑ i, (ticks b k q (base rev b k i) : ℝ) * a.g i)
    ≤ (160*(b:ℝ)*k)*(2-1/10000)

variable (a : Density) {rev : Bool} {b k : ℕ}

theorem cost_zero (s : ℝ) (h : s ≤ 0 ∨ 160*((b:ℝ)+k) ≤ s) :
    cost a rev b k s = 0 := by
  refine sum_eq_zero fun i _ => ?_
  have hh : (base rev b k i:ℝ)+b+k ≤ 160*((b:ℝ)+k) := by
    exact_mod_cast base_range rev b k i
  have he := vanishes b k (s - base rev b k i)
    (h.imp (fun h₁ => sub_nonpos.mpr (h₁.trans (Nat.cast_nonneg _)))
      (fun h₁ => by linarith only [h₁,hh]))
  rw [he,zero_mul]

theorem cost_affine (rev : Bool) (b k q : ℕ) (s : ℝ) (h₀ : 0 ≤ s) (h₁ : s ≤ 1) :
    cost a rev b k (q+s) = (1-s)*cost a rev b k q + s*cost a rev b k (q+1 : ℝ) := by
  unfold cost
  rw [mul_sum,mul_sum,← sum_add_distrib]
  refine sum_congr rfl fun i _ => ?_
  have h := interpolate b k ((q:ℤ)-base rev b k i) s h₀ h₁
  push_cast at h
  rw [show (q:ℝ)+s - base rev b k i = q - (base rev b k i : ℝ) + s by ring,h,
      show (q:ℝ)+1-base rev b k i = q - (base rev b k i : ℝ) + 1 by ring]
  ring

theorem at_knot (ht : Tested a rev b k) (q : ℕ) :
    cost a rev b k q ≤ (160*(b:ℝ)*k)*(2-1/10000) := by
  rcases lt_or_ge q (160*(b+k)) with h|h
  · simpa only [cost,ticks_cast] using ht q h
  rw [cost_zero a _ (Or.inr (by exact_mod_cast h))]
  exact mul_nonneg (by positivity) (by norm_num)

theorem cost_bound (ht : Tested a rev b k) (z : ℝ) :
    cost a rev b k z ≤ (160*(b:ℝ)*k)*(2-1/10000) := by
  rcases le_total z 0 with h|h
  · rw [cost_zero a _ (Or.inl h)]
    exact mul_nonneg (by positivity) (by norm_num)
  let q := ⌊z⌋₊
  let s := z - q
  have hl : 0 ≤ s := sub_nonneg.mpr (Nat.floor_le h)
  have hu : s ≤ 1 := by unfold s q; linarith only [Nat.lt_floor_add_one z]
  have hc := at_knot a ht (q+1)
  push_cast at hc
  rw [show z = (q:ℝ)+s by unfold s; ring, cost_affine a rev b k q s hl hu]
  refine (add_le_add (mul_le_mul_of_nonneg_left (at_knot a ht q) (sub_nonneg.mpr hu))
    (mul_le_mul_of_nonneg_left hc hl)).trans ?_
  exact le_of_eq (by ring)

end NTL157.Knot

#print axioms NTL157.Knot.cost_zero
#print axioms NTL157.Knot.cost_affine
#print axioms NTL157.Knot.at_knot
#print axioms NTL157.Knot.cost_bound
