import NTL157.StaticSweep

/-! Finite application and large-board implication for the corrected
table. The construction of the filter design and the bounds on its
mean, loads and numerical scales remain separate obligations. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open NoThreeLine

theorem static_extract {n L M : ℕ} [NeZero L] [Fact M.Prime]
    {E : Type} [Fintype E] [Nonempty E] (a : Design n L M E)
    {w : Design.Tuning} (mg : a.Margins tol) (e : a.Estimates tableMass tol)
    (z : a.Tests tol w) :
    ∃ s : Finset (Grid n), NoThree s ∧ 157802*n ≤ 100000*s.card :=
  a.sweep_finish mg e (a.static_certificates mg z tableMass)

def StaticInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (w : Design.Tuning), a.Margins tol ∧ a.Estimates tableMass tol ∧ a.Tests tol w

theorem target_of_static_inputs (z : StaticInputs) : Target157802 := by
  obtain ⟨N,h⟩ := z
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨_,_,_,_,_,_,_,a,w,mg,e,tests⟩ := h n hn
  exact static_extract a mg e tests

end NTL157.GridLine

#print axioms NTL157.GridLine.static_extract
#print axioms NTL157.GridLine.target_of_static_inputs
