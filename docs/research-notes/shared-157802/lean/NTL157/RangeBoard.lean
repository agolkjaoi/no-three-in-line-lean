import NTL157.RangeCut

/-! Omit a single subset of actual pairs at each pivot. Its charge is
uniform even when both cutoffs change with the pivot and the roles. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    {r : Fin a.q → Table.Role} {x : Grid n} {g : Cuts a.q}

def group (x : Grid n) (c : Code) := (a.tag x c).2.2

def gapPairs (x : Grid n) (g : Cuts a.q) :=
  (a.codes x).filter (g.omitted (a.group x) n)

theorem gap_sub (x : Grid n) (g : Cuts a.q) :
    a.gapPairs x g ⊆ a.codes x := filter_subset _ _

theorem gap_safe (hg : g.Good n) {c : Code} (hc : c ∈ a.gapPairs x g) :
    8 < c.1 :=
  lt_of_le_of_lt (hg.first (a.group x c)) (mem_filter.mp hc).2.1

theorem gap_rate (h : a.Parameters r) (hn : 0 < n) (hl : (10:ℝ)^100 ≤ Real.log n)
    (hg : g.Good n) (x : Grid n) :
    (11 * ∑ c ∈ a.gapPairs x g, a.pairWeight x c) / Partner.margin n ≤ tol^2/864 := by
  have hl' : 1 ≤ Real.log n := le_trans (by norm_num) hl
  refine le_trans ?_ (omit_rate hn hl' hg.thin)
  apply div_le_div_of_nonneg_right _ (Partner.margin_pos hl').le
  apply mul_le_mul_of_nonneg_left _ (by norm_num)
  refine (sum_le_sum fun c _ => a.unit_bound h (first x c) (last x c)).trans ?_
  exact g.charge (a.group x) hg hl h.roles
    (fun _ hc => a.valid_code (a.gap_sub x g hc)) (fun _ hc => (mem_filter.mp hc).2)

theorem gap_total (h : a.Parameters r) (hn : 0 < n) (hl : (10:ℝ)^100 ≤ Real.log n)
    (G : Grid n → Cuts a.q) (hg : ∀ x ∈ a.sites, (G x).Good n) :
    (∑ x ∈ a.sites, (a.site x).b *
      ((11 * ∑ c ∈ a.gapPairs x (G x), a.pairWeight x c) / Partner.margin n)) ≤ tol^2/96*n := by
  refine (sum_le_sum fun x hx => mul_le_mul_of_nonneg_left
    (a.gap_rate h hn hl (hg x hx) x) (a.site x).nonneg).trans ?_
  rw [← sum_mul]
  exact (mul_le_mul_of_nonneg_right (a.mass_cap h hn)
    (show (0:ℝ) ≤ tol^2/864 by positivity)).trans_eq (by ring)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.gap_sub
#print axioms NTL157.GridLine.Design.gap_safe
#print axioms NTL157.GridLine.Design.gap_rate
#print axioms NTL157.GridLine.Design.gap_total
