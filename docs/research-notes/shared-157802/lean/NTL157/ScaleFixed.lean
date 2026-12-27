import NTL157.ScaleCut
import NTL157.FixedDepth

/-! Choose one depth and two fixed thresholds. The common
exponential prefactor of the line and retirement costs is exp 1. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Scale

structure Fixed (ε C τ t b : ℝ) (d e k : ℕ) : Prop where
  eps : 0 < ε
  bound : ε ≤ 1
  pos : 0 < t
  small : t ≤ ε/16
  peak : 0 < b
  peak_le : b ≤ ε/4
  pair : 3*(k:ℝ)*b ≤ t
  depth : 4096 < k
  heavy : 8*(6*C)^2 ≤ (d:ℝ)*(1/4)^2
  light : 8*(6*C)^2 ≤ (e:ℝ)*t^2
  identity : 96*(4/ε)*t*(k:ℝ)^2 = 1
  lines : Real.exp 1 * (16*(6*C)^4 * ((1+ε/8)⁻¹)^(k-4) / t^4) ≤ τ
  retire : Real.exp 1 * (1-ε/2)^k ≤ τ

theorem choose_fixed {ε C τ : ℝ} (he : 0 < ε) (he1 : ε ≤ 1)
    (hc : 0 < C) (ht : 0 < τ) :
    ∃ (t b : ℝ) (d e k : ℕ), Fixed ε C τ t b d e k := by
  obtain ⟨k,hk,hl,hr⟩ := choose_depth he he1 hc ht
  let t := ε/(384*(k:ℝ)^2)
  let b := t/(3*(k:ℝ))
  have h1 : 1 ≤ (k:ℝ) := by exact_mod_cast (show 1 ≤ k by omega)
  have hk0 : 0 < (k:ℝ) := zero_lt_one.trans_le h1
  have tp : 0 < t := by unfold t; positivity
  have ts : t ≤ ε/16 := by
    unfold t
    apply div_le_div_of_nonneg_left he.le (by norm_num)
    nlinarith only [h1]
  have bp : 0 < b := by unfold b; positivity
  have eq : 3*(k:ℝ)*b = t := by
    unfold b
    exact mul_div_cancel₀ _ (by positivity)
  have small : 2*b ≤ t := by
    linarith only [eq,bp,mul_le_mul_of_nonneg_right h1 bp.le]
  obtain ⟨d,hd⟩ := fixed_degree C (show (0:ℝ) < 1/4 by norm_num)
  obtain ⟨e,he'⟩ := fixed_degree C tp
  refine ⟨t,b,d,e,k,he,he1,tp,ts,bp,by linarith only [he,ts,small],
    eq.le,hk,hd,he',?_,hl,hr⟩
  unfold t
  field_simp
  ring

end NTL157.Scale

#print axioms NTL157.Scale.choose_fixed
