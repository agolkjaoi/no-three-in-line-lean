import NTL157.AngleReach
import NTL157.AngleBill
import NTL157.AngleProducts
import NTL157.AnglePrice

/-! Convert the coefficient and angular comparisons into a single
bound per chart. All ordered piece pairs use the same rule. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

open Tune

variable {n u : ℕ} (a : Density) {p : Picture n} {v : Pieces u}
    {x : Grid n} {c : Chart} {i j : Fin u} {S T : Sheet n} {A : Rule}

private theorem convert_cost {f b e m g : ℝ} (h : m ≤ f + 5)
    (hu : Slack.Q1*f ≤ b * Real.log n * e + 336)
    (hn : 0 ≤ g) (hg : g ≤ 81) :
    g*m ≤ Real.log n / Slack.Q1 * (g*b*e) + 81*341 := by
  have hc : m ≤ (b * Real.log n * e)/Slack.Q1 + 341 := by
    rw [← sub_le_iff_le_add,le_div_iff₀ Slack.Q1_pos]
    have hq : 1 ≤ Slack.Q1 := by norm_num [Slack.Q1]
    linarith only [mul_le_mul_of_nonneg_left h Slack.Q1_pos.le, hu,hq]
  apply (mul_le_mul_of_nonneg_left hc hn).trans
  rw [mul_add,show g*(b*Real.log n*e/Slack.Q1) =
      Real.log n / Slack.Q1 * (g*b*e) by ring]
  exact add_le_add le_rfl (mul_le_mul_of_nonneg_right hg (by norm_num))

theorem Reaches.bill_pair (h : Reaches p v x c i S) (g : Reaches p v x c j T)
    (ha : Samples (knots n) 0 1 A) :
    let b := Table.beta (p.role x) (v.role i) (v.role j)
    let w := a.g (v.cell i) * a.g (v.cell j)
    w * (∑ k ∈ slopes n, if (k.1:ℝ) ≤ (n:ℝ)^b then
      count p v x (ray c k) i * count p v x (ray c k) j else 0) ≤
      Real.log n / Slack.Q1 * (w*b*A.eval (fun t => S.chord t * T.chord t)) + 81*341 := by
  intro b w
  have hn : 1 ≤ n := Nat.zero_lt_of_lt x.1.isLt
  have hb : 0 ≤ b := (Table.coeff_bounds _ _ _).1
  refine convert_cost (h.pair g b) (ha.pairs S T hn hb)
    (mul_nonneg (a.nonneg _) (a.nonneg _)) ?_
  exact (mul_le_mul (a.upper _) (a.upper _) (a.nonneg _) (by norm_num)).trans_eq (by norm_num)

theorem chart_bound (p : Picture n) (v : Pieces u) (x : Grid n) (c : Chart)
    (s : Fin u → Sheet n) (h : ∀ i, Reaches p v x c i (s i))
    (ha : Samples (knots n) 0 1 A) :
    bill a p v x c ≤ Real.log n / Slack.Q1 *
      A.eval (energy a v s (Table.beta (p.role x))) + 81*341*(u:ℝ)^2 := by
  have he : (81:ℝ)*341*(u:ℝ)^2 = ∑ _i : Fin u, ∑ _j : Fin u, (81:ℝ)*341 := by
    simp only [sum_const,nsmul_eq_mul,card_univ,Fintype.card_fin]
    ring
  rw [he,eval_energy,mul_sum,← sum_add_distrib]
  refine sum_le_sum fun i _ => ?_
  rw [mul_sum,← sum_add_distrib]
  exact sum_le_sum fun j _ => (h i).bill_pair a (h j) ha

end NTL157.Angle

#print axioms NTL157.Angle.Reaches.bill_pair
#print axioms NTL157.Angle.chart_bound
