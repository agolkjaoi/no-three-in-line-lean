import NTL157.GridDesign

/-!
The inputs are indexed by the board and the ranking. The conclusion
about the selected field uses complete lines, even at empty pivots,
and one sum over the union of the two disjoint direction ranges.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Plane
open scoped Classical

theorem split_disjoint (H n : ℕ) : Disjoint (dirs 0 H) (dirs H n) := by
  refine disjoint_left.mpr fun d hd hd' => ?_
  exact (not_lt_of_ge (mem_dirs.mp hd).2.2) (mem_dirs.mp hd').2.1

namespace Design
variable {n L M : ℕ} [Fact M.Prime] {E : Type} {μ ε : ℝ} (a : Design n L M E)

structure Field (f : Grid n → ℝ) : Prop where
  support : ∀ x, 0 < f x → x ∈ a.sites
  small : ∀ x, 0 ≤ f x ∧ f x ≤ 1/(2*a.U)
  risk : ∀ x, 0 < f x →
    (∑ d ∈ dirs 0 a.H ∪ dirs a.H n, Pairs.risk (a.prev x d) f) ≤ a.A x + a.B x + 3*a.T x
  high : ∀ x, ∀ d ∈ dirs a.H n, ∑ j ∈ line x d, f j ≤ a.cap
  low : ∀ x, ∀ d ∈ dirs 0 a.H,
    (∑ j ∈ line x d, f j) ≤ (∑ j ∈ line x d, (a.site j).b) + 1/a.U

variable [NeZero L]

theorem field (b : a.Margins ε) {f : Grid n → ℝ}
    (hf : a.plan.Ready (a.lines b) f) : a.Field f := by
  refine ⟨hf.support,hf.small,?_,?_,?_⟩
  · intro x hx
    rw [sum_union (split_disjoint a.H n)]
    exact hf.risk x hx
  · intro x d hd
    exact hf.high (line x d) (line_mem x hd)
  · intro x d hd
    by_cases h : ∃ y ∈ line x d, 0 < f y
    · obtain ⟨y,hy,hfy⟩ := h
      have hc := hf.low y hfy d hd (notMem_erase y (line y d))
      change (∑ j ∈ insert y ((line y d).erase y), f j) ≤
        (∑ j ∈ insert y ((line y d).erase y), (a.site j).b) + 1/a.U at hc
      rwa [insert_erase (self y d),line_eq hy] at hc
    · have hzero : ∑ j ∈ line x d, f j = 0 := by
        apply sum_eq_zero
        intro j hj
        exact le_antisymm (le_of_not_gt (fun hp => h ⟨j,hj,hp⟩)) (hf.small j).1
      rw [hzero]
      exact add_nonneg (sum_nonneg fun j _ => (a.site j).nonneg)
        (div_nonneg zero_le_one (a.lines b).up.le)

/-- No filtration or direction data are required of the sweep. -/
def Sweeps (μ ε : ℝ) : Prop :=
  ∀ f : Grid n → ℝ, a.Field f → (μ-3*ε)*n < ∑ x ∈ a.sites, f x →
    Nonempty (BoardSweep n (∑ x ∈ a.sites, f x) ε)

variable [Fintype E] [Nonempty E]

theorem selected (b : a.Margins ε) (e : a.Estimates μ ε) (he : 0 < ε) :
    ∃ f : Grid n → ℝ, a.Field f ∧ (μ-3*ε)*n < ∑ x ∈ a.sites, f x := by
  obtain ⟨f,hf,hm⟩ := a.plan.selected_of_lines (a.lines b) (a.remaining b e) he
  exact ⟨f,a.field b hf,hm⟩

theorem finish (b : a.Margins tol) (e : a.Estimates tableMass tol)
    (sw : a.Sweeps tableMass tol) :
    ∃ s : Finset (Grid n), NoThree s ∧ 157802*n ≤ 100000*s.card :=
  a.plan.finish_lines (a.lines b) (a.remaining b e)
    (fun f hf hm => sw f (a.field b hf) hm)
end Design

def Inputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E),
    a.Margins tol ∧ a.Estimates tableMass tol ∧ a.Sweeps tableMass tol

theorem target_of_grid_inputs (h : Inputs) : Target157802 := by
  obtain ⟨N,h⟩ := h
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨L,M,hL,hM,E,fE,ne,a,b,e,sw⟩ := h n hn
  exact a.finish b e sw

end NTL157.GridLine

#print axioms NTL157.GridLine.split_disjoint
#print axioms NTL157.GridLine.Design.field
#print axioms NTL157.GridLine.Design.selected
#print axioms NTL157.GridLine.Design.finish
#print axioms NTL157.GridLine.target_of_grid_inputs
