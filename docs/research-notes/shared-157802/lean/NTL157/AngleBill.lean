import NTL157.AngleGroups
import NTL157.AngleCharts

/-! Account for the exceptional height-one directions separately.
In each open chart, rearrange the finite sum by ordered pairs of
pieces so that each pair retains its own height cutoff. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle

open Tune NoThreeLine GridLine Finset
open scoped Classical

variable {n u : ℕ}

def bill (a : Density) (p : Picture n) (v : Pieces u) (x : Grid n) (c : Chart) :=
  ∑ i, ∑ j, (a.g (v.cell i) * a.g (v.cell j)) * ∑ k ∈ slopes n,
    if (k.1:ℝ) ≤ (n:ℝ)^(Table.beta (p.role x) (v.role i) (v.role j))
    then count p v x (ray c k) i * count p v x (ray c k) j else 0

private theorem chart_cost (a : Density) (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) (c : Chart) :
    (∑ k ∈ slopes n, 2*lineRisk x (ray c k) (p.before x (ray c k)) a.sample p.role) ≤
      bill a p v x c := by
  refine (sum_le_sum (s := slopes n) fun k _ => grouped a p v hv x (ray c k)).trans ?_
  unfold bill
  rw [sum_comm (s := slopes n)]
  refine sum_le_sum fun i _ => ?_
  rw [sum_comm (s := slopes n)]
  refine sum_le_sum fun j _ => ?_
  rw [mul_sum]
  refine sum_le_sum fun k hk => ?_
  rw [ray_height c hk,mul_ite,mul_zero]

private theorem shell_cost (a : Density) (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) :
    (∑ d ∈ shell 1, 2*lineRisk x d (p.before x d) a.sample p.role) ≤
      8*81*9*(u:ℝ)^2 := by
  calc
    _ ≤ ∑ _d ∈ shell 1, ∑ _i : Fin u, ∑ _j : Fin u, ((9:ℝ)*9)*(3*3) := by
      refine sum_le_sum fun d hd => (grouped a p v hv x d).trans ?_
      refine sum_le_sum fun i _ => sum_le_sum fun j _ => ?_
      split
      · exact mul_le_mul
          (mul_le_mul (a.upper _) (a.upper _) (a.nonneg _) (by norm_num))
          (mul_le_mul (count_small p v x hd i) (count_small p v x hd j)
            (by unfold count; positivity) (by norm_num))
          (by unfold count; positivity) (by norm_num)
      · norm_num
    _ = ((shell 1).card:ℝ)*(81*9*(u:ℝ)^2) := by
      simp only [sum_const,nsmul_eq_mul,card_univ,Fintype.card_fin]
      ring
    _ ≤ 8*(81*9*(u:ℝ)^2) := by
      have hc : (shell 1).card ≤ 8 := by simpa using shell_card 1
      exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr hc) (by positivity)
    _ = _ := by ring

theorem all_charts (a : Density) (p : Picture n) (v : Pieces u) (hv : v.Fits p)
    (x : Grid n) :
    2*(∑ d ∈ dirs 0 n, lineRisk x d (p.before x d) a.sample p.role) ≤
      8*81*9*(u:ℝ)^2 + ∑ c : Chart, bill a p v x c := by
  let f (d : Dir) := 2*lineRisk x d (p.before x d) a.sample p.role
  have hf (d : Dir) : 0 ≤ f d := by
    unfold f lineRisk
    refine mul_nonneg (by norm_num) (div_nonneg ?_ (by norm_num))
    refine sum_nonneg fun y _ => sum_nonneg fun z _ => ?_
    split
    · exact mul_nonneg (div_nonneg (a.nonneg _) (Nat.cast_nonneg _))
        (div_nonneg (a.nonneg _) (Nat.cast_nonneg _))
    · exact le_rfl
  rw [mul_sum]
  exact (charts (n := n) f hf).trans (add_le_add (shell_cost a p v hv x)
    (sum_le_sum fun c _ => chart_cost a p v hv x c))

end NTL157.Angle

#print axioms NTL157.Angle.all_charts
