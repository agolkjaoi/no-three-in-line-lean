import Mathlib.Algebra.BigOperators.Fin
import NTL157.Anisotropic
import Mathlib.Algebra.Field.ZMod
import Mathlib.Data.Fin.VecNotation
import Mathlib.Tactic.FinCases
import Mathlib.Tactic.Positivity

/-!
D3, four distinct residues. Keep only the vector of integer lifts s.
We absorb the integer part of p*u into s, removing a separate time bin.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset

abbrev Ix := Fin 3
abbrev Vec := Ix → ℤ

def cross (r s : Vec) : Vec :=
  ![r 1 * s 2 - r 2 * s 1, r 2 * s 0 - r 0 * s 2, r 0 * s 1 - r 1 * s 0]

structure Distinct (p : ℕ) (r : Vec) : Prop where
  nz : ∀ i, (r i : ZMod p) ≠ 0
  ne : ∀ i j, i ≠ j → (r i : ZMod p) ≠ (r j : ZMod p)

structure Height (r : Vec) (B : ℕ) : Prop where
  box : ∀ i, (r i).natAbs ≤ B
  top : ∃ i, (r i).natAbs = B

/-- The two relations used for the table-specific count. -/
structure Normal (p B K : ℕ) (r l : Vec) : Prop where
  height : Height r B
  nonzero : ∀ i, (r i : ZMod p) ≠ 0
  units : ∀ i, (l i : ZMod p) ≠ 0
  short : ∀ i, (l i).natAbs ≤ K
  linear : ∑ i, l i * r i = 0
  square : ∑ i, (l i : ZMod p) * (r i : ZMod p)^2 = 0

/-- absError is the full width after subtracting the pivot residual. -/
structure Tube (p : ℕ) (r s : Vec) (σ : ZMod p) (u absError : ℝ) : Prop where
  close : ∀ i, |(p:ℝ) * u * (r i:ℝ) - s i| ≤ absError
  residue : ∀ i, (s i : ZMod p) = σ * (r i:ZMod p)^2

variable {p B K : ℕ} {r s w : Vec} {σ τ : ZMod p} {u v e : ℝ}

theorem cross_eq (h : cross r s = cross r w) (i j : Ix) :
    r i * (s j - w j) = r j * (s i - w i) := by
  have h0 : r 1*s 2 - r 2*s 1 = r 1*w 2 - r 2*w 1 := congrFun h 0
  have h1 : r 2*s 0 - r 0*s 2 = r 2*w 0 - r 0*w 2 := congrFun h 1
  have h2 : r 0*s 1 - r 1*s 0 = r 0*w 1 - r 1*w 0 := congrFun h 2
  fin_cases i <;> fin_cases j <;> norm_num <;> linarith!

theorem det_bound (hr : Height r B) (hs : Tube p r s σ u e) (i j : Ix) :
    ((r i*s j - r j*s i).natAbs:ℝ) ≤ 2*B*e := by
  have b (i : Ix) : |(r i:ℝ)| ≤ B := by
    have h : ((r i).natAbs:ℝ) ≤ B := by exact_mod_cast hr.box i
    rwa [Nat.cast_natAbs, Int.cast_abs] at h
  have f (i j : Ix) : |(r i:ℝ) * (p * u * (r j:ℝ) - s j)| ≤ B*e := by
    rw [abs_mul]
    exact mul_le_mul (b i) (hs.close j) (abs_nonneg _) (Nat.cast_nonneg _)
  rw [Nat.cast_natAbs, Int.cast_abs, Int.cast_sub, Int.cast_mul, Int.cast_mul]
  rw [show (r i:ℝ) * s j - (r j:ℝ) * s i =
      (r j:ℝ) * (p * u * r i - s i) - (r i:ℝ) * (p * u * r j - s j) by ring]
  apply (abs_sub _ _).trans
  linarith only [f j i, f i j]

theorem det_mod (hs : Tube p r s σ u e) (i j : Ix) :
    ((r i*s j - r j*s i : ℤ) : ZMod p) =
      σ * r i * r j * ((r j:ZMod p) - r i) := by
  rw [Int.cast_sub, Int.cast_mul, Int.cast_mul, hs.residue, hs.residue]
  ring

variable [Fact p.Prime]

theorem det_nz (hr : Distinct p r) (hs : Tube p r s σ u e) (hσ : σ ≠ 0)
    {i j : Ix} (hij : i ≠ j) : ((r i*s j - r j*s i:ℤ):ZMod p) ≠ 0 := by
  rw [det_mod hs]
  exact mul_ne_zero (mul_ne_zero (mul_ne_zero hσ (hr.nz i)) (hr.nz j))
    (sub_ne_zero.mpr (hr.ne j i hij.symm))

theorem sigma_unique (hr : Distinct p r)
    (hs : Tube p r s σ u e) (hw : Tube p r w τ v e)
    (he : cross r s = cross r w) : σ = τ := by
  have h : r 0*s 1 - r 1*s 0 = r 0*w 1 - r 1*w 0 := congrFun he 2
  have h' := congrArg (fun z : ℤ => (z:ZMod p)) h
  rw [det_mod hs, det_mod hw] at h'
  exact mul_right_cancel₀ (hr.nz 0) (mul_right_cancel₀ (hr.nz 1)
    (mul_right_cancel₀ (sub_ne_zero.mpr (hr.ne 1 0 (by decide))) h'))

theorem normal (hr : Distinct p r) (hb : Height r B) (hs : Tube p r s σ u e)
    (hσ : σ ≠ 0) (hk : ∀ n : ℕ, (n:ℝ) ≤ 2*B*e → n ≤ K) :
    Normal p B K r (cross r s) := by
  refine ⟨hb, hr.nz, ?_, ?_, ?_, ?_⟩
  · intro i
    fin_cases i
    · exact det_nz hr hs hσ (i := 1) (j := 2) (by decide)
    · exact det_nz hr hs hσ (i := 2) (j := 0) (by decide)
    · exact det_nz hr hs hσ (i := 0) (j := 1) (by decide)
  · intro i
    apply hk
    fin_cases i
    · exact det_bound hb hs 1 2
    · exact det_bound hb hs 2 0
    · exact det_bound hb hs 0 1
  · rw [Fin.sum_univ_three]
    simp [cross]
    ring
  · rw [Fin.sum_univ_three]
    simp [cross, hs.residue]
    ring

end NTL157.Four
#print axioms NTL157.Four.cross_eq
#print axioms NTL157.Four.sigma_unique
#print axioms NTL157.Four.normal
