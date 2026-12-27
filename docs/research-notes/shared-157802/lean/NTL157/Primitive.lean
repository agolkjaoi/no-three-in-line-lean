import Mathlib.Algebra.BigOperators.Fin
import Mathlib.Data.Int.GCD
import Mathlib.Data.ZMod.Basic
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Ring

/-!
# Primitive directions for the four-point count

A Bézout witness turns the zero-minor condition into an integral
multiple, even when the primitive vector has zero coordinates. Separating
the positive scale also preserves the good residue conditions.
-/

set_option autoImplicit false
namespace NTL157.Primitive

/-- The coordinates of a primitive vector generate the unit ideal. -/
def prim (r : Fin 3 → ℤ) : Prop := ∃ a : Fin 3 → ℤ, ∑ i, a i * r i = 1

/-- Vanishing pairwise minors imply proportionality with an integer scalar. -/
theorem parallel {r s : Fin 3 → ℤ} (hr : prim r)
    (hs : ∀ i j, r i * s j = r j * s i) : ∃ k : ℤ, ∀ i, s i = k * r i := by
  obtain ⟨a,ha⟩ := hr
  refine ⟨∑ j, a j * s j, fun i => ?_⟩
  calc
    s i = (∑ j, a j * r j) * s i := by rw [ha, one_mul]
    _ = _ := by
      rw [Finset.sum_mul, Finset.sum_mul]
      refine Finset.sum_congr rfl (fun j _ => ?_)
      rw [mul_assoc, hs j i, mul_comm (r i), ← mul_assoc]

/-- The common gcd both divides all three coordinates and is attained as
an integral linear combination. This includes the zero vector. -/
theorem bezout (d : Fin 3 → ℤ) : ∃ (g : ℕ) (a : Fin 3 → ℤ),
    (∀ i, (g : ℤ) ∣ d i) ∧ ∑ i, a i * d i = (g : ℤ) := by
  let h := Int.gcd (d 0) (d 1)
  let g := Int.gcd (h : ℤ) (d 2)
  have hg : (g : ℤ) ∣ (h : ℤ) := Int.gcd_dvd_left _ _
  have h0 : (g : ℤ) ∣ d 0 := hg.trans (Int.gcd_dvd_left _ _)
  have h1 : (g : ℤ) ∣ d 1 := hg.trans (Int.gcd_dvd_right _ _)
  have h2 : (g : ℤ) ∣ d 2 := Int.gcd_dvd_right _ _
  obtain ⟨u,v,huv⟩ := (Int.gcd_dvd_iff (a := d 0) (b := d 1)).mp (dvd_refl h)
  obtain ⟨x,y,hxy⟩ := (Int.gcd_dvd_iff (a := h) (b := d 2)).mp (dvd_refl g)
  refine ⟨g, fun i => if i = 0 then u*x else if i = 1 then v*x else y, ?_, ?_⟩
  · intro i
    fin_cases i
    · exact h0
    · exact h1
    · exact h2
  · rw [Fin.sum_univ_three]
    change u*x*d 0 + v*x*d 1 + y*d 2 = (g : ℤ)
    rw [hxy, huv]
    ring

/-- Factor a nonzero displacement into a positive scale and a primitive
direction. The sign remains in the direction. -/
theorem factor {d : Fin 3 → ℤ} (hd : d ≠ 0) :
    ∃ (g : ℕ) (r : Fin 3 → ℤ), 0 < g ∧ prim r ∧ ∀ i, d i = (g : ℤ)*r i := by
  obtain ⟨g,a,hg,ha⟩ := bezout d
  choose r hr using hg
  have hp : (g : ℤ) ≠ 0 := by
    intro h
    apply hd
    funext i
    rw [hr, h, zero_mul, Pi.zero_apply]
  refine ⟨g, r, Nat.pos_of_ne_zero (fun h => hp (by rw [h, Nat.cast_zero])), ⟨a, ?_⟩, hr⟩
  apply mul_left_cancel₀ hp
  rw [mul_one, Finset.mul_sum]
  refine Eq.trans ?_ ha
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [hr, mul_left_comm]

/-- Projecting a scaled vector modulo p preserves nonvanishing and
distinctness when the input displacement has these properties. No
primality assumption is needed for this implication. -/
theorem residues {p g : ℕ} {d r : Fin 3 → ℤ}
    (hd : ∀ i, d i = (g : ℤ)*r i)
    (hn : ∀ i, (d i : ZMod p) ≠ 0)
    (hi : Function.Injective (fun i => (d i : ZMod p))) :
    ¬ p ∣ g ∧ (∀ i, (r i : ZMod p) ≠ 0) ∧ Function.Injective (fun i => (r i : ZMod p)) := by
  have hm (i : Fin 3) : (d i : ZMod p) = (g : ZMod p) * (r i : ZMod p) := by
    rw [hd, Int.cast_mul, Int.cast_natCast]
  refine ⟨?_, ?_, ?_⟩
  · intro h
    apply hn 0
    rw [hm, (ZMod.natCast_eq_zero_iff g p).mpr h, zero_mul]
  · intro i h
    apply hn i
    rw [hm, h, mul_zero]
  · intro i j h
    apply hi
    change (d i : ZMod p) = (d j : ZMod p)
    change (r i : ZMod p) = (r j : ZMod p) at h
    rw [hm, hm, h]

/-- Primitive coordinates for the case of four distinct residues, with
the first point translated to zero. -/
theorem factor_residues {p : ℕ} {d : Fin 3 → ℤ}
    (hn : ∀ i, (d i : ZMod p) ≠ 0)
    (hi : Function.Injective (fun i => (d i : ZMod p))) :
    ∃ (g : ℕ) (r : Fin 3 → ℤ), 0 < g ∧ prim r ∧ (∀ i, d i = (g : ℤ)*r i) ∧
      ¬ p ∣ g ∧ (∀ i, (r i : ZMod p) ≠ 0) ∧ Function.Injective (fun i => (r i : ZMod p)) := by
  have hd : d ≠ 0 := by
    intro h
    exact hn 0 (by rw [h, Pi.zero_apply, Int.cast_zero])
  obtain ⟨g,r,hg,hr,he⟩ := factor hd
  exact ⟨g,r,hg,hr,he,residues he hn hi⟩

end NTL157.Primitive

#print axioms NTL157.Primitive.parallel
#print axioms NTL157.Primitive.bezout
#print axioms NTL157.Primitive.factor
#print axioms NTL157.Primitive.residues
#print axioms NTL157.Primitive.factor_residues
