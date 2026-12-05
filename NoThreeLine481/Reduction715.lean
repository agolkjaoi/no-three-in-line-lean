import NoThreeLine.SpecifiedDirectionGamma16
import NoThreeLine481.DiscreteReduction

/-! December corollary with explicit deterministic premises on binary boards.
The fixed phase count may include the layers of a binary refinement. -/
set_option autoImplicit false
noncomputable section
open Filter
open scoped Topology

namespace NoThreeLine481.Reduction715
open NoThreeLine BinaryBoardSchedule

def parameters : ReductionParameters where
  Γ := gamma16
  K := 399/200
  ρ := 1/8
  T := 2000
  H := 3989/2000
  lam := 4/5
  a := 9999997/10000000
  d := 9999998/10000000
  γ := 9999999/10000000
  ζ := 1/100000000
  hK₀ := by norm_num
  hK₂ := by norm_num
  hρ₀ := by norm_num
  hρ₁ := by norm_num
  hT := by norm_num
  hH := by norm_num
  hlam := by norm_num
  ha := by norm_num
  had := by norm_num
  hdγ := by norm_num
  hγ := by norm_num
  hζ := by norm_num
  hζd := by norm_num

def publishedMass : ℝ := 30967031198126114543182599/20480000000000000000000000

/-- These rational inequalities leave room for finite-board errors between the
published continuum bounds and the discrete hypotheses. -/
theorem parameter_margins :
    (4387227673944663999/2500000000000000:ℝ)*(100003/100000) < parameters.T ∧
    (1994243/1000000:ℝ) < parameters.H ∧
    (799306/1000000:ℝ) < parameters.lam ∧
    (9999996/10000000:ℝ) < parameters.a ∧
    (75603/50000:ℝ) < publishedMass := by
  norm_num [parameters, publishedMass]

theorem conditional_output {J : ℕ} (hJ : 0 < J) (boards : ∀ n, BinaryBoardSchedule n J)
    (hgeom : ∀ᶠ n in atTop, (boards n).MeetsBounds parameters)
    (hmass : Tendsto (fun n => (boards n).mass) atTop (𝓝 publishedMass)) :
    Tendsto (fun n => (boards n).meanDensity parameters) atTop (𝓝 publishedMass) ∧
      ∀ᶠ n in atTop, ∃ S : Finset (Grid n), NoThree S ∧ 75603*n ≤ 50000*S.card := by
  refine ⟨meanDensity_tendsto parameters hJ boards publishedMass hgeom hmass, ?_⟩
  filter_upwards [eventually_exists_noThree_of_lt_mass parameters hJ boards
    parameter_margins.2.2.2.2 hgeom hmass] with n hn
  obtain ⟨S, hS, hcard⟩ := hn
  refine ⟨S, hS, ?_⟩
  have h : (75603:ℝ)*n ≤ 50000*S.card := by linarith only [hcard]
  exact_mod_cast h

#print axioms parameter_margins
#print axioms conditional_output
end NoThreeLine481.Reduction715
