import NTL157.ScaleTarget
import NTL157.ScaleRole

/-! The numerical specialization keeps only the original board estimates
and one conditional mean test. All inequalities here precede the draw. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Slack Finset NoThreeLine
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E]
    (a : Design n L M E) (r : Fin a.q → Table.Role)

structure Parameters : Prop where
  grid : 8*n^2 ≤ M
  root : a.U^128 = (n:ℝ)
  positive : 0 < a.U
  density : a.C = 9
  roles : a.q = 21
  W : a.W = 2048
  Y : a.Y = 2049
  Z : a.Z = 1
  widths : ∀ i, a.layout.Widths i a.Y a.Z
  peak : ∀ i, a.layout.P i ≤ 2048*(n:ℝ)^(1-Table.alpha (r i))
  low : ∀ x, ∀ i ∈ dirs 0 a.H, load x (fun z => (a.site z).b) i ≤ 2-3*gamma/4

structure Profile : Prop extends a.Parameters r where
  baseline : (tableMass - tol)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  base : ∀ x ∈ a.sites, a.plan.lowRisk x (fun j => (a.site j).b) ≤ a.A x
  high : ∀ x ∈ a.sites, 0 ≤ a.B x
  gap : ∀ x ∈ a.sites, a.T x = gamma/8*Real.log n
  risk : ∀ x ∈ a.sites,
    a.A x + a.B x ≤ (Table.alpha (r (a.layout.role x)) - 5*gamma/8)*Real.log n
  mean : ∀ x ∈ a.sites, a.plan.MeanInput tol x

variable {r}

theorem profile_bound (p : a.Profile r) (x : Grid n) :
    a.pivotMass x ≤ (9*1024) / (n:ℝ)^(Table.alpha (r (a.layout.role x))) := by
  have hn : 0 < (n:ℝ) := by rw [← p.root]; exact pow_pos p.positive _
  let i := a.layout.role x
  apply Scale.role_peak (P := a.layout.P i / 1024) _ hn (by norm_num)
  · have h : a.pivotMass x ≤ a.C * a.layout.P i / (2*n) := by
      rw [pivotMass, ← a.layout.gain x]
      exact a.layout.site_allow x
    nth_rw 1 [p.density] at h
    exact h.trans (le_of_eq (by ring))
  · linarith only [p.peak i]

theorem profile_growth (p : a.Profile r) :
    a.Growth (gamma/8) 9 (Real.log (9*1024)) 21 := by
  have hn : 0 < n := Nat.cast_pos.mp (show 0 < (n:ℝ) by
    rw [← p.root]; exact pow_pos p.positive _)
  have h1 : 1 ≤ (n:ℝ) := by exact_mod_cast (show 1 ≤ n from hn)
  refine ⟨p.density.le,p.roles.le,?_,?_⟩
  · intro x i hi
    exact (p.low x i hi).trans (by norm_num [gamma])
  · intro x hx hp
    apply Scale.role_gap _ h1 (by norm_num [gamma]) (by norm_num) hp (a.profile_bound p x)
    rw [pivotRisk,p.gap x hx]
    linarith only [p.risk x hx]

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.profile_bound
#print axioms NTL157.GridLine.Design.profile_growth
