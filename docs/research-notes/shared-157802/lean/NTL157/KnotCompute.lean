import NTL157.KnotInteger
import NTL157.KnotGuard
import NTL157.KnotWhole
import NTL157.KnotWeights

/-! Each word contains one column in base 9000000000001. The two
exponents select a projection. The sum evaluator has a short reduction
path in Lean's kernel. The correctness theorem relates it to Finset.sum. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open NoThreeLine Finset

def low : ℕ := 9000000000001

def sumUp (n : ℕ) (f : ℕ → ℕ) : ℕ :=
  Nat.rec (motive := fun _ => ℕ) 0 (fun j a => a + f j) n

def row (b z : ℕ) : ℕ :=
  sumUp 160 fun j => digit low z j * radix^(b*j)

def pack (data : List ℕ) (rev : Bool) (b k : ℕ) : ℕ :=
  sumUp 160 fun i =>
    row b (data.getD i 0) * radix^(k*(if rev then 159-i else i))

def decode (data : List ℕ) (i : Grid 160) : ℕ :=
  digit low (data.getD i.1.val 0) i.2.val

theorem decode_bound (data : List ℕ) (i : Grid 160) : decode data i ≤ 9000000000000 :=
  Nat.le_of_lt_succ (Nat.mod_lt _ (show 0 < low by decide))

theorem sumUp_eq (n : ℕ) (f : ℕ → ℕ) : sumUp n f = ∑ j ∈ range n, f j := by
  induction n with
  | zero => rw [range_zero,sum_empty]; rfl
  | succ n ih =>
    rw [sum_range_succ,← ih]
    rfl

theorem sumUp_fin (n : ℕ) (f : ℕ → ℕ) : sumUp n f = ∑ j : Fin n, f j.val := by
  rw [sumUp_eq,Fin.sum_univ_eq_sum_range]

theorem rep_eq (m : ℕ) : rep m = widthSum radix m := by
  simpa only [mul_one,one_mul,widthSum] using rep_mul m 1

instance validDec (b k : ℕ) : Decidable (Valid b k) := by
  unfold Valid
  infer_instance

def Checks (data : List ℕ) : Prop :=
  pack data false 0 0 = mass ∧
  guard 160 limit (pack data false 0 1) ∧ guard 160 limit (pack data false 1 0) ∧
  ∀ (rev : Bool) (b k : Fin 5), Valid b.val k.val →
    guard (160*(b.val+k.val)) (limit*b.val*k.val)
      (pack data rev b.val k.val * radix * rep b.val * rep k.val)

instance checksDec (data : List ℕ) : Decidable (Checks data) := by
  unfold Checks
  infer_instance

end NTL157.Knot

#print axioms NTL157.Knot.decode_bound
#print axioms NTL157.Knot.sumUp_eq
#print axioms NTL157.Knot.sumUp_fin
#print axioms NTL157.Knot.rep_eq
