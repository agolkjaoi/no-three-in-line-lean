import NTL157.Excess
import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Finset.Prod
import Mathlib.Tactic.Positivity

/-!
# D4. Counting residue representatives in the displacement box

For a fixed residue, the block of length p containing H+x uniquely
determines the integer x in the closed interval [-H,H]. Use both
blocks for a fixed vector residue when H ≥ p.
-/

set_option autoImplicit false
namespace NTL157.Partner
open Finset

def block (H p : ℕ) (x : ℤ) : ℕ := ((H : ℤ)+x).toNat / p

theorem block_bound {H : ℕ} (p : ℕ) {x : ℤ} (hx : |x| ≤ H) :
    block H p x < 2*H/p+1 := by
  have hl := abs_le.mp hx
  exact Nat.lt_succ_of_le (Nat.div_le_div_right (by omega))

theorem block_inj {H p : ℕ} {x y : ℤ} (hx : |x| ≤ H) (hy : |y| ≤ H)
    (hr : (x : ZMod p) = y) (hb : block H p x = block H p y) : x = y := by
  have hl := abs_le.mp hx
  have hl' := abs_le.mp hy
  let n (z : ℤ) := ((H : ℤ)+z).toNat
  have he : n x % p = n y % p := by
    apply Nat.modEq_iff_dvd.mpr
    unfold n
    rw [Int.toNat_of_nonneg (by omega), Int.toNat_of_nonneg (by omega),
      show (H : ℤ)+y-(H+x) = y-x by omega]
    exact (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp hr
  change n x / p = n y / p at hb
  have he' : n x = n y := by
    calc
      _ = n x % p + p*(n x / p) := (Nat.mod_add_div _ _).symm
      _ = n y := by rw [he, hb, Nat.mod_add_div]
  unfold n at he'
  omega

/-- The displacement set may be an arbitrary subset of the closed box. -/
theorem fibre {p H : ℕ} [Fact p.Prime] (hp : p ≤ H) (I : Finset (ℤ × ℤ))
    (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H) (v : ZMod p × ZMod p) :
    (((I.filter fun j => ((j.1 : ZMod p),(j.2 : ZMod p)) = v).card : ℕ) : ℝ) ≤
      9*((H : ℝ)/p)^2 := by
  let S := I.filter fun j => ((j.1 : ZMod p),(j.2 : ZMod p)) = v
  let L := 2*H/p+1
  have hc : S.card ≤ (range L ×ˢ range L).card := by
    apply card_le_card_of_injOn (fun j : ℤ × ℤ => (block H p j.1, block H p j.2))
    · intro j hj
      obtain ⟨hx,hy⟩ := hI j (mem_filter.mp hj).1
      exact mem_product.mpr ⟨mem_range.mpr (block_bound p hx), mem_range.mpr (block_bound p hy)⟩
    · intro j hj k hk he
      obtain ⟨h₁,h₂⟩ := Prod.mk.inj he
      obtain ⟨hj',hjv⟩ := mem_filter.mp hj
      obtain ⟨hk',hkv⟩ := mem_filter.mp hk
      obtain ⟨r₁,r₂⟩ := Prod.mk.inj (hjv.trans hkv.symm)
      exact Prod.ext (block_inj (hI j hj').1 (hI k hk').1 r₁ h₁)
        (block_inj (hI j hj').2 (hI k hk').2 r₂ h₂)
  rw [card_product, card_range, ← sq] at hc
  have hl : L*p ≤ 3*H := by
    unfold L
    rw [Nat.add_mul, Nat.one_mul]
    have := Nat.div_mul_le_self (2*H) p
    omega
  have hp' : (0 : ℝ) < p := by exact_mod_cast (Fact.out : p.Prime).pos
  have hb : (L : ℝ) ≤ 3*H/p := by
    rw [le_div_iff₀ hp']
    exact_mod_cast hl
  calc
    (S.card : ℝ) ≤ (L : ℝ)^2 := by exact_mod_cast hc
    _ ≤ (3*H/(p : ℝ))^2 := pow_le_pow_left₀ (by positivity) hb _
    _ = _ := by ring

end NTL157.Partner

#print axioms NTL157.Partner.block_bound
#print axioms NTL157.Partner.block_inj
#print axioms NTL157.Partner.fibre
