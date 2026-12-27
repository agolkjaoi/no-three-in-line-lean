import NTL157.PartnerCount

/-!
# D4. Small displacement boxes

In a box of radius H < p, fixing one coordinate of a vector parallel
to a given nonzero residue determines the other coordinate modulo p.
The interval [-H,H] then gives at most two representatives.
-/

set_option autoImplicit false
namespace NTL157.Partner
open Finset

private theorem count {p H : ℕ} (hp : H < p) (S : Finset (ℤ × ℤ))
    (a b : ℤ × ℤ → ℤ) (hab : ∀ j k, a j = a k → b j = b k → j = k)
    (hs : ∀ j ∈ S, |a j| ≤ H ∧ |b j| ≤ H)
    (hr : ∀ j ∈ S, ∀ k ∈ S, a j = a k → (b j : ZMod p) = b k) :
    S.card ≤ 2*(2*H+1) := by
  have hc : S.card ≤ (range 2 ×ˢ range (2*H+1)).card := by
    apply card_le_card_of_injOn (fun j => (block H p (b j), ((H : ℤ)+a j).toNat))
    · intro j hj
      obtain ⟨hx, hy⟩ := hs j hj
      have hl := abs_le.mp hx
      have hb := block_bound p hy
      have hd : 2*H/p < 2 := (Nat.div_lt_iff_lt_mul (by omega : 0 < p)).mpr (by omega)
      exact mem_product.mpr ⟨mem_range.mpr (by dsimp; omega), mem_range.mpr (by dsimp; omega)⟩
    · intro j hj k hk he
      obtain ⟨h₁,h₂⟩ := Prod.mk.inj he
      have hl := abs_le.mp (hs j hj).1
      have hl' := abs_le.mp (hs k hk).1
      have ha : a j = a k := by omega
      exact hab j k ha (block_inj (hs j hj).2 (hs k hk).2 (hr j hj k hk ha) h₁)
  simpa only [card_product, card_range] using hc

/-- The sharper count uses two blocks rather than three. -/
theorem small_two {p H : ℕ} [Fact p.Prime] (hp : H < p) (I : Finset (ℤ × ℤ))
    (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H) (v : ZMod p × ZMod p) (hv : v ≠ 0) :
    (I.filter fun j => Excess.det ((j.1 : ZMod p),(j.2 : ZMod p)) v = 0).card ≤
      2*(2*H+1) := by
  let S := I.filter fun j => Excess.det ((j.1 : ZMod p),(j.2 : ZMod p)) v = 0
  have hd (j : ℤ × ℤ) (hj : j ∈ S) : (j.1 : ZMod p)*v.2 = (j.2 : ZMod p)*v.1 :=
    sub_eq_zero.mp (mem_filter.mp hj).2
  by_cases h : v.1 = 0
  · have hn : v.2 ≠ 0 := fun he => hv (Prod.ext h he)
    refine count hp S Prod.snd Prod.fst (fun _ _ h₁ h₂ => Prod.ext h₂ h₁)
      (fun j hj => (hI j (mem_filter.mp hj).1).symm) ?_
    intro j hj k hk he
    apply mul_right_cancel₀ hn
    rw [hd j hj, hd k hk, he]
  · refine count hp S Prod.fst Prod.snd (fun _ _ h₁ h₂ => Prod.ext h₁ h₂)
      (fun j hj => hI j (mem_filter.mp hj).1) ?_
    intro j hj k hk he
    apply mul_right_cancel₀ h
    rw [← hd j hj, ← hd k hk, he]

/-- Bound in the normalization of the common parallel-row estimate. -/
theorem small {p H : ℕ} [Fact p.Prime] (hp : H < p) (I : Finset (ℤ × ℤ))
    (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H) (v : ZMod p × ZMod p) (hv : v ≠ 0) :
    (I.filter fun j => Excess.det ((j.1 : ZMod p),(j.2 : ZMod p)) v = 0).card ≤
      3*(2*H+1) :=
  (small_two hp I hI v hv).trans (Nat.mul_le_mul_right _ (by decide : 2 ≤ 3))

end NTL157.Partner

#print axioms NTL157.Partner.small_two
#print axioms NTL157.Partner.small
