import NTL157.LineVariance

/-!
# D3. Compensated mass variance for one role on a low line

The offset set and the intercepts are fixed before drawing the slope.
The same estimate therefore applies to the entire line and to any
fixed subset of earlier offsets.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.LowRole
open Finset

/-- The data for one role. The original masses may vary with the signed
offset, including zero masses at unused positions. -/
structure Block (M N : ℕ) where
  B : ℕ
  p : ℕ
  k : ℕ
  hB : 0 < B
  hp : 0 < p
  unit : IsUnit (p : ZMod M)
  d : ZMod M × ZMod M
  hd : d ≠ 0
  I : Finset ℤ
  hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N
  hk : 0 < k
  fits : 2*k ≤ M
  mesh : 8*N ≤ k
  U : ℤ → ZMod (B*M*p)
  b : ℤ → ℝ
  nn : ∀ i ∈ I, 0 ≤ b i

variable {M N n : ℕ} [Fact M.Prime]

/-- Total compensated mass minus the pre-filter mass of this block. -/
def Block.error (r : Block M N) (V : ZMod M × ZMod M) : ℝ :=
  ∑ i ∈ r.I, (r.b i * ((M:ℝ)/(2*r.k)) *
    LineVariance.pass r.unit r.k (r.U i) i (Slope.dot r.d V) - r.b i)

/-- Normalize by C/n to apply the bounded-weight covariance estimate.
Squaring the compensation and multiplying by the width leaves one
power of M/k, controlled by P. -/
theorem Block.bound (r : Block M N) {C P : ℝ}
    (hn : 0 < n) (hN : N ≤ n) (hs : n < M) (herr : 8*n^2 ≤ M)
    (hc : 0 < C) (hb : ∀ i ∈ r.I, r.b i ≤ C/n) (hp : (M:ℝ)/r.k ≤ P) :
    (∑ V, (r.error V)^2) / (M:ℝ)^2 ≤
      8*C^2*P*((Nat.log 2 n:ℝ)+2)/(n:ℝ)^2 * N := by
  letI : NeZero r.B := ⟨r.hB.ne'⟩
  letI : NeZero r.p := ⟨r.hp.ne'⟩
  have hk := r.hk
  have hM := NeZero.pos M
  let u := fun i => r.b i / (C/n)
  have hw (i : ℤ) (hi : i ∈ r.I) : 0 ≤ u i ∧ u i ≤ 1 :=
    ⟨div_nonneg (r.nn i hi) (by positivity), (div_le_one (by positivity)).mpr (hb i hi)⟩
  have he := (Nat.mul_le_mul_left 8 (Nat.pow_le_pow_left hN 2)).trans herr
  have hv := LineVariance.weighted r.unit r.hd r.U r.hI r.hk r.fits
    (hN.trans_lt hs) r.mesh he u hw
  let gain := C/n * ((M:ℝ)/(2*r.k))
  let Z := fun V => ∑ i ∈ r.I, u i *
    (LineVariance.pass r.unit r.k (r.U i) i (Slope.dot r.d V) - 2*((r.k:ℝ)/M))
  have hz (V : ZMod M × ZMod M) : r.error V = gain * Z V := by
    unfold Block.error Z
    rw [mul_sum]
    refine sum_congr rfl fun i _ => ?_
    unfold gain u
    field_simp
  have hP : 0 ≤ P := le_trans (by positivity) hp
  have hl : (Nat.log 2 N:ℝ) ≤ Nat.log 2 n := by exact_mod_cast Nat.log_mono_right hN
  calc
    _ = gain^2 * ((∑ V, (Z V)^2) / (M:ℝ)^2) := by
      simp_rw [hz, mul_pow]
      rw [← mul_sum, mul_div_assoc]
    _ ≤ gain^2 * (4*((r.k:ℝ)/M) * (8*N*((Nat.log 2 N : ℝ) + 2))) :=
      mul_le_mul_of_nonneg_left hv (sq_nonneg _)
    _ = 8*C^2*((M:ℝ)/r.k)*((Nat.log 2 N:ℝ)+2)/(n:ℝ)^2 * N := by
      unfold gain
      field_simp
      ring
    _ ≤ _ := by gcongr

end NTL157.LowRole

#print axioms NTL157.LowRole.Block.bound
