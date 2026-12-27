import NTL157.AngleRates

/-! Common quadrature supplies the full risk estimate using the input
coefficient with cushion. No height-specific grid bounds are assumed. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune

variable {n u : ℕ} (a : Density) (p : Picture n) (v : Pieces u) (x : Grid n)
    (s : Chart → Fin u → Sheet n)

def Enclosed (r : Table.Role) : Prop :=
  ∃ C : Chart → ℝ, (∀ c, Bins (energy a v (s c) (Table.coeff r)) 0 1 (C c)) ∧
    ∑ c, C c ≤ 2*Slack.Q0*Table.alpha r

theorem quadrature {r : Table.Role} (h : Enclosed a v s r) :
    ∃ A : Chart → Rule, (∀ c, Samples (knots n) 0 1 (A c)) ∧
      ∑ c, (A c).eval (energy a v (s c) (Table.beta r)) ≤
        2*Slack.Q1*(Table.alpha r - Slack.gamma) := by
  obtain ⟨C,hc,ht⟩ := h
  choose A ha he using fun c => (hc c).refine (knots n)
  refine ⟨A,ha,le_trans ?_ (Slack.angular_slack (Table.alpha_lower r) ht)⟩
  rw [le_div_iff₀ (by norm_num [Slack.cushion] : 0 < 1+Slack.cushion),mul_comm,mul_sum]
  exact sum_le_sum fun c _ => (price_eval a v (s c) r (ha c)).trans (he c)

def Certified : Prop :=
  ∃ S : Chart → Fin u → Sheet n,
    (∀ c i, Reaches p v x c i (S c i)) ∧ Enclosed a v S (p.role x)

theorem risk_estimate (hv : v.Fits p) (h : Certified a p v x) :
    (∑ d ∈ dirs 0 n, lineRisk x d (p.before x d) a.sample p.role) ≤
      (Table.alpha (p.role x)-Slack.gamma)*Real.log n + 60000*(u:ℝ)^2 := by
  obtain ⟨S,hs,hc⟩ := h
  obtain ⟨A,ha,he⟩ := quadrature a v S hc
  have hh := all_charts a p v hv x
  have hb := sum_le_sum (s := univ) fun c _ => chart_bound a p v x c (S c) (hs c) (ha c)
  rw [sum_add_distrib,← mul_sum,sum_const,nsmul_eq_mul] at hb
  have card : (univ : Finset Chart).card = 4 := by decide
  rw [card] at hb
  have hn : 1 ≤ n := Nat.zero_lt_of_lt x.1.isLt
  have ht := mul_le_mul_of_nonneg_left he (div_nonneg (log_nn hn) Slack.Q1_pos.le)
  rw [show Real.log n / Slack.Q1 * (2*Slack.Q1*(Table.alpha (p.role x)-Slack.gamma)) =
    2*(Table.alpha (p.role x)-Slack.gamma)*Real.log n by
      have hp := Slack.Q1_pos
      field_simp] at ht
  push_cast at hb
  linarith only [hh,hb,ht,sq_nonneg (u:ℝ)]

end NTL157.Angle

#print axioms NTL157.Angle.quadrature
#print axioms NTL157.Angle.risk_estimate
