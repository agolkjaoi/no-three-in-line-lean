import NTL157.ScalePair
import NTL157.ScaleFixed
import NTL157.ScaleRetire
import NTL157.PairPlan

/-! Uniform bounds once the depth and positive thresholds are fixed.
The supply of admissible masses and risks may vary arbitrarily with n. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale

open Sweep.Params

structure Large (n : ℕ) (U A C H ε τ t b y : ℝ) (d e k g : ℕ) : Prop where
  one : 1 ≤ y
  log : Real.log n ≤ y
  low : 2/U ≤ 1/y^2
  high : A/U ≤ 1/y^2
  small : 1/y^2 ≤ t
  peak : 1/(2*U) < b
  count : 8*(6*C)^2 ≤ (g:ℝ)*(1/y^2)^2
  lines : (n:ℝ)^2 * (Real.exp 1 * ((1/y^2)/t)^k) ≤ τ
  pair : (n:ℝ)^2 * pairFee ε t (pairPrice (1/y^2) y (1/(2*U)) d g k) k ≤ τ
  ratio : ∀ m R : ℝ, 0 < m → 0 ≤ R → R ≤ Real.log n →
    R + 2*ε*Real.log n ≤ Real.log (1/m) + H →
    0 < retLevel ε b m d e k ∧ R / retLevel ε b m d e k ≤ 1-ε/2

theorem Fixed.large {ε C τ t b : ℝ} {d e k : ℕ} (p : Fixed ε C τ t b d e k)
    (hC : 0 < C) (hτ : 0 < τ) (A H : ℝ) :
    ∃ N : ℕ, ∀ n : ℕ, N ≤ n → ∀ U : ℝ, 0 < U → U^128 = (n:ℝ) →
      ∃ (y : ℝ) (g : ℕ), Large n U A C H ε τ t b y d e k g := by
  obtain ⟨L,hL⟩ := retirement (H := H) d e k p.eps p.bound p.peak p.peak_le
  obtain ⟨Y,hY⟩ := cutoff A p.peak p.pos
  obtain ⟨B,hB,hg⟩ := pair_bound d k hC
  obtain ⟨Y₁,h₁⟩ := decay_sq (show 2048 < k by have := p.depth; omega)
    p.pos (Real.exp_pos 1) hτ
  obtain ⟨Y₂,h₂⟩ := decay p.depth hB p.pos
    (Real.exp_pos (96*(4/ε)*(k:ℝ)^2)) hτ
  obtain ⟨N,hN⟩ := large_root (max Y (max Y₁ Y₂)) L
  refine ⟨N,?_⟩
  intro n hn U up hu
  obtain ⟨y,hy,h1,hyu,hyn,hlog,hly⟩ := hN n hn U up hu
  obtain ⟨hy0,hy'⟩ := max_le_iff.mp hy
  obtain ⟨hl,hp⟩ := max_le_iff.mp hy'
  have hn2 : (n:ℝ)^2 = y^4096 := by
    rw [← hyn,← pow_mul]
  obtain ⟨g,hc,hm⟩ := hg y h1
  subst U
  obtain ⟨lo,hi,sm,peak⟩ := hY y hy0
  refine ⟨y,g,h1,hly,lo,hi,sm,peak,hc,?_,?_,hL _ hlog⟩
  · rw [hn2]
    exact h₁ y hl h1
  · rw [hn2,pairFee]
    have yp : 0 < y := zero_lt_one.trans_le h1
    exact h₂ y hp h1 _ (by unfold pairPrice; positivity) hm

end NTL157.Scale

#print axioms NTL157.Scale.Fixed.large
