import NoThreeLine481.FractionalGeometry
import NoThreeLine481.WeightedClock
import NoThreeLine481.WeightedTag

/-! The analytic reduction for fractional rectangular schedules on the original
board. Neither the phase partition nor the last-positive deadlines are refined. -/
set_option autoImplicit false
set_option maxHeartbeats 4000000
noncomputable section
open MeasureTheory Filter
open scoped BigOperators Topology
namespace NoThreeLine481.RectangularSchedule
open NoThreeLine AuxiliaryODE BirthWitness FinitePhase FiniteDirections
  PrimitiveLines SpecifiedBoardCount
variable {ι : Type*} {J n : ℕ}

private theorem cap_one_le (P : ReductionParameters) (hn : 0 < n) : 1 ≤ (n:ℝ)^P.d :=
  Real.one_le_rpow (by exact_mod_cast (show 1 ≤ n from hn)) (P.ha.trans P.had.le)

/-- The selected set for a realization of the board clocks. -/
def output (f : RectangularSchedule ι J) (P : ReductionParameters) (n : ℕ)
    (ω : BoardClockPath n) : Finset (Grid n) :=
  if hn : 0 < n then
    (scheduleProcessOutput f.times f.mask f.mask_bounds P.Γ ((n:ℝ)^P.d) P.K P.ρ
      ((n:ℝ)^(-P.ζ)) ((n:ℝ)^P.γ) hn (cap_one_le P hn) ω).val.physical.process.selected
  else ∅

theorem output_legal (f : RectangularSchedule ι J) (P : ReductionParameters) (n : ℕ)
    (ω : BoardClockPath n) : NoThree (f.output P n ω) := by
  by_cases hn : 0 < n
  · simpa only [output, dif_pos hn, scheduleProcessOutput] using scheduleProcessState_noThree f.times f.mask f.mask_bounds
      P.Γ ((n:ℝ)^P.d) P.K P.ρ ((n:ℝ)^(-P.ζ)) ((n:ℝ)^P.γ) hn (cap_one_le P hn) J ω
  · simp [output,hn,NoThree]

/-- The actual expected cardinality divided by the side length. -/
def meanDensity (f : RectangularSchedule ι J) (P : ReductionParameters) (n : ℕ) : ℝ :=
  (∫ ω, ((f.output P n ω).card : ℝ) ∂boardClockMeasure n (((n:ℝ)^P.d)/n)) / n

theorem output_card_integrable (f : RectangularSchedule ι J) (P : ReductionParameters) (n : ℕ) :
    Integrable (fun ω => ((f.output P n ω).card : ℝ)) (boardClockMeasure n (((n:ℝ)^P.d)/n)) := by
  by_cases hn : 0 < n
  · simpa only [output,dif_pos hn] using scheduleOutput_card_integrable f.times f.mask f.mask_bounds
      P.Γ ((n:ℝ)^P.d) P.K P.ρ ((n:ℝ)^(-P.ζ)) ((n:ℝ)^P.γ) hn (cap_one_le P hn)
  · simp [output,hn]

private theorem eventually_mean_bounds (f : RectangularSchedule ι J) (P : ReductionParameters)
    (hJ : 0 < J) (sieve : AngularSieve) (g : f.GeometricBounds P sieve) (tol : ℝ) (htol : 0 < tol) :
    ∀ᶠ n : ℕ in atTop, (1-tol)*f.times.boardInputMass (f.mask (n := n)) ≤ f.meanDensity P n ∧
      f.meanDensity P n ≤ f.times.boardInputMass (f.mask (n := n)) := by
  let κ := tol/5
  have hκ : 0 < κ := by dsimp [κ]; positivity
  obtain ⟨nW, _, hW⟩ := weight_eta_virtual_small_of_pair_budget P.Γ P.K P.ρ P.T P.a P.d
    P.γ P.ζ κ P.hK₀ P.hK₂ P.hρ₀ P.hρ₁ P.hT P.ha P.had P.hdγ P.hγ P.hζ P.hζd hκ
  obtain ⟨nC, _, hC⟩ := WeightedClock.weighted_clock_small f.cellCount J hJ P κ hκ
  obtain ⟨nT, _, hTag⟩ := weighted_tag_small f.cellCount P.T P.lam P.ρ P.d
    P.ζ κ P.hT P.hlam (P.hdγ.trans P.hγ) P.hζ hκ
  filter_upwards [eventually_ge_atTop nW, eventually_ge_atTop nC, eventually_ge_atTop nT,
    eventually_ge_atTop 1, f.eventually_board_geometry P sieve g] with n hnW hnC hnT hn hg
  obtain ⟨hspec, hord, hpairs⟩ := hg
  have hnR : 0 < (n:ℝ) := by exact_mod_cast (show 0 < n from hn)
  let B := (n:ℝ)^P.d
  let ε := (n:ℝ)^(-P.ζ)
  let M := (n:ℝ)^P.γ
  have hB := cap_one_le P hn
  have hε : 0 < ε := Real.rpow_pos_of_pos hnR _
  let cs : ℕ → SharedPhase n B := scheduleSharedPhases f.times f.mask f.mask_bounds P.Γ B P.K P.ρ
  let deadline : Grid n → ℝ := scheduleProcessDeadline f.times f.mask
  have hΓ (j : ℕ) : (cs j).directions = P.Γ := scheduleSharedPhases_directions _ _ _ _ _ _ _ j
  have hK (j : ℕ) : (cs j).K = P.K := by dsimp only [cs,scheduleSharedPhases]; split <;> rfl
  have hρ (j : ℕ) : (cs j).rho = P.ρ := by dsimp only [cs,scheduleSharedPhases]; split <;> rfl
  have htime : phaseEndpoint cs 0 J ≤ P.T :=
    (scheduleSharedPhases_total _ _ _ _ _ _ _).trans_le g.time_le
  have hm (j : ℕ) (hj : j < J) : (cs j).mask = sectionCellMask (f.cellsOnBoard n) (f.coefficients j) :=
    (scheduleSharedPhases_mask _ _ _ _ _ _ _ ⟨j,hj⟩).trans (f.mask_eq_sum n ⟨j,hj⟩)
  have hLoss := scheduleCutLoss_le_exposure_mul_of_used f.times f.mask f.mask_bounds P.Γ
    B P.K P.ρ ε M hn hB tol (by
      intro p hp
      let μ := phasePointMeasure cs ε M deadline 0 hn hB p J
      letI := phasePointMeasure_probability cs ε M deadline 0 hn hB p J
      let e := augInitialState B hB deadline 0
      have hu := measureReal_union_le (μ:=μ)
        (scheduledActualWeightCapBefore cs ε M deadline 0 hn e p J)
        (scheduledNonWeightBoundaryBefore cs ε M deadline 0 hn e p J)
      have hv := scheduledNonWeightBoundary_real_le_four cs ε M deadline 0 hn e p J μ
      obtain ⟨hw, he, hvrt⟩ := hW n hnW J f.times f.mask f.mask_bounds p g.time_le hp (hpairs p hp)
      have hc := hC n hnC B cs ε deadline p hn hB hε le_rfl htime hΓ hK
        (f.cellsOnBoard n) f.coefficients f.coefficients_bounds hm
        (fun L hL => (schedule_specifiedClockInput _ _ _ _ _ _ _ L).trans_le (hspec L hL))
      have ht := hTag n hnT B cs M deadline 0 P.Γ p (f.cellsOnBoard n) f.coefficients J hn hB
        (augInitialState_active_of_before_deadline B hB deadline 0 p hp) hΓ
        (fun j => (hK j).trans_lt P.hK₂) (fun j _ => (hρ j).le)
        (fun j _ => f.coefficients_bounds j) hm le_rfl htime
        (fun L hL => (schedule_section_input _ _ _ _ _ _ _ _ p).trans_le (hord p L hL))
      change μ.real (scheduledRetirementCauseEvent cs ε M deadline 0 hn e p J) ≤ tol
      unfold scheduledRetirementCauseEvent
      dsimp only [μ, e, cs, deadline, B, ε, M] at hu hv hw he hvrt hc ht ⊢
      linarith only [hu, hv, hw, he, hvrt, hc, ht.le, show 5*κ = tol by dsimp [κ]; ring])
  have hnonneg := (totalScheduledCutLoss_bounds cs ε M deadline 0 hn hB J).1
  have hmass := scheduleExposure_eq_boardInputMass f.times f.mask f.mask_bounds P.Γ B P.K P.ρ hn
  have hexposure := scheduleExposure_eq (n := n) f.times f.mask f.mask_bounds P.Γ B P.K P.ρ
  rw [hmass] at hLoss
  unfold meanDensity
  simp only [output, dif_pos (show 0 < n from hn), schedule_card_loss]
  rw [← hexposure, hmass]
  change 0 ≤ scheduleCutLoss f.times f.mask f.mask_bounds P.Γ B P.K P.ρ ε M hn hB at hnonneg
  constructor
  · apply (le_div_iff₀ hnR).2
    dsimp only [B, ε, M] at hLoss ⊢
    nlinarith only [hLoss]
  · apply (div_le_iff₀ hnR).2
    dsimp only [B, ε, M] at hnonneg ⊢
    linarith only [hnonneg, mul_comm (n:ℝ) (f.times.boardInputMass (f.mask (n := n)))]

theorem meanDensity_tendsto (f : RectangularSchedule ι J) (P : ReductionParameters)
    (hJ : 0 < J) (sieve : AngularSieve) (g : f.GeometricBounds P sieve) :
    Tendsto (f.meanDensity P) atTop (𝓝 f.mass) := by
  let A := f.mass
  have hmass := f.mass_tendsto
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  let C := |A|+1
  have hC : 0 < C := by dsimp [C]; positivity
  have hAC : A < C := by dsimp [C]; linarith [le_abs_self A]
  let tol := (ε/2)/C
  have htol : 0 < tol := div_pos (half_pos hε) hC
  have hid : tol*C = ε/2 := div_mul_cancel₀ _ hC.ne'
  filter_upwards [f.eventually_mean_bounds P hJ sieve g tol htol,
    (Metric.tendsto_nhds.mp hmass) (ε/2) (half_pos hε),
    hmass.eventually (gt_mem_nhds hAC)] with n hbounds hnear hsize
  obtain ⟨hlo, hhi⟩ := hbounds
  rw [Real.dist_eq, abs_lt] at hnear ⊢
  have hcost : tol*(f.times.boardInputMass (f.mask (n := n))) ≤ ε/2 :=
    (mul_le_mul_of_nonneg_left hsize.le htol.le).trans hid.le
  constructor <;> nlinarith only [hnear.1, hnear.2, hlo, hhi, hcost, hε]

/-- The original finite process is always legal, has limiting mean density equal
to the continuum input mass, and gives a set of density at least every c below
that mass on every sufficiently large board. -/
theorem analytic_reduction (f : RectangularSchedule ι J) (P : ReductionParameters)
    (hJ : 0 < J) (sieve : AngularSieve) (g : f.GeometricBounds P sieve) :
    (∀ n ω, NoThree (f.output P n ω)) ∧ Tendsto (f.meanDensity P) atTop (𝓝 f.mass) ∧
      ∀ c < f.mass, ∀ᶠ n in atTop, ∃ S : Finset (Grid n), NoThree S ∧ c*(n:ℝ) ≤ S.card := by
  have hmean := f.meanDensity_tendsto P hJ sieve g
  refine ⟨f.output_legal P, hmean, ?_⟩
  intro c hc
  filter_upwards [hmean.eventually (lt_mem_nhds hc), eventually_ge_atTop 1] with n hcn hn
  obtain ⟨S,hS,hcard⟩ := schedule_exists_noThree_ge_exposure_sub_loss f.times (f.mask (n := n))
    f.mask_bounds P.Γ ((n:ℝ)^P.d) P.K P.ρ ((n:ℝ)^(-P.ζ)) ((n:ℝ)^P.γ) hn (cap_one_le P hn)
  have he : f.meanDensity P n * n ≤ S.card := by
    simpa only [meanDensity,output,dif_pos (show 0 < n from hn),
      div_mul_cancel₀ _ (by exact_mod_cast (show 0 < n from hn).ne' : (n:ℝ) ≠ 0),schedule_card_loss] using
      (show _ ≤ (S.card : ℝ) from hcard)
  exact ⟨S,hS,(mul_le_mul_of_nonneg_right hcn.le (Nat.cast_nonneg n)).trans he⟩

/-- The earlier binary-board interface is a specialization of the same process. -/
theorem binary_analytic_reduction (f : RectangularSchedule ι J) (binary : f.Binary) (hJ : 0 < J)
    (P : ReductionParameters) (sieve : AngularSieve) (g : f.GeometricBounds P sieve) :
    Tendsto (fun n => (f.board binary n).meanDensity P) atTop (𝓝 f.mass) ∧
      ∀ c < f.mass, ∀ᶠ n in atTop, ∃ S : Finset (Grid n), NoThree S ∧ c*(n:ℝ) ≤ S.card := by
  have he (n : ℕ) : (f.board binary n).meanDensity P = f.meanDensity P n := by
    by_cases hn : 0 < n
    · simp only [BinaryBoardSchedule.meanDensity, meanDensity, output, dif_pos hn]
      rfl
    · simp [BinaryBoardSchedule.meanDensity,meanDensity,output,hn]
  obtain ⟨_,hm,hsets⟩ := f.analytic_reduction P hJ sieve g
  exact ⟨by simpa only [he] using hm, hsets⟩

#print axioms analytic_reduction
#print axioms binary_analytic_reduction
end NoThreeLine481.RectangularSchedule
