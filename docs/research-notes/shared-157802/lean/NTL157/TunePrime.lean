import NTL157.TuneMod
import Mathlib.NumberTheory.Bertrand
import Mathlib.Data.Nat.Prime.Infinite

/-! Choose primes by the rounded modulus power. Each group uses a
single prime. For different groups the gap between exponents makes
even the enlarged Bertrand intervals disjoint. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

structure Primes (n : ℕ) (p : Table.Role → ℕ) : Prop where
  prime : ∀ v, (p v).Prime
  low : ∀ v, powMod n v ≤ (p v:ℝ)
  high : ∀ v, (p v:ℝ) ≤ 4 * powMod n v
  same : ∀ v w, Table.group v = Table.group w ↔ p v = p w

theorem modulus_gap : ∀ v w : Table.Role, Table.group v ≠ Table.group w →
    6 * Table.modulus v + 60000 ≤ 6 * Table.modulus w ∨
    6 * Table.modulus w + 60000 ≤ 6 * Table.modulus v := by decide

variable {n : ℕ}

theorem mod_disjoint (hn : 1 ≤ n) (hg : 16 ≤ power n 60000) (v w : Table.Role)
    (h : 6 * Table.modulus v + 60000 ≤ 6 * Table.modulus w) :
    4 * powMod n v < powMod n w := by
  have hp : 0 < n := hn
  have hs : (4:ℝ) < power n 60000 := lt_of_lt_of_le (by norm_num) hg
  calc
    _ < power n 60000 * powMod n v :=
      mul_lt_mul_of_pos_right hs (by unfold powMod power; positivity)
    _ = power n (6 * Table.modulus v + 60000) := by
      unfold powMod power
      rw [mul_comm, ← Real.rpow_add_of_nonneg (by positivity) (by positivity)
        (by positivity), Nat.cast_add, add_div]
    _ ≤ powMod n w := power_mono hn h

theorem primes_exist (hn : 1 ≤ n) (hg : 16 ≤ power n 60000) :
    ∃ p : Table.Role → ℕ, Primes n p := by
  have get (a : ℕ) := Nat.exists_prime_lt_and_le_two_mul (max 1 a) (by omega)
  choose f hf using get
  let p (v : Table.Role) := f ⌈powMod n v⌉₊
  have low (v : Table.Role) : powMod n v ≤ (p v:ℝ) := by
    apply (Nat.le_ceil _).trans
    exact Nat.cast_le.mpr ((le_max_right _ _).trans (hf _).2.1.le)
  have high (v : Table.Role) : (p v:ℝ) ≤ 4 * powMod n v := by
    have hp : 1 ≤ powMod n v :=
      Real.one_le_rpow (by exact_mod_cast hn : 1 ≤ (n:ℝ)) (by positivity)
    have hm : 1 ≤ ⌈powMod n v⌉₊ := by exact_mod_cast hp.trans (Nat.le_ceil _)
    have hb : p v ≤ 2 * ⌈powMod n v⌉₊ := by
      simpa only [p,max_eq_right hm] using (hf ⌈powMod n v⌉₊).2.2
    have ha : (p v:ℝ) ≤ 2 * (⌈powMod n v⌉₊:ℝ) := by exact_mod_cast hb
    linarith only [hp,ha,Nat.ceil_lt_add_one (zero_le_one.trans hp)]
  refine ⟨p,fun v => (hf ⌈powMod n v⌉₊).1,low,high,fun v w => ⟨?_,?_⟩⟩
  · intro he
    simp only [p,powMod,Table.same_mod v w he]
  · intro he
    by_contra hne
    rcases modulus_gap v w hne with hh|hh
    · have hh' := (high v).trans_lt (mod_disjoint hn hg v w hh)
      exact (hh'.trans_le (low w)).ne (congrArg Nat.cast he)
    · have hh' := (high w).trans_lt (mod_disjoint hn hg w v hh)
      exact (hh'.trans_le (low v)).ne (congrArg Nat.cast he.symm)

theorem mesh_prime (n : ℕ) : ∃ M : ℕ, M.Prime ∧ n^12 ≤ M := by
  obtain ⟨M,hp,hq⟩ := Nat.exists_infinite_primes (n^12)
  exact ⟨M,hq,hp⟩

end NTL157.Tune

#print axioms NTL157.Tune.modulus_gap
#print axioms NTL157.Tune.mod_disjoint
#print axioms NTL157.Tune.primes_exist
#print axioms NTL157.Tune.mesh_prime
