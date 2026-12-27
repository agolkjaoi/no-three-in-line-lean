import NTL157.Covariance

/-!
# Removing the common stride from two D3 tests

Multiplying the sampled residue by the common signed factor shifts the two
integer witnesses by different multiples of the same carry. The residue map
is a permutation when that factor is a unit.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Cancel

open Finset NTL157.Covariance

variable {i j g a b U V : ℤ} {A B t : ℝ} {q M k : ℕ} [NeZero M]

/-- The pointwise identity needs no coprimality or unit hypothesis. -/
theorem ind_mul (g a : ℤ) (A t : ℝ) (x : ZMod M) :
    ind (g*a) A t x = ind a A t ((g : ZMod M) * x) := by
  let z := (g : ZMod M)*x
  have he : ((z.val : ℤ) : ZMod M) = ((g * x.val : ℤ) : ZMod M) := by
    simp [z]
  obtain ⟨c,hc⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp he
  have hc' : (g : ℝ) * x.val - z.val = M * (c : ℝ) := by exact_mod_cast hc
  have hM : (M : ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  have hd : (((g*a : ℤ) : ℝ) * x.val) / M =
      a * (z.val : ℝ) / M + a * (c : ℝ) := by
    rw [Int.cast_mul]
    field_simp
    linarith [congrArg ((a : ℝ) * ·) hc']
  have hs (m : ℤ) : ((g*a : ℤ) : ℝ) * x.val / M + A - m =
      a * (z.val : ℝ) / M + A - ((m-a*c : ℤ) : ℝ) := by
    rw [hd]
    push_cast
    ring
  have iff_hit : hit (g*a) A t x ↔ hit a A t z := by
    unfold hit
    constructor
    · rintro ⟨m,hl,hr⟩
      rw [hs] at hl hr
      exact ⟨m-a*c,hl,hr⟩
    · rintro ⟨m,hl,hr⟩
      refine ⟨m+a*c,?_⟩
      rw [hs,add_sub_cancel_right]
      exact ⟨hl,hr⟩
  rw [ind, ind, iff_hit]

/-- A common unit stride drops out of the signed-pair covariance bound. -/
theorem common (hi : i = g*a) (hj : j = g*b)
    (ha : a ≠ 0) (hb : 0 < b) (hle : |a| ≤ b) (hab : IsCoprime a b)
    (hua : IsUnit (a : ZMod M)) (hub : IsUnit (b : ZMod M)) (hug : IsUnit (g : ZMod M))
    (hU : (U : ℝ) = q*(M : ℝ)*A) (hV : (V : ℝ) = q*(M : ℝ)*B)
    (hq : 0 < q) (ht : 0 < t) (hk : (k : ℝ) = M*t) (hsmall : 2*k ≤ M)
    (h₁ : 8*(b : ℝ) ≤ M*t) (h₂ : 8*(b : ℝ)^2 ≤ M) :
    (∑ x : ZMod M, (ind i A t x - 2*t)*(ind j B t x - 2*t)) / M ≤
      4*t/b := by
  let e := Equiv.ofBijective (fun x : ZMod M => (g : ZMod M) * x)
    ((Fintype.bijective_iff_injective_and_card _).mpr ⟨hug.mul_right_injective,rfl⟩)
  subst i j
  apply le_trans _ (off_diagonal hq hU hV hk hsmall hua hub ha hb hle hab ht h₁ h₂)
  apply le_of_eq
  congr 1
  apply Fintype.sum_equiv e
  intro x
  rw [ind_mul, ind_mul g b]
  rfl

#print axioms ind_mul
#print axioms common

end NTL157.Cancel
