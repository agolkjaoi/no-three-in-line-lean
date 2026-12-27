import NTL157.ScaleGrid

/-! The fixed-depth choice splits the required loss into four
equal allowances. Every estimate is uniform over sites and draws. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Sweep Sweep.Params Scale Finset NoThreeLine
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type}
    (a : Design n L M E) {ε b t y C H τ : ℝ} {d e k g Q : ℕ}

theorem fixed_line_cost (hc : 0 < a.C) (hg : a.Growth ε C H Q)
    (p : Fixed ε C τ t b d e k)
    (hl : Large n a.U (4*Q*C) C H ε τ t b y d e k g) :
    a.lineBound ε t (1/y^2) k ≤ τ + τ := by
  rw [lineBound,p.identity,mul_add]
  apply add_le_add _ (by rw [mul_left_comm]; exact hl.lines)
  apply le_trans _ p.lines
  have he := p.eps
  have ht := p.pos
  have hC := hg.density
  gcongr

theorem fixed_retirement_cost (hg : a.Growth ε C H Q)
    (p : Fixed ε C τ t b d e k)
    (hl : Large n a.U (4*Q*C) C H ε τ t b y d e k g)
    (x : Grid n) (hx : x ∈ a.sites) (hp : 0 < a.pivotMass x) (hn : 0 ≤ a.pivotRisk x) :
    retRate ε b t (a.pivotMass x) (a.pivotRisk x) d e k ≤ τ := by
  obtain ⟨h₁,h₂⟩ := hg.risk x hx hp
  obtain ⟨lev,rate⟩ := hl.ratio _ _ hp hn h₁ h₂
  rw [retRate,p.identity]
  exact (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (div_nonneg hn lev.le) rate k)
    (Real.exp_pos 1).le).trans p.retire

variable [NeZero L] [Fintype E] {μ loss : ℝ}
theorem fixed_tests (mg : a.Margins loss) (es : a.Estimates μ loss)
    (hg : a.Growth ε C H Q) (p : Fixed ε C (loss/4) t b d e k)
    (hl : Large n a.U (4*Q*C) C H ε (loss/4) t b y d e k g) :
    a.Tests loss (fixedTuning ε b t y d e k g) := by
  have hu : 0 < a.U := (a.lines mg).up
  have hhi := a.high_small hg hl mg.pos hu
  have hk := p.depth
  have ht : t ≤ 1/4 := by linarith only [p.bound,p.small]
  have h4 := hl.small.trans ht
  have hc : 8*(6*a.C)^2 ≤ 8*(6*C)^2 := by
    have hd := hg.density
    have hp := mg.pos
    gcongr
  have ret : a.Retirement ε b t d e k := by
    refine ⟨by omega, ⟨hl.low.trans h4,hhi.trans h4,hc.trans p.heavy⟩,
      ⟨hl.low.trans hl.small,hhi.trans hl.small,hc.trans p.light⟩,?_⟩
    intro x hx hp
    obtain ⟨h₁,h₂⟩ := hg.risk x hx hp
    exact (hl.ratio _ _ hp (a.pivotRisk_nn mg es hx) h₁ h₂).1
  refine ⟨a.fixed_scales mg hg p hl, hl.peak, show 4 ≤ k by omega,p.pair,
    hl.low,hhi,ret,show 0 < k by omega,p.pair,h4,⟨hl.low,hhi,hc.trans hl.count⟩,
    zero_le_one.trans hl.one,?_,?_⟩
  · intro x hx hp
    exact (hg.risk x hx hp).1.trans hl.log
  · intro x hx hp
    have lc := a.fixed_line_cost mg.pos hg p hl
    have rc := a.fixed_retirement_cost hg p hl x hx hp (a.pivotRisk_nn mg es hx)
    exact (add_le_add lc (add_le_add rc hl.pair)).trans (by linarith)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.fixed_line_cost
#print axioms NTL157.GridLine.Design.fixed_retirement_cost
#print axioms NTL157.GridLine.Design.fixed_tests
