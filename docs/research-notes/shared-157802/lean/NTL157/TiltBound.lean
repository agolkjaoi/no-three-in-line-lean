import NTL157.Kernel
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Positivity

/-!
# Part C. Normalized two-test bound on a matched finite grid

The real phases a*j/M+A and b*j/M+B are reduced to integer ticks using
different signed multipliers. This supplies the original half-open tests
to Tilt.two_test_bound. Kernel.D uses exactly the same pair count.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.TiltBound

open Finset NTL157.Tilt
open scoped Classical

/-- The original simultaneous test, with explicit lifts modulo one. -/
def both (M : ℕ) (a b : ℤ) (A B t u : ℝ) (j : ℤ) : Prop :=
  ∃ m l : ℤ,
    let x := a * (j : ℝ) / M + A - m
    let y := b * (j : ℝ) / M + B - l
    (-t ≤ x ∧ x < t) ∧ (-u ≤ y ∧ y < u)

/-- Uniform probability over 0 ≤ j < M. -/
def probability (M : ℕ) (a b : ℤ) (A B t u : ℝ) : ℝ :=
  (((Ico 0 (M : ℤ)).filter (both M a b A B t u)).card : ℝ) / M

variable {M N r s : ℕ} {a b U V C : ℤ} {A B t u : ℝ}

private theorem scale_pos {k x t : ℝ} {z : ℤ} (hk : 0 < k)
    (hx : (z : ℝ) = k*x) (hr : (r : ℝ) = k*t) :
    -t ≤ x ∧ x < t ↔ -(r : ℤ) ≤ z ∧ z < r := by
  calc
    _ ↔ k*(-t) ≤ k*x ∧ k*x < k*t :=
      and_congr (mul_le_mul_iff_right₀ hk).symm (mul_lt_mul_iff_right₀ hk).symm
    _ ↔ _ := by rw [mul_neg, ← hr, ← hx]; norm_cast

private theorem scale_neg {k x t : ℝ} {z : ℤ} (hk : k < 0)
    (hx : (z : ℝ) = k*x) (hr : (r : ℝ) = -k*t) :
    -t ≤ x ∧ x < t ↔ -(r : ℤ) < z ∧ z ≤ r := by
  have h : ((-z : ℤ) : ℝ) = -k*x := by rw [Int.cast_neg, hx, neg_mul]
  rw [scale_pos (neg_pos.mpr hk) h hr]
  omega

/-- The finite counts agree pointwise. Only N*b*A and N*a*B need to
be integral. A negative first slope reverses the second window. -/
theorem both_iff (hn : 0 < N) (hm : 0 < M) (ha : a ≠ 0) (hb : 0 < b)
    (hc : C * M = N * a * b)
    (hU : (U : ℝ) = N * (b : ℝ) * A) (hV : (V : ℝ) = N * (a : ℝ) * B)
    (hr : (r : ℝ) = N * (b : ℝ) * t) (hs : (s : ℝ) = N * |(a : ℝ)| * u)
    (j : ℤ) :
    both M a b A B t u j ↔ passes N r s a b C U V j := by
  have hc' : (C : ℝ) = N * (a : ℝ) * b / M := by
    apply (eq_div_iff (by positivity : (M : ℝ) ≠ 0)).mpr
    exact_mod_cast hc
  refine exists_congr fun m => exists_congr fun l => ?_
  have hx : ((C*j + U - N*b*m : ℤ) : ℝ) =
      N * (b : ℝ) * (a * (j : ℝ) / M + A - m) := by
    push_cast
    rw [hc', hU]
    ring
  have hy : ((C*j + V - N*a*l : ℤ) : ℝ) =
      N * (a : ℝ) * (b * (j : ℝ) / M + B - l) := by
    push_cast
    rw [hc', hV]
    ring
  refine and_congr (scale_pos (by positivity) hx hr) ?_
  by_cases h : a < 0
  · rw [if_pos h]
    have h' : (a : ℝ) < 0 := by exact_mod_cast h
    rw [abs_of_neg h', mul_neg] at hs
    exact scale_neg (mul_neg_of_pos_of_neg (by positivity) h') hy hs
  · rw [if_neg h]
    have h' : (0 : ℝ) < a := by exact_mod_cast (show (0 : ℤ) < a by omega)
    rw [abs_of_pos h'] at hs
    exact scale_pos (by positivity) hy hs

/-- This step uses the product of the two radii. The denominator is 4*r*s,
with no increase of either radius after returning to the original kernel. -/
theorem normalize {n m h r s p d : ℝ}
    (hn : 0 < n) (hm : 0 < m) (hh : 0 < h) (ht : 0 < t) (hu : 0 < u)
    (hrs : r*s = n*m*h*t*u)
    (hbound : p*h*n ≤ d*n + 4*h*(n+r+s+h)) :
    (p/m)/(4*t*u) ≤ n*d/(4*r*s) + (2 + 2*(r+s+h)/n)/(2*m*t*u) := by
  have hden : 0 < 4*r*s := by rw [mul_assoc, hrs]; positivity
  calc
    _ = p*h*n/(4*r*s) := by rw [mul_assoc 4 r, hrs]; field_simp
    _ ≤ (d*n + 4*h*(n+r+s+h))/(4*r*s) := div_le_div_of_nonneg_right hbound hden.le
    _ = _ := by
      rw [add_div, mul_comm d n]
      congr 1
      rw [mul_assoc 4 r, hrs]
      field_simp
      ring

/-- The two-test bound with the signed integer step C specified. -/
theorem normalized (hn : 0 < N) (hm : 0 < M) (ha : a ≠ 0) (hb : 0 < b)
    (hab : IsCoprime a b) (ht : 0 < t) (hu : 0 < u)
    (hc : C * M = N * a * b)
    (hU : (U : ℝ) = N * (b : ℝ) * A) (hV : (V : ℝ) = N * (a : ℝ) * B)
    (hr : (r : ℝ) = N * (b : ℝ) * t) (hs : (s : ℝ) = N * |(a : ℝ)| * u) :
    probability M a b A B t u / (4*t*u) ≤
      Kernel.D N r s (U-V) +
        (2 + 2*((r : ℝ) + s + C.natAbs)/N)/(2*M*t*u) := by
  have hmag : (C.natAbs : ℝ) * M = N * |(a : ℝ)| * b := by
    have hc' : (C : ℝ) * M = N * (a : ℝ) * b := by exact_mod_cast hc
    have h := congrArg abs hc'
    rw [abs_mul, abs_mul, abs_mul, abs_of_pos (by positivity : (N : ℝ) > 0),
      abs_of_pos (by positivity : (M : ℝ) > 0),
      abs_of_pos (by positivity : (b : ℝ) > 0)] at h
    rw [Nat.cast_natAbs, Int.cast_abs]
    exact h
  have hh : 0 < (C.natAbs : ℝ) := by
    have hpos : (0 : ℝ) < N * |(a : ℝ)| * b := by positivity
    rw [← hmag] at hpos
    exact pos_of_mul_pos_left hpos (by positivity)
  have hrs : (r : ℝ)*s = N*(M : ℝ)*C.natAbs*t*u := by
    rw [hr, hs]
    linarith [congrArg (fun z => (N : ℝ)*z*t*u) hmag]
  have hbound := two_test_bound hn hab hc r s U V
  unfold probability Kernel.D
  simp_rw [both_iff hn hm ha hb hc hU hV hr hs]
  exact normalize (by positivity) (by positivity) hh ht hu hrs (by exact_mod_cast hbound)

/-- Bound (B) for M dividing N, with H = |a|*b*N/M. The inequality only
needs positive widths. The tighter half-width hypotheses in the paper also
give uniqueness of witnesses, which is unnecessary for this upper bound. -/
theorem matched_grid (hn : 0 < N) (hm : M ∣ N) (ha : a ≠ 0) (hb : 0 < b)
    (hab : IsCoprime a b) (ht : 0 < t) (hu : 0 < u)
    (hU : (U : ℝ) = N * (b : ℝ) * A) (hV : (V : ℝ) = N * (a : ℝ) * B)
    (hr : (r : ℝ) = N * (b : ℝ) * t) (hs : (s : ℝ) = N * |(a : ℝ)| * u) :
    let H := N / M * a.natAbs * b.natAbs
    probability M a b A B t u / (4*t*u) ≤
      Kernel.D N r s (U-V) +
        (2 + 2*((r : ℝ) + s + H)/N)/(2*M*t*u) := by
  intro H
  let C := ((N/M : ℕ) : ℤ) * a * b
  have hc : C * M = N * a * b := by
    unfold C
    rw [mul_right_comm _ b, mul_right_comm _ a, ← Nat.cast_mul, Nat.div_mul_cancel hm]
  have hh : C.natAbs = H := by simp only [C, H, Int.natAbs_mul, Int.natAbs_natCast]
  rw [← hh]
  exact normalized hn (Nat.pos_of_dvd_of_pos hm hn) ha hb hab ht hu hc hU hV hr hs

#print axioms both_iff
#print axioms normalized
#print axioms matched_grid

end NTL157.TiltBound
