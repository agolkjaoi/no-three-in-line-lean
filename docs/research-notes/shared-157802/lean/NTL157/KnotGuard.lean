import NTL157.KnotDigits
import Mathlib.Algebra.Ring.GeomSum

/-! Check many nonnegative coefficients with one packed comparison.
Each digit has 63 payload bits and a spare high bit. Adding the same
offset to every digit sets that bit exactly on the failing entries.
The operands fit in their slots, so the check has no cross-digit carry. -/
set_option autoImplicit false
namespace NTL157.Knot
open Finset

def radix : ℕ := 2^64
def half : ℕ := 2^63

def rep (n : ℕ) := (radix^n - 1)/(radix-1)

def guard (n L z : ℕ) : Prop :=
  (z + rep n * (half - 1 - L)) &&& (rep n * half) = 0

instance guardDecidable (n L z : ℕ) : Decidable (guard n L z) := by
  unfold guard
  infer_instance

theorem rep_mul (n m : ℕ) : rep n * m = ∑ i ∈ range n, m * radix^i := by
  unfold rep
  rw [← Nat.geomSum_eq (show 2 ≤ radix by decide) n,mul_comm _ m,mul_sum]

private theorem high_bit (z i : ℕ) :
    (digit radix z i).testBit 63 = z.testBit (63+64*i) := by
  unfold digit radix
  rw [← pow_mul,Nat.testBit_mod_two_pow,Nat.testBit_div_two_pow]
  simp

theorem guard_bound {n L : ℕ} (f : ℕ → ℕ) (h : ∀ i < n, f i < half) (hl : L < half)
    (hg : guard n L (∑ i ∈ range n, f i * radix^i)) (i : ℕ) (hi : i < n) :
    f i ≤ L := by
  let a := half - 1 - L
  have hr : radix = 2*half := by decide
  have hb : 1 < radix := by decide
  have ha (j : ℕ) (hj : j < n) : f j + a < radix := by
    have := h j hj
    unfold a
    omega
  have he : (∑ j ∈ range n, f j * radix^j) + rep n * a =
      ∑ j ∈ range n, (f j + a) * radix^j := by
    rw [rep_mul]
    simp only [add_mul,sum_add_distrib]
  unfold guard at hg
  rw [he,rep_mul] at hg
  have ht := congrArg (fun w : ℕ => w.testBit (63+64*i)) hg
  rw [Nat.testBit_and,← high_bit,← high_bit,
    digit_poly radix n hb (fun j => f j + a) ha i hi,
    digit_poly radix n hb (fun _ => half) (fun _ _ => by decide) i hi] at ht
  by_contra! hbad
  have hp : half ≤ f i + a := by unfold a; omega
  have hu : (f i + a).testBit 63 = true :=
    Nat.testBit_of_two_pow_le_and_two_pow_add_one_gt hp (ha i hi)
  rw [hu,show half.testBit 63 = true from Nat.testBit_two_pow_self] at ht
  simp at ht

end NTL157.Knot

#print axioms NTL157.Knot.rep_mul
#print axioms NTL157.Knot.guard_bound
