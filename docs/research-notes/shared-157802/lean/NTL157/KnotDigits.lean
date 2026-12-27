import NTL157.KnotInterp

/-! Pack nonnegative integer knot values into one natural number.
The coefficient bound excludes carries, so digit extraction recovers
each entry. Conversely the digits reconstruct any word of bounded size. -/
set_option autoImplicit false
namespace NTL157.Knot
open Finset

def digit (B z q : ℕ) := z / B^q % B

theorem digit_succ (B z q : ℕ) : digit B z (q+1) = digit B (z/B) q := by
  rw [digit,digit,pow_succ',Nat.div_div_eq_div_mul]

private theorem poly_succ (B n : ℕ) (f : ℕ → ℕ) :
    (∑ j ∈ range (n+1), f j * B^j) = f 0 + B*(∑ j ∈ range n, f (j+1) * B^j) := by
  rw [sum_range_succ',pow_zero,mul_one,add_comm,mul_sum]
  refine congrArg (f 0 + ·) (sum_congr rfl fun j _ => ?_)
  rw [pow_succ',mul_left_comm]

theorem digit_poly (B n : ℕ) (hB : 1 < B) (f : ℕ → ℕ)
    (h : ∀ q < n, f q < B) (q : ℕ) (hq : q < n) :
    digit B (∑ j ∈ range n, f j * B^j) q = f q := by
  induction n generalizing f q with
  | zero => omega
  | succ n ih =>
    have h₀ := h 0 (Nat.succ_pos n)
    rw [poly_succ]
    cases q with
    | zero =>
      rw [digit,pow_zero,Nat.div_one,Nat.add_mul_mod_self_left,Nat.mod_eq_of_lt h₀]
    | succ q =>
      rw [digit_succ,Nat.add_mul_div_left _ _ (by omega : 0 < B),
        Nat.div_eq_of_lt h₀,zero_add]
      exact ih (fun j => f (j+1)) (fun j hj => h _ (Nat.succ_lt_succ hj)) q
        (Nat.lt_of_succ_lt_succ hq)

theorem digits_poly (B n z : ℕ) (hB : 1 < B) (hz : z < B^n) :
    (∑ j ∈ range n, digit B z j * B^j) = z := by
  induction n generalizing z with
  | zero =>
    rw [pow_zero] at hz
    rw [range_zero,sum_empty]
    omega
  | succ n ih =>
    have hd : z/B < B^n := (Nat.div_lt_iff_lt_mul (by omega : 0 < B)).mpr
      (by rwa [pow_succ] at hz)
    rw [poly_succ B n (digit B z)]
    simp only [digit_succ, ih _ hd]
    rw [digit,pow_zero,Nat.div_one,Nat.mod_add_div]

end NTL157.Knot

#print axioms NTL157.Knot.digit_succ
#print axioms NTL157.Knot.digit_poly
#print axioms NTL157.Knot.digits_poly
