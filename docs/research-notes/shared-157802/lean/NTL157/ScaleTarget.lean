import NTL157.ScaleRates

/-! The three sweep payments are uniformly small once the preselection
risk and line load have fixed positive slack. The absolute log correction
may be arbitrarily large provided it is independent of the board. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Scale

theorem test_cutoff {ε C loss : ℝ} (he : 0 < ε) (he1 : ε ≤ 1)
    (hc : 0 < C) (hloss : 0 < loss) (H : ℝ) (Q : ℕ) :
    ∃ N : ℕ, ∀ n : ℕ, N ≤ n → ∀ {L M : ℕ} [NeZero L] [Fact M.Prime]
      {E : Type} [Fintype E] (a : Design n L M E) {μ : ℝ},
      a.Margins loss → a.Estimates μ loss → a.Growth ε C H Q →
      ∃ w : Design.Tuning, a.Tests loss w := by
  have ht : 0 < loss/4 := by positivity
  obtain ⟨t,b,d,e,k,p⟩ := choose_fixed he he1 hc ht
  obtain ⟨N,hN⟩ := p.large hc ht (4*Q*C) H
  refine ⟨N,?_⟩
  intro n hn L M nz hp E fe a μ mg es hg
  obtain ⟨y,g,hy⟩ := hN n hn a.U (a.lines mg).up mg.root
  exact ⟨_,a.fixed_tests mg es hg p hy⟩

def GrowthInputs : Prop :=
  ∃ (ε C H : ℝ) (Q : ℕ), 0 < ε ∧ ε ≤ 1 ∧ 0 < C ∧
    ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
      (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E),
      a.Margins tol ∧ a.Estimates tableMass tol ∧ a.Growth ε C H Q

theorem static_of_growth (z : GrowthInputs) : StaticInputs := by
  obtain ⟨ε,C,H,Q,he,he1,hc,N,h⟩ := z
  obtain ⟨N',h'⟩ := test_cutoff he he1 hc (show 0 < tol by norm_num [tol]) H Q
  refine ⟨max N N',?_⟩
  intro n hn
  obtain ⟨L,M,nz,hp,E,fe,ne,a,mg,es,hg⟩ := h n ((le_max_left _ _).trans hn)
  obtain ⟨w,hw⟩ := h' n ((le_max_right _ _).trans hn) a mg es hg
  exact ⟨L,M,nz,hp,E,fe,ne,a,w,mg,es,hw⟩

theorem target_of_growth (z : GrowthInputs) : Target157802 :=
  target_of_static_inputs (static_of_growth z)

end NTL157.GridLine

#print axioms NTL157.GridLine.test_cutoff
#print axioms NTL157.GridLine.static_of_growth
#print axioms NTL157.GridLine.target_of_growth
