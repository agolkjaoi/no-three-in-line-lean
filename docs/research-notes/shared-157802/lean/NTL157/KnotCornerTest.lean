import NTL157.KnotClock
import NTL157.KnotBands

/-! A finite comparison for the shared late clock. Comparing encoded
digits avoids negative numbers and any real arithmetic in the kernel
computation. All four corners of every cell are checked together. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open NoThreeLine

def allBelow (n : ℕ) (f : ℕ → Bool) : Bool :=
  Nat.rec (motive := fun _ => Bool) true (fun i b => b && f i) n

theorem allBelow_sound (n : ℕ) (f : ℕ → Bool) (h : allBelow n f = true) :
    ∀ i < n, f i = true := by
  induction n with
  | zero => intro i hi; omega
  | succ n ih =>
    change (allBelow n f && f n) = true at h
    obtain ⟨h₁,h₂⟩ := Bool.and_eq_true_iff.mp h
    intro i hi
    rcases (Nat.le_of_lt_succ hi).eq_or_lt with rfl | h'
    · exact h₂
    · exact ih h₁ i h'

def sampleTick (w : List ℕ) (x y : ℕ) := digit (2^49) (w.getD x 0) y

def allFour (x y : ℕ) (f : ℕ → ℕ → Bool) :=
  f x y && f x (y+1) && f (x+1) y && f (x+1) (y+1)

def encodedCut : ℕ := 2^48+978000000000

def bothHigh (F : Fields) (x y : ℕ) : Bool :=
  decide (encodedCut ≤ sampleTick F.T x y) && decide (encodedCut ≤ sampleTick F.S x y)

def sameTicks (F : Fields) (x y : ℕ) : Bool :=
  sampleTick F.T x y == sampleTick F.S x y

def testCorners (F : Fields) : Bool :=
  allBelow 160 fun i => allBelow 160 fun j =>
    allFour i j (sameTicks F) || allFour i j (bothHigh F)

set_option maxRecDepth 5000 in
set_option maxHeartbeats 6000000 in
theorem table_test : testCorners fields = true := by decide +kernel

theorem allFour_sound (x y : ℕ) (f : ℕ → ℕ → Bool) (h : allFour x y f = true)
    (a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) : f (x+a) (y+b) = true := by
  simp only [allFour,Bool.and_eq_true_iff] at h
  rcases (show a = 0 ∨ a = 1 by omega) with rfl|rfl <;>
    rcases (show b = 0 ∨ b = 1 by omega) with rfl|rfl
  · exact h.1.1.1
  · exact h.1.1.2
  · exact h.1.2
  · exact h.2

theorem high_tick (f : List ℕ) (x y : ℕ) (h : encodedCut ≤ sampleTick f x y) :
    cut 0 ≤ tickAt f x y := by
  have he : ((2:ℝ)^48+978000000000) ≤ (sampleTick f x y:ℝ) := by
    unfold encodedCut at h
    exact_mod_cast h
  change cut 0 ≤ (sampleTick f x y:ℝ) - 2^48
  rw [le_sub_iff_add_le,show cut 0 = 978000000000 by simp [cut],add_comm]
  exact he

end NTL157.Knot

#print axioms NTL157.Knot.allBelow_sound
#print axioms NTL157.Knot.table_test
#print axioms NTL157.Knot.allFour_sound
#print axioms NTL157.Knot.high_tick
