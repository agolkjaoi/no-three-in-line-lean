import NTL157.Frequency
import Mathlib.Data.Int.Interval

/-! # A finite union bound for short-coefficient tests in D5 -/

set_option autoImplicit false
namespace NTL157.Short
open Finset
open scoped Classical

/-- The affine frequency lies within R integer ticks of a multiple of M.
The closed endpoints cover either orientation of a half-open pair of windows. -/
def Near (M R : ℕ) [NeZero M] (a d : ℤ) (θ : ZMod M) : Prop :=
  ∃ t : ℤ, |a * (θ.val : ℤ) + d - (M : ℤ) * t| ≤ R

/-- Each pair consisting of a test and a signed residual determines at most
one phase. This also works when the interval covers the whole period. -/
theorem union_card {M : ℕ} [Fact M.Prime] {ι : Type} (s : Finset ι)
    (a d : ι → ℤ) (R : ℕ) :
    (univ.filter fun θ : ZMod M => ∃ j ∈ s, a j ≠ 0 ∧ |a j| < M ∧
      Near M R (a j) (d j) θ).card ≤ s.card * (2*R+1) := by
  let lift : ι × ℤ → ZMod M := fun p =>
    ((p.2 - d p.1 : ℤ) : ZMod M) / (a p.1 : ZMod M)
  let S := s ×ˢ Icc (-(R : ℤ)) (R : ℤ)
  have hcard : S.card = s.card * (2*R+1) := by
    unfold S
    rw [card_product, Int.card_Icc]
    congr 1
    omega
  rw [← hcard]
  refine le_trans (card_le_card ?_) (card_image_le (s := S) (f := lift))
  intro θ hθ
  obtain ⟨j,hj,hne,hlt,t,ht⟩ := (mem_filter.mp hθ).2
  have hunit : (a j : ZMod M) ≠ 0 := by
    rw [Ne, ZMod.intCast_zmod_eq_zero_iff_dvd]
    intro hd
    rw [abs_lt] at hlt
    exact hne (Int.eq_zero_of_dvd_of_natAbs_lt_natAbs hd (by omega))
  refine mem_image.mpr ⟨(j, a j * (θ.val : ℤ) + d j - M*t),
    mem_product.mpr ⟨hj, mem_Icc.mpr (abs_le.mp ht)⟩, ?_⟩
  apply (div_eq_iff hunit).mpr
  simp [mul_comm]

end NTL157.Short

#print axioms NTL157.Short.union_card
