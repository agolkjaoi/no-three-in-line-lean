import NTL157.Cancel
import NTL157.Factors
import NTL157.Stride

/-!
D3. The weighted two-window variance bound on the finite slope grid.
The set of signed offsets and the weights are fixed before the draw.
The diagonal, opposite signs and unequal sizes use a single estimate.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Variance
open Finset Covariance Stride

variable {M N q k : ℕ} [Fact M.Prime] {I : Finset ℤ} {A : ℤ → ℝ} {t : ℝ}

/-- t is the actual test radius, also for a doubled window. -/
structure Grid (M N q k : ℕ) (I : Finset ℤ) (A : ℤ → ℝ) (t : ℝ) : Prop where
  short : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N
  shifts : ∀ i ∈ I, ∃ U : ℤ, (U:ℝ) = (q:ℝ)*M*A i
  positive : 0 < q
  width : 0 < t
  exactWidth : (k:ℝ) = M*t
  fits : 2*k ≤ M
  small : N < M
  mesh : 8*(N:ℝ) ≤ M*t
  error : 8*(N:ℝ)^2 ≤ M

def centered (i : ℤ) (a t : ℝ) (x : ZMod M) := ind i a t x - 2*t

private theorem ordered (h : Grid M N q k I A t)
    {i j : ℤ} (hi : i ∈ I) (hj : j ∈ I) (hle : i.natAbs ≤ j.natAbs) :
    (∑ x : ZMod M, centered i (A i) t x * centered j (A j) t x) / M ≤
    4*t / (denominator i j : ℝ) := by
  obtain ⟨g,a,b,hga,hgb,ha,hb,hab,co,ua,ub,ug,hd,hs⟩ :=
    Factors.split_pair (h.short i hi).1 hle (h.short j hj).2 h.small
  obtain ⟨U,hU⟩ := h.shifts i hi
  obtain ⟨V,hV⟩ := h.shifts j hj
  have hden : (denominator i j : ℝ) = (b:ℝ) := by
    rw [denominator, max_eq_right hle, ← hd, Nat.cast_natAbs, Int.cast_abs, abs_of_pos (by exact_mod_cast hb : 0 < (b:ℝ))]
  have hb' : (0:ℝ) < b := by exact_mod_cast hb
  have hbN : (b:ℝ) ≤ N := by
    have hbs : (b.natAbs:ℝ) ≤ N := by exact_mod_cast hs
    rw [Nat.cast_natAbs, Int.cast_abs, abs_of_pos hb'] at hbs
    exact hbs
  have h₁ := (mul_le_mul_of_nonneg_left hbN (show (0:ℝ) ≤ 8 by norm_num)).trans h.mesh
  have h₂ := (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hb'.le hbN 2)
    (show (0:ℝ) ≤ 8 by norm_num)).trans h.error
  rw [hden]
  exact Cancel.common hga hgb ha hb hab co ua ub ug hU hV h.positive h.width
    h.exactWidth h.fits h₁ h₂

theorem covariance (h : Grid M N q k I A t)
    {i j : ℤ} (hi : i ∈ I) (hj : j ∈ I) :
    (∑ x : ZMod M, centered i (A i) t x * centered j (A j) t x) / M ≤
    4*t / (denominator i j : ℝ) := by
  rcases le_total i.natAbs j.natAbs with he|he
  · exact ordered h hi hj he
  · have hd : denominator i j = denominator j i := by
      rw [denominator, denominator, max_comm, Nat.gcd_comm]
    rw [hd]
    simp_rw [mul_comm (centered i (A i) t _) (centered j (A j) t _)]
    exact ordered h hj hi he

/-- The left side uses the exact marginal 2t for each offset. -/
theorem weighted (h : Grid M N q k I A t)
    (u : ℤ → ℝ) (hu : ∀ i ∈ I, 0 ≤ u i ∧ u i ≤ 1) :
    (∑ x : ZMod M, (∑ i ∈ I, u i * (ind i (A i) t x - 2*t))^2) / M ≤
    4*t * (8*N*((Nat.log 2 N : ℝ) + 2)) := by
  let w := fun _ : ZMod M => 1 / (M:ℝ)
  let z := fun i (x : ZMod M) => centered i (A i) t x
  have prod (i : ℤ) (hi : i ∈ I) (j : ℤ) (hj : j ∈ I) :
      ∑ x, w x * (z i x * z j x) ≤ 4*t/(1*(denominator i j:ℝ)) := by
    simp only [w, one_mul, ← mul_sum, one_div]
    rw [mul_comm, ← div_eq_mul_inv]
    exact covariance h hi hj
  have diag (i : ℤ) (hi : i ∈ I) : ∑ x, w x * (z i x)^2 ≤ 4*t/1 := by
    have hd : denominator i i = 1 := by
      simp [denominator, Nat.div_self (h.short i hi).1]
    simpa only [hd, Nat.cast_one, one_mul, sq] using prod i hi i hi
  have hv := Stride.variance univ w z u h.short hu (mul_nonneg (by norm_num) h.width.le)
    zero_lt_one diag (fun i hi j hj _ => prod i hi j hj)
  simp only [w, ← mul_sum, div_one, one_div] at hv
  rw [mul_comm, ← div_eq_mul_inv] at hv
  exact hv

end NTL157.Variance

#print axioms NTL157.Variance.covariance
#print axioms NTL157.Variance.weighted
