import NTL157.ScaleLarge
import NTL157.StaticTarget

/-! Fixed parameters from the analytic inputs. Bounds on roles, heights
and log risk are all independent of the eventual choice of sweep depths. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Sweep Sweep.Params Scale Finset NoThreeLine
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type}
    (a : Design n L M E) {ε b t y C H τ : ℝ} {d e k g Q : ℕ}

structure Growth (ε C H : ℝ) (Q : ℕ) : Prop where
  density : a.C ≤ C
  roles : a.q ≤ Q
  low : ∀ x, ∀ i ∈ dirs 0 a.H, load x (fun z => (a.site z).b) i ≤ 2-2*ε
  risk : ∀ x ∈ a.sites, 0 < a.pivotMass x →
    a.pivotRisk x ≤ Real.log n ∧
    a.pivotRisk x + 2*ε*Real.log n ≤ Real.log (1/a.pivotMass x) + H

def fixedTuning (ε b t y : ℝ) (d e k g : ℕ) : Tuning :=
  ⟨ε,b,t,1/y^2,1/y^2,y,d,e,g,k,k,k⟩

theorem high_small (hg : a.Growth ε C H Q)
    (hl : Large n a.U (4*Q*C) C H ε τ t b y d e k g) (hc : 0 < a.C) (hu : 0 < a.U) :
    a.cap ≤ 1/y^2 := by
  have hq : (a.q:ℝ) ≤ Q := by exact_mod_cast hg.roles
  apply le_trans _ hl.high
  unfold cap
  exact div_le_div_of_nonneg_right
    (mul_le_mul (mul_le_mul_of_nonneg_left hq (by norm_num)) hg.density hc.le
      (by positivity)) hu.le

variable [NeZero L] {loss μ : ℝ}

theorem pivotRisk_nn [Fintype E] (mg : a.Margins loss) (es : a.Estimates μ loss)
    {x : Grid n} (hx : x ∈ a.sites) : 0 ≤ a.pivotRisk x := by
  have hA : 0 ≤ a.A x := by
    apply le_trans _ (mg.base x hx)
    exact sum_nonneg fun _ _ => Plane.Pairs.nonneg _ fun j _ => (a.site j).nonneg
  exact add_nonneg (add_nonneg hA (es.risk x hx)) (mul_nonneg (by norm_num) (es.gap x hx).le)

theorem fixed_scales (mg : a.Margins loss) (hg : a.Growth ε C H Q)
    (p : Fixed ε C τ t b d e k)
    (hl : Large n a.U (4*Q*C) C H ε τ t b y d e k g) :
    a.SweepScales ε b t := by
  have hu : 0 < a.U := (a.lines mg).up
  have h1 : 1 ≤ (k:ℝ) := by exact_mod_cast (show 1 ≤ k by have := p.depth; omega)
  have h2 : 2*b ≤ t := by
    linarith only [mul_le_mul_of_nonneg_right h1 p.peak.le,p.peak,p.pair]
  have hs := hl.small.trans p.small
  have hh := a.high_small hg hl mg.pos hu
  refine ⟨p.eps,p.bound,p.pos,p.small,h2,?_,?_⟩
  · linarith only [hh,hs,p.bound]
  · intro x i hi
    have hi' := (div_le_div_of_nonneg_right (show (1:ℝ) ≤ 2 by norm_num) hu.le).trans
      (hl.low.trans hs)
    linarith only [hg.low x i hi, hi', p.eps]

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.high_small
#print axioms NTL157.GridLine.Design.pivotRisk_nn
#print axioms NTL157.GridLine.Design.fixed_scales
