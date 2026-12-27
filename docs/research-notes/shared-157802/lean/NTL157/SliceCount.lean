import NTL157.Stride
import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Int.GCD
import Mathlib.Tactic.LinearCombination

/-!
# Four-residue count with one coordinate fixed

Eliminating the second coordinate gives at most two possible residues for
the first. In each residue class, multiplying the first coordinate by the
gcd of the two free coefficients makes its spacing a multiple of p * |b|.
This form of the spacing avoids division of signed coefficients.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.SliceCount

open Finset

section Polynomial

variable {K : Type*} [Field K]

private theorem eliminate {a b c x y z : K} (hl : a*x + b*y + c*z = 0)
    (hq : a*x^2 + b*y^2 + c*z^2 = 0) :
    a*(a+b)*x^2 + 2*a*c*z*x + c*(c+b)*z^2 = 0 := by
  calc
    _ = b * (a*x^2 + b*y^2 + c*z^2) + (a*x + b*y + c*z)*(a*x - b*y + c*z) := by ring
    _ = 0 := by rw [hl, hq, mul_zero, zero_mul, add_zero]

/-- The quadratic coefficient can vanish. A nonzero linear coefficient
still rules out three distinct roots. -/
private theorem two_roots (T : Finset K) {A D C : K} (hd : D ≠ 0)
    (h : ∀ x ∈ T, A*x^2 + D*x + C = 0) : T.card ≤ 2 := by
  have secant (x y : K) (hx : x ∈ T) (hy : y ∈ T) (hne : x ≠ y) :
      A*(x+y) + D = 0 := by
    apply (mul_eq_zero.mp (show (x-y)*(A*(x+y) + D) = 0 from ?_)).resolve_left
      (sub_ne_zero.mpr hne)
    calc
      _ = (A*x^2 + D*x + C) - (A*y^2 + D*y + C) := by ring
      _ = 0 := by rw [h x hx, h y hy, sub_zero]
  by_contra! ht
  obtain ⟨x,y,z,hx,hy,hz,hxy,hxz,hyz⟩ := two_lt_card_iff.mp ht
  have h₁ := secant x y hx hy hxy
  have h₂ := secant x z hx hz hxz
  have hA : A*(y-z) = 0 := by
    calc
      _ = (A*(x+y) + D) - (A*(x+z) + D) := by ring
      _ = 0 := by rw [h₁, h₂, sub_zero]
  rw [(mul_eq_zero.mp hA).resolve_right (sub_ne_zero.mpr hyz), zero_mul, zero_add] at h₁
  exact hd h₁

end Polynomial

variable {p B : ℕ} [Fact p.Prime] {a b c z : ℤ}

/-- In a single residue class, gcd(a,b) times a first-coordinate
difference vanishes modulo p |b|. -/
private theorem spacing {x y : ℤ × ℤ} (hb : (b : ZMod p) ≠ 0)
    (hl : a*x.1 + b*x.2 = a*y.1 + b*y.2) (hr : (x.1 : ZMod p) = y.1) :
    ((p*b.natAbs : ℕ) : ℤ) ∣ (Int.gcd a b : ℤ)*(y.1-x.1) := by
  have hpb : p.Coprime b.natAbs := by
    apply (Nat.Prime.coprime_iff_not_dvd (Fact.out : p.Prime)).mpr
    intro hd
    apply hb
    rw [ZMod.intCast_zmod_eq_zero_iff_dvd, ← Int.natAbs_dvd_natAbs]
    simpa using hd
  have hp : (p : ℤ) ∣ (Int.gcd a b : ℤ)*(y.1-x.1) :=
    dvd_mul_of_dvd_right ((ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp hr) _
  have hv : b ∣ (Int.gcd a b : ℤ)*(y.1-x.1) := by
    rw [Int.gcd_eq_gcd_ab]
    refine ⟨Int.gcdA a b * (x.2-y.2) + Int.gcdB a b * (y.1-x.1), ?_⟩
    linear_combination -(Int.gcdA a b) * hl
  rw [← Int.natAbs_dvd_natAbs, Int.natAbs_natCast]
  rw [← Int.natAbs_dvd_natAbs, Int.natAbs_natCast] at hp
  exact hpb.mul_dvd_of_dvd_of_dvd hp (Int.natAbs_dvd_natAbs.mpr hv)

/-- Quantize the scaled first coordinate into consecutive blocks of
length p |b|. The residue and the block determine the pair uniquely. -/
private theorem blocks (hb : (b : ZMod p) ≠ 0) (S : Finset (ℤ × ℤ))
    (h : ∀ q ∈ S, q.1.natAbs ≤ B ∧ a*q.1 + b*q.2 + c*z = 0)
    (hr : (S.image (fun q => (q.1 : ZMod p))).card ≤ 2) :
    S.card * (p*b.natAbs) ≤ 2 * (2*B*Int.gcd a b + p*b.natAbs) := by
  have hb₀ : b ≠ 0 := by intro he; simp [he] at hb
  let g := Int.gcd a b
  let m := p*b.natAbs
  let n (q : ℤ × ℤ) := ((B : ℤ) + q.1).toNat * g
  have hg : 0 < g := Nat.gcd_pos_of_pos_right _ (Int.natAbs_pos.mpr hb₀)
  have hn (q : ℤ × ℤ) (hq : q ∈ S) : (n q : ℤ) = (B + q.1) * (g : ℤ) := by
    have hq' := (h q hq).1
    unfold n
    rw [Nat.cast_mul, Int.toNat_of_nonneg (by omega)]
  let T := S.image (fun q => (q.1 : ZMod p))
  let index (q : ℤ × ℤ) := ((q.1 : ZMod p), n q / m)
  have hc : S.card ≤ (T ×ˢ range (2*B*g/m + 1)).card := by
    apply card_le_card_of_injOn index
    · intro q hq
      have hq' := (h q hq).1
      refine mem_product.mpr ⟨mem_image_of_mem _ hq, mem_range.mpr (Nat.lt_succ_of_le ?_)⟩
      exact Nat.div_le_div_right (Nat.mul_le_mul_right g (by omega : ((B : ℤ) + q.1).toNat ≤ 2*B))
    · intro x hx y hy he
      obtain ⟨hr', hd⟩ := Prod.mk.inj he
      have hl : a*x.1 + b*x.2 = a*y.1 + b*y.2 := by
        linarith only [(h x hx).2, (h y hy).2]
      have he' : n x % m = n y % m := by
        apply Nat.modEq_iff_dvd.mpr
        rw [hn x hx, hn y hy, show (B + y.1)*(g : ℤ) - (B + x.1)*(g : ℤ) =
          (g : ℤ)*(y.1-x.1) by ring]
        exact spacing hb hl hr'
      have hn' : n x = n y := by
        calc
          _ = n x % m + m * (n x / m) := (Nat.mod_add_div _ _).symm
          _ = n y := by rw [he', hd, Nat.mod_add_div]
      have hi : (n x : ℤ) = (n y : ℤ) := by exact_mod_cast hn'
      rw [hn x hx, hn y hy] at hi
      have hx₁ : x.1 = y.1 :=
        add_left_cancel (mul_right_cancel₀ (show (g : ℤ) ≠ 0 by positivity) hi)
      rw [hx₁] at hl
      exact Prod.ext hx₁ (mul_left_cancel₀ hb₀ (add_left_cancel hl))
  rw [card_product, card_range] at hc
  have hc' : S.card ≤ 2*(2*B*g/m + 1) := hc.trans (Nat.mul_le_mul_right _ hr)
  apply (Nat.mul_le_mul_right m hc').trans
  rw [Nat.mul_assoc 2 (_ + 1), Nat.add_mul, Nat.one_mul]
  exact Nat.mul_le_mul_left 2 (Nat.add_le_add_right (Nat.div_mul_le_self _ _) m)

/-- With the third coordinate fixed and nonzero modulo an odd prime, the
linear and quadratic conditions cost at most two progressions. The
larger free coefficient is b. No bounds on the second coordinate are needed. -/
theorem bound (hp : 2 < p)
    (ha : (a : ZMod p) ≠ 0) (hb : (b : ZMod p) ≠ 0)
    (hc : (c : ZMod p) ≠ 0) (hz : (z : ZMod p) ≠ 0)
    (hab : a.natAbs ≤ b.natAbs) (S : Finset (ℤ × ℤ))
    (h : ∀ q ∈ S, q.1.natAbs ≤ B ∧ a*q.1 + b*q.2 + c*z = 0 ∧
      (a : ZMod p)*(q.1 : ZMod p)^2 + (b : ZMod p)*(q.2 : ZMod p)^2 +
      (c : ZMod p)*(z : ZMod p)^2 = 0) :
    (S.card : ℝ) ≤ 2 + (4*B/(p : ℝ))*Stride.weight a b := by
  have h₂ : (2 : ZMod p) ≠ 0 := by
    have hn : ((2 : ℕ) : ZMod p) ≠ 0 :=
      fun he => hp.not_ge (Nat.le_of_dvd (by decide) ((ZMod.natCast_eq_zero_iff _ _).mp he))
    simpa using hn
  have hr : (S.image (fun q => (q.1 : ZMod p))).card ≤ 2 := by
    apply two_roots _ (A := (a : ZMod p)*(a+b : ZMod p))
      (C := (c : ZMod p)*(c+b : ZMod p)*(z : ZMod p)^2)
      (mul_ne_zero (mul_ne_zero (mul_ne_zero h₂ ha) hc) hz)
    intro x hx
    obtain ⟨q, hq, rfl⟩ := mem_image.mp hx
    apply eliminate _ (h q hq).2.2
    simpa using congrArg (fun n : ℤ => (n : ZMod p)) (h q hq).2.1
  have hN := blocks (B := B) (a := a) (c := c) (z := z) hb S
    (fun q hq => ⟨(h q hq).1, (h q hq).2.1⟩) hr
  have hR : (S.card : ℝ) * (p*(b.natAbs : ℝ)) ≤
      2 * (2*B*(Nat.gcd a.natAbs b.natAbs : ℝ) + p*(b.natAbs : ℝ)) := by
    exact_mod_cast hN
  have hb₀ : 0 < b.natAbs := Int.natAbs_pos.mpr (by intro he; simp [he] at hb)
  have hp₀ : 0 < p := by omega
  rw [Stride.weight, max_eq_right hab]
  field_simp
  linarith only [hR]

#print axioms bound

end NTL157.SliceCount
