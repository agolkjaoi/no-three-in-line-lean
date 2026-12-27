import NTL157.ScaleRaw

/-! Final large-board statement with no sweep parameters or cost tests.
The raw tail, original geometry and arithmetic design still need proofs. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Slack Finset NoThreeLine
open scoped Classical

def RawInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (r : Fin a.q → Table.Role), a.Raw r

theorem growth_of_raw (z : RawInputs) : GrowthInputs := by
  obtain ⟨N,h⟩ := z
  obtain ⟨N',h'⟩ := Scale.large_root (10^60) 1
  refine ⟨gamma/8,9,Real.log (9*1024),21,by norm_num [gamma],
    by norm_num [gamma],by norm_num,max N N',?_⟩
  intro n hn
  obtain ⟨L,M,nz,hp,E,fe,ne,a,r,p⟩ := h n ((le_max_left _ _).trans hn)
  obtain ⟨y,hy,h1,hu,_,hl,_⟩ := h' n ((le_max_right _ _).trans hn) a.U p.positive p.root
  have hU : (10:ℝ)^60 ≤ a.U := by
    rw [← hu]
    exact hy.trans (le_self_pow₀ h1 (by decide))
  have hh := a.raw_profile p hl
  obtain ⟨mg,es⟩ := (a.funded r).profile_margins hh hU hl
  exact ⟨L,M,nz,hp,E,fe,ne,a.funded r,mg,es,(a.funded r).profile_growth hh⟩

theorem target_of_raw (z : RawInputs) : Target157802 :=
  target_of_growth (growth_of_raw z)

end NTL157.GridLine

#print axioms NTL157.GridLine.growth_of_raw
#print axioms NTL157.GridLine.target_of_raw
