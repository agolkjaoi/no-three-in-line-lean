import NTL157.TunePowerBase

/-! The same discount satisfies the short and shift comparisons.
The larger tick count of a predecessor pair uses the smaller exponent.
This argument works with rounded widths that need not be monotone. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune
open Table

theorem powers {n M X Y V : ℕ} {v i j : Table.Role} (hn : 1 ≤ n)
    (hv : Window n M V v) (hi : Window n M X i) (hj : Window n M Y j) :
    Powers M (max X Y) V (Table.group v+1) (Table.group i+1) (Table.group j+1)
      (powDiscount n v i j) := by
  have p := hv.bracket
  have q := hi.bracket.pair hj.bracket hn
  rw [show min (6*width i) (6*width j) = 6*min (width i) (width j) by omega] at q
  have hs := short_cases v i j
  have ht := shift_cases v i j
  dsimp only at hs ht
  change Powers _ _ _ _ _ _ (power n (discount v i j))
  constructor
  · intro hij hvi
    have h₁ := Nat.add_right_cancel hij
    have h₂ := (Nat.add_right_cancel hvi).symm
    rw [if_pos h₁,if_pos h₂] at hs
    have h₃ := q.upper hn
      (show 1 * discount v i j ≤ 6 * min (width i) (width j) by omega)
    have h₄ := p.upper hn (show 1 * discount v i j ≤ 6 * width v by omega)
    rw [pow_one] at h₃ h₄
    rw [mul_add]
    linarith only [h₃,h₄]
  · intro hij hvi
    have h₁ := Nat.add_right_cancel hij
    have h₂ : group i ≠ group v := fun e => hvi (congrArg (· + 1) e.symm)
    rw [if_pos h₁,if_neg h₂] at hs
    exact q.upper hn hs.le
  · intro hij
    have h₁ : group i ≠ group j := fun e => hij (congrArg (· + 1) e)
    rw [if_neg h₁] at hs
    rcases hs with h|h
    · exact .inl (q.upper hn h.le)
    · right
      rw [mul_add]
      have h₃ := q.upper hn (h.le.trans (min_le_right _ _))
      have h₄ := p.upper hn (h.le.trans (min_le_left _ _))
      linarith only [h₃,h₄]
  · intro hij hvi
    have h₁ := Nat.add_right_cancel hij
    have h₂ := (Nat.add_right_cancel hvi).symm
    rw [if_pos (And.intro h₁ h₂)] at ht
    rcases ht with h|⟨he,_,hle⟩
    · left
      rw [h]
      exact q.1
    · right
      rw [he]
      exact ⟨p.1,p.2,q.lower hn hle⟩
  · intro hu
    have h₁ : ¬(group i = group j ∧ group i = group v) := fun h =>
      hu ⟨congrArg (· + 1) h.1,congrArg (· + 1) h.2.symm⟩
    rw [if_neg h₁] at ht
    rcases ht with he|⟨hne,_,h₃,h₄⟩
    · exact .inl (q.lower hn he.ge)
    · exact .inr ⟨fun h => hne (Nat.add_right_cancel h),q.lower hn h₃,p.lower hn h₄⟩

end NTL157.Tune

#print axioms NTL157.Tune.powers
