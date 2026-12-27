import NTL157.GridRisk

/-!
Retain the exact compensated weight of each surviving role. The sweep
can use the individual width, even if the worst role has a larger gain.
Here the risk is written as a sum over z before y before x.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Plane
open scoped Classical

namespace Design

variable {n L M : ℕ} [Fact M.Prime] {E : Type} {μ ε : ℝ} (a : Design n L M E)

def price (x y z : Grid n) (f : Grid n → ℝ) :=
  if a.rank z < a.rank y ∧ orientedArea x y z = 0 then f y * f z else 0

def orderedRisk (x : Grid n) (f : Grid n → ℝ) :=
  ∑ y ∈ a.earlier x, ∑ z ∈ a.earlier x, a.price x y z f

theorem split_pair {x y z : Grid n} (hy : y ∈ a.earlier x) (hz : z ∈ a.earlier x)
    (f : Grid n → ℝ) :
    (if y ≠ z ∧ orientedArea x y z = 0 then f y * f z else 0) =
      a.price x y z f + a.price x z y f := by
  have he : orientedArea x z y = -orientedArea x y z := by unfold orientedArea; ring
  unfold price
  simp only [he, neg_eq_zero]
  by_cases h : y = z
  · simp [h]
  have hr : a.rank y ≠ a.rank z :=
    fun ht => h (a.inj (mem_filter.mp hy).1 (mem_filter.mp hz).1 ht)
  rcases lt_or_gt_of_ne hr with hr|hr
  · simp [h,hr,not_lt_of_ge hr.le,mul_comm]
  · simp [h,hr,not_lt_of_ge hr.le]

theorem ordered_eq (x : Grid n) (f : Grid n → ℝ) :
    a.orderedRisk x f = a.areaRisk x f := by
  let g (y z : Grid n) := a.price x y z f
  have he : (∑ y ∈ a.earlier x, ∑ z ∈ a.earlier x,
      if y ≠ z ∧ orientedArea x y z = 0 then f y * f z else 0) =
      ∑ y ∈ a.earlier x, ∑ z ∈ a.earlier x, (g y z + g z y) :=
    sum_congr rfl fun _ hy => sum_congr rfl fun _ hz => a.split_pair hy hz f
  rw [areaRisk,he]
  simp only [sum_add_distrib]
  rw [sum_comm (f := fun y z => g z y)]
  change a.orderedRisk x f = (a.orderedRisk x f + a.orderedRisk x f)/2
  ring

/-- The positive value of each selected site can be read off before the draw. -/
structure Exact (f : Grid n → ℝ) : Prop extends a.Field f where
  value : ∀ j, 0 < f j → f j = (a.site j).b * (a.layout.P (a.layout.role j)/2)

theorem Exact.bound {f : Grid n → ℝ} (hf : a.Exact f) (j : Grid n) (hj : 0 < f j) :
    f j ≤ a.C * a.layout.P (a.layout.role j) / (2*n) := by
  rw [hf.value j hj, ← a.layout.gain j]
  exact a.layout.site_allow j

theorem Exact.risk_ordered {f : Grid n → ℝ} (hf : a.Exact f)
    (j : Grid n) (hj : 0 < f j) :
    a.orderedRisk j f ≤ a.A j + a.B j + 3*a.T j := by
  rw [a.ordered_eq]
  exact Field.area a hf.toField j hj

variable [NeZero L] [Fintype E]

omit [Fintype E] in
theorem value_of_cut (o : Draw L E (ZMod M)) (j : Grid n)
    (hj : 0 < a.plan.cut ε o j) :
    a.plan.cut ε o j = (a.site j).b * (a.layout.P (a.layout.role j)/2) := by
  rw [← a.layout.gain]
  rw [Plan.cut_eq] at hj ⊢
  split at hj
  · rename_i h
    rw [if_pos h]
    rw [Plan.marked] at hj ⊢
    split at hj
    · exact (lt_irrefl _ hj).elim
    · rename_i hn
      rw [if_neg hn]
      rw [Site.raw_formula] at hj ⊢
      split at hj
      · rename_i hp
        rw [if_pos hp]
        rfl
      · exact (lt_irrefl _ hj).elim
  · exact (lt_irrefl _ hj).elim

/-- Only the deterministic properties of the surviving field enter this premise. -/
def ExactSweeps (μ ε : ℝ) : Prop :=
  ∀ f : Grid n → ℝ, a.Exact f → (μ-3*ε)*n < ∑ x ∈ a.sites, f x →
    Nonempty (BoardSweep n (∑ x ∈ a.sites, f x) ε)

variable [Nonempty E]

theorem exact_selected (b : a.Margins ε) (e : a.Estimates μ ε) (he : 0 < ε) :
    ∃ f : Grid n → ℝ, a.Exact f ∧ (μ-3*ε)*n < ∑ x ∈ a.sites, f x := by
  have hn : 0 < n := Nat.cast_pos.mp
    (show 0 < (n:ℝ) by rw [← b.root]; exact pow_pos (a.lines b).up _)
  have hb := a.plan.bounds_of_lines (a.lines b) (a.remaining b e)
  obtain ⟨o, ho⟩ := a.plan.board.filtered hn he (a.plan.board_bounds hb)
  exact ⟨a.plan.cut ε o,⟨a.field b (a.plan.ready (a.lines b) o _ (a.plan.safe hb o)),
    a.value_of_cut o⟩,ho.trans_eq (a.plan.mass_eq ε o)⟩

theorem exact_finish (b : a.Margins tol) (e : a.Estimates tableMass tol)
    (sw : a.ExactSweeps tableMass tol) :
    ∃ s : Finset (Grid n), NoThree s ∧ 157802*n ≤ 100000*s.card := by
  have hn : 0 < n := Nat.cast_pos.mp
    (show 0 < (n:ℝ) by rw [← b.root]; exact pow_pos (a.lines b).up _)
  have hb := a.plan.bounds_of_lines (a.lines b) (a.remaining b e)
  apply a.plan.board.finish hn (a.plan.board_bounds hb)
  intro o ho
  rw [a.plan.mass_eq] at ho ⊢
  exact sw _ ⟨a.field b (a.plan.ready (a.lines b) o _ (a.plan.safe hb o)),a.value_of_cut o⟩ ho

end Design

def ExactInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E),
    a.Margins tol ∧ a.Estimates tableMass tol ∧ a.ExactSweeps tableMass tol

theorem target_of_exact_inputs (h : ExactInputs) : Target157802 := by
  obtain ⟨N,h⟩ := h
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨L,M,hL,hM,E,fE,ne,a,b,e,sw⟩ := h n hn
  exact a.exact_finish b e sw

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.ordered_eq
#print axioms NTL157.GridLine.Design.Exact.bound
#print axioms NTL157.GridLine.Design.Exact.risk_ordered
#print axioms NTL157.GridLine.Design.value_of_cut
#print axioms NTL157.GridLine.Design.exact_selected
#print axioms NTL157.GridLine.Design.exact_finish
#print axioms NTL157.GridLine.target_of_exact_inputs
