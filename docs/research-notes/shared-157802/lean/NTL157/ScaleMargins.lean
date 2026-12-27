import NTL157.ScaleProfile
import NTL157.ScaleCosts
import NTL157.ScaleRows

/-! Derive the line-alarm budgets and the variance tolerance from the
unfiltered risk bound. A single direction pays for the total baseline. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Slack Finset NoThreeLine
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E]
    (a : Design n L M E) {r : Fin a.q → Table.Role}

theorem profile_costs (p : a.Profile r) (hu : (10:ℝ)^60 ≤ a.U)
    (hl : 1 ≤ Real.log n) (x : Grid n) (hx : x ∈ a.sites) :
    Plane.Plan.lowCost n a.C a.U (a.A x) ≤ 2*a.T x ∧
    a.cap^2/2 * (a.B x + a.T x) ≤ tol/6 * (a.T x)^2 := by
  have h0 : 0 ≤ a.A x := by
    apply le_trans _ (p.base x hx)
    exact sum_nonneg fun _ _ => Plane.Pairs.nonneg _ fun j _ => (a.site j).nonneg
  have h1 : a.A x + a.B x ≤ Real.log n := by
    apply (p.risk x hx).trans
    apply mul_le_of_le_one_left (by linarith only [hl])
    apply le_trans (sub_le_self _ (by norm_num [gamma]))
    unfold Table.alpha
    exact sub_le_self _ (by positivity)
  have ha : a.A x ≤ Real.log n := le_trans (le_add_of_nonneg_right (p.high x hx)) h1
  have hb : a.B x ≤ Real.log n := le_trans (le_add_of_nonneg_left h0) h1
  unfold cap
  rw [p.density,p.roles,Nat.cast_ofNat]
  exact Scale.point_costs p.root hu hl ha hb (p.gap x hx)

theorem profile_margins (p : a.Profile r) (hu : (10:ℝ)^60 ≤ a.U)
    (hl : 1 ≤ Real.log n) : a.Margins tol ∧ a.Estimates tableMass tol := by
  have h3 : 3 ≤ a.U := le_trans (by norm_num) hu
  have h15 : (10:ℝ)^60 ≤ a.U^15 := hu.trans (le_self_pow₀ (by linarith only [h3]) (by decide))
  have hn : 0 < n := Nat.cast_pos.mp (show 0 < (n:ℝ) by
    rw [← p.root]; exact pow_pos p.positive _)
  have hM : n < M := by have h := p.grid; nlinarith
  constructor
  · refine ⟨hM,p.grid,p.root,h3,?_,?_,?_,?_,?_,?_,?_,p.widths,p.base,
      fun x hx => (a.profile_costs p hu hl x hx).1⟩
    · rw [p.density]; norm_num
    · rw [p.W]; norm_num
    · rw [p.Y]; norm_num
    · rw [p.Z]; norm_num
    · rw [p.W]; exact le_trans (by norm_num) h15
    · rw [p.density,p.W]; exact le_trans (by norm_num) h15
    · rw [p.roles,p.density,p.W,p.Y,p.Z,Plane.Plan.lineCost,← add_div]
      apply (div_le_iff₀ p.positive).2
      norm_num [LowRole.constant,Four.constant,tol]
      linarith only [hu]
  · refine ⟨p.baseline,a.rows_of_low h3 (fun x i hi =>
        (p.low x i hi).trans (by norm_num [gamma])),?_,p.high,p.mean,
      fun x hx => (a.profile_costs p hu hl x hx).2⟩
    intro x hx
    rw [p.gap x hx]
    exact mul_pos (by norm_num [gamma]) (lt_of_lt_of_le zero_lt_one hl)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.profile_costs
#print axioms NTL157.GridLine.Design.profile_margins
