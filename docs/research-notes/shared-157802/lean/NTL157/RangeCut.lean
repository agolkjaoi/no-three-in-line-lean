import NTL157.Middle
import NTL157.Thin
import NTL157.RangeScale
import NTL157.ExceptionGrid
import NTL157.ProxyKernel

/-! # D5. Two cutoffs per ordered pair of roles
The thin part is counted globally in displacement fibers. Only the
logarithmic middle bound pays for 441 different endpoints. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

structure Cuts (q : ℕ) where
  J : Fin q × Fin q → ℕ
  B : Fin q × Fin q → ℕ
  D : ℕ

namespace Cuts
variable {n q : ℕ} (g : Cuts q) (τ : Code → Fin q × Fin q)

structure Good (n : ℕ) : Prop where
  first : ∀ t, 8 ≤ g.J t
  ratio : ∀ t, (g.B t : ℝ) ≤ g.J t * (Real.log n)^66
  thin : (10:ℝ)^46 ≤ g.D

def omitted (n : ℕ) (c : Code) : Prop :=
  g.J (τ c) < c.1 ∧ (c.1 ≤ g.B (τ c) ∨ Thin.small n g.D c)

def long (n : ℕ) (c : Code) : Prop :=
  g.J (τ c) < c.1 ∧ g.B (τ c) < c.1 ∧ n / ht c.2.2 < g.D*c.2.1.natAbs

theorem outside {c : Code} (h : ¬g.omitted τ n c) :
    c.1 ≤ g.J (τ c) ∨ g.long τ n c := by
  by_cases hj : c.1 ≤ g.J (τ c)
  · exact .inl hj
  have hj' := lt_of_not_ge hj
  exact .inr ⟨hj',lt_of_not_ge fun hb => h ⟨hj',.inl hb⟩,
    lt_of_not_ge fun hs => h ⟨hj',.inr hs⟩⟩

variable {S : Finset Code}

theorem middle (hg : g.Good n) (hl : (10:ℝ)^100 ≤ Real.log n) (hq : q = 21)
    (hv : ∀ c ∈ S, Exceptional.Valid n c)
    (hm : ∀ c ∈ S, g.J (τ c) < c.1 ∧ c.1 ≤ g.B (τ c)) :
    (∑ _c ∈ S, Exceptional.unit n) ≤ 441 * (1458 * (Real.log n / 10^46)) := by
  have hj (t) : 0 < g.J t := lt_of_lt_of_le (by decide) (hg.first t)
  refine (Middle.sum_fibers τ g.J g.B hj hv hm).trans ?_
  refine (sum_le_sum fun t _ => mul_le_mul_of_nonneg_left
    (Middle.log_ratio hl (hj t) (hg.ratio t)) (by norm_num : (0:ℝ) ≤ 1458)).trans_eq ?_
  rw [sum_const,nsmul_eq_mul,card_univ,Fintype.card_prod,Fintype.card_fin,hq]
  norm_num

theorem charge (hg : g.Good n) (hl : (10:ℝ)^100 ≤ Real.log n) (hq : q = 21)
    (hv : ∀ c ∈ S, Exceptional.Valid n c)
    (hm : ∀ c ∈ S, g.omitted τ n c) :
    (∑ _c ∈ S, Exceptional.unit n) ≤
      441 * (1458 * (Real.log n / 10^46)) + 1296 * Stride.harm n / g.D := by
  have hd : 0 < g.D := Nat.cast_pos.mp (lt_of_lt_of_le (by norm_num) hg.thin)
  rw [← sum_filter_add_sum_filter_not S (fun c => c.1 ≤ g.B (τ c))]
  refine add_le_add (g.middle τ hg hl hq (fun c hc => hv c (mem_filter.mp hc).1) ?_)
    (Thin.small_sum (fun c hc => hv c (mem_filter.mp hc).1) ?_ hd)
  · intro c hc
    obtain ⟨hs,hb⟩ := mem_filter.mp hc
    exact ⟨(hm c hs).1,hb⟩
  · intro c hc
    obtain ⟨hs,hb⟩ := mem_filter.mp hc
    exact (hm c hs).2.resolve_left hb

end Cuts

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Cuts.outside
#print axioms NTL157.GridLine.Design.Cuts.middle
#print axioms NTL157.GridLine.Design.Cuts.charge
