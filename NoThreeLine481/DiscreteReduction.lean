import NoThreeLine.ScheduleFiveCauseOutput
import NoThreeLine.ScheduleTagInput
import NoThreeLine481.VariableCapacityTails

/-! Expected output of a binary schedule from its discrete geometric bounds.
The number of phases and all parameters are fixed as the board grows. -/
set_option autoImplicit false
set_option maxHeartbeats 4000000
noncomputable section
open MeasureTheory Filter
open scoped BigOperators Topology

namespace NoThreeLine481
open NoThreeLine AuxiliaryODE BirthWitness FinitePhase FiniteDirections
  PrimitiveLines SpecifiedBoardCount

/-- K and ρ are the two line guards. H and lam bound the scheduled loads;
a bounds the deadline pair sum after division by log n. -/
structure ReductionParameters where
  Γ : Finset ZPoint
  K : ℝ
  ρ : ℝ
  T : ℝ
  H : ℝ
  lam : ℝ
  a : ℝ
  d : ℝ
  γ : ℝ
  ζ : ℝ
  hK₀ : 0 ≤ K
  hK₂ : K < 2
  hρ₀ : 0 < ρ
  hρ₁ : ρ ≤ 1
  hT : 0 ≤ T
  hH : H < K
  hlam : lam < 1-ρ
  ha : 0 ≤ a
  had : a < d
  hdγ : d < γ
  hγ : γ < 1
  hζ : 0 < ζ
  hζd : ζ < 1-d

structure BinaryBoardSchedule (n J : ℕ) where
  schedule : Schedule J
  mask : Fin J → Grid n → ℝ
  binary : ∀ j q, mask j q = 0 ∨ mask j q = 1

namespace BinaryBoardSchedule
variable {n J : ℕ}

theorem mask_bounds (b : BinaryBoardSchedule n J) (j : Fin J) (p : Grid n) :
    0 ≤ b.mask j p ∧ b.mask j p ≤ 1 := by
  rcases b.binary j p with h | h <;> simp [h]

def mass (b : BinaryBoardSchedule n J) : ℝ := b.schedule.boardInputMass b.mask

structure MeetsBounds (b : BinaryBoardSchedule n J) (P : ReductionParameters) : Prop where
  total : b.schedule.total ≤ P.T
  designated : ∀ L ∈ specifiedBoardLines n P.Γ,
    (∑ q ∈ L.val, b.schedule.cumulative (fun j => b.mask j q) b.schedule.total)/(n:ℝ) ≤ P.H
  ordinary : ∀ (p : Grid n) (L : RootBoardLineIndex p), ¬specified P.Γ L.val →
    (∑ q ∈ L.val.val.erase p, b.schedule.cumulative (fun j => b.mask j q) b.schedule.total)/
      (n:ℝ) ≤ P.lam
  pairs : ∀ p : Grid n, 0 < scheduleProcessDeadline b.schedule b.mask p →
    normalizedPairSum p (fun q => b.schedule.cumulative (fun j => b.mask j q)
      (scheduleProcessDeadline b.schedule b.mask p)) ≤ P.a*Real.log n

private theorem cap_one_le (P : ReductionParameters) (hn : 0 < n) : 1 ≤ (n:ℝ)^P.d :=
  Real.one_le_rpow (by exact_mod_cast (show 1 ≤ n from hn)) (P.ha.trans P.had.le)

/-- The mean, under the original board clock law, divided by the side length.
The value at zero is immaterial for convergence at infinity. -/
def meanDensity (b : BinaryBoardSchedule n J) (P : ReductionParameters) : ℝ :=
  if hn : 0 < n then
    let B := (n:ℝ)^P.d
    (∫ ω, ((scheduleProcessOutput b.schedule b.mask b.mask_bounds P.Γ B P.K P.ρ
      ((n:ℝ)^(-P.ζ)) ((n:ℝ)^P.γ) hn (cap_one_le P hn) ω).val.physical.process.selected.card : ℝ)
        ∂boardClockMeasure n (B/n)) / n
  else 0

theorem eventually_mean_bounds (P : ReductionParameters) (hJ : 0 < J) (tol : ℝ) (htol : 0 < tol) :
    ∀ᶠ n : ℕ in atTop, ∀ b : BinaryBoardSchedule n J, b.MeetsBounds P →
      (1-tol)*b.mass ≤ b.meanDensity P ∧ b.meanDensity P ≤ b.mass := by
  let κ := tol/5
  have hκ : 0 < κ := by dsimp [κ]; positivity
  have hd := P.ha.trans P.had.le
  obtain ⟨nW, _, hW⟩ := weight_eta_virtual_small_of_pair_budget P.Γ P.K P.ρ P.T P.a P.d
    P.γ P.ζ κ P.hK₀ P.hK₂ P.hρ₀ P.hρ₁ P.hT P.ha P.had P.hdγ P.hγ P.hζ P.hζd hκ
  obtain ⟨nC, _, hC⟩ := binary_clock_small_of_capacity_gap P.K P.T P.H P.d P.γ κ P.Γ J
    P.hT hJ P.hK₀ P.hK₂ P.hH hd P.hdγ.le P.hγ hκ
  obtain ⟨nT, _, hTag⟩ := exists_uniform_schedule_tagCause_threshold J P.T P.lam P.ρ P.d
    P.ζ κ P.hT P.hlam (P.hdγ.trans P.hγ) P.hζ hκ
  filter_upwards [eventually_ge_atTop nW, eventually_ge_atTop nC, eventually_ge_atTop nT,
    eventually_ge_atTop 1] with n hnW hnC hnT hn
  intro b hb
  have hnR : 0 < (n:ℝ) := by exact_mod_cast (show 0 < n from hn)
  let B := (n:ℝ)^P.d
  let ε := (n:ℝ)^(-P.ζ)
  let M := (n:ℝ)^P.γ
  have hB := cap_one_le P hn
  have hε : 0 < ε := Real.rpow_pos_of_pos hnR _
  let cs := scheduleSharedPhases b.schedule b.mask b.mask_bounds P.Γ B P.K P.ρ
  let deadline := scheduleProcessDeadline b.schedule b.mask
  have hLoss := scheduleCutLoss_le_exposure_mul_of_used b.schedule b.mask b.mask_bounds P.Γ
    B P.K P.ρ ε M hn hB tol (by
      intro p hp
      let μ := phasePointMeasure cs ε M deadline 0 hn hB p J
      letI := phasePointMeasure_probability cs ε M deadline 0 hn hB p J
      let e := augInitialState B hB deadline 0
      have hu := measureReal_union_le (μ:=μ)
        (scheduledActualWeightCapBefore cs ε M deadline 0 hn e p J)
        (scheduledNonWeightBoundaryBefore cs ε M deadline 0 hn e p J)
      have hv := scheduledNonWeightBoundary_real_le_four cs ε M deadline 0 hn e p J μ
      obtain ⟨hw, he, hvrt⟩ := hW n hnW J b.schedule b.mask b.mask_bounds p hb.total hp (hb.pairs p hp)
      have hc := hC n hnC b.schedule b.mask b.mask_bounds B P.ρ ε hε hn hB le_rfl
        hb.total b.binary hb.designated p
      have ht := hTag n hnT B b.schedule b.mask b.mask_bounds P.Γ P.K M p hn hB
        (augInitialState_active_of_before_deadline B hB deadline 0 p hp)
        P.hK₂ b.binary le_rfl hb.total (hb.ordinary p)
      change μ.real (scheduledRetirementCauseEvent cs ε M deadline 0 hn e p J) ≤ tol
      unfold scheduledRetirementCauseEvent
      dsimp only [μ, e, cs, deadline, B, ε, M] at hu hv hw he hvrt hc ht ⊢
      linarith only [hu, hv, hw, he, hvrt, hc, ht.le, show 5*κ = tol by dsimp [κ]; ring])
  have hnonneg := (totalScheduledCutLoss_bounds cs ε M deadline 0 hn hB J).1
  have hmass := scheduleExposure_eq_boardInputMass b.schedule b.mask b.mask_bounds P.Γ B P.K P.ρ hn
  have hexposure := scheduleExposure_eq b.schedule b.mask b.mask_bounds P.Γ B P.K P.ρ
  rw [hmass] at hLoss
  unfold meanDensity
  simp only [dif_pos (show 0 < n from hn), schedule_card_loss]
  rw [← hexposure, hmass]
  change 0 ≤ scheduleCutLoss b.schedule b.mask b.mask_bounds P.Γ B P.K P.ρ ε M hn hB at hnonneg
  constructor
  · apply (le_div_iff₀ hnR).2
    dsimp only [mass, B, ε, M] at hLoss ⊢
    nlinarith only [hLoss]
  · apply (div_le_iff₀ hnR).2
    dsimp only [mass, B, ε, M] at hnonneg ⊢
    linarith only [hnonneg, mul_comm (n:ℝ) (b.schedule.boardInputMass b.mask)]

/-- Convergence of the actual mean for a family of boards. The limit of the
deterministic Riemann sums and the three geometric bounds are the inputs. -/
theorem meanDensity_tendsto (P : ReductionParameters) (hJ : 0 < J)
    (boards : ∀ n, BinaryBoardSchedule n J) (A : ℝ)
    (hgeom : ∀ᶠ n in atTop, (boards n).MeetsBounds P)
    (hmass : Tendsto (fun n => (boards n).mass) atTop (𝓝 A)) :
    Tendsto (fun n => (boards n).meanDensity P) atTop (𝓝 A) := by
  apply Metric.tendsto_nhds.mpr
  intro ε hε
  let C := |A|+1
  have hC : 0 < C := by dsimp [C]; positivity
  have hAC : A < C := by dsimp [C]; linarith [le_abs_self A]
  let tol := (ε/2)/C
  have htol : 0 < tol := div_pos (half_pos hε) hC
  have hid : tol*C = ε/2 := div_mul_cancel₀ _ hC.ne'
  filter_upwards [eventually_mean_bounds P hJ tol htol, hgeom,
    (Metric.tendsto_nhds.mp hmass) (ε/2) (half_pos hε),
    hmass.eventually (gt_mem_nhds hAC)] with n hbounds hg hnear hsize
  obtain ⟨hlo, hhi⟩ := hbounds (boards n) hg
  rw [Real.dist_eq, abs_lt] at hnear ⊢
  have hcost : tol*(boards n).mass ≤ ε/2 :=
    (mul_le_mul_of_nonneg_left hsize.le htol.le).trans hid.le
  constructor <;> nlinarith only [hnear.1, hnear.2, hlo, hhi, hcost, hε]

theorem exists_noThree_above_mean (P : ReductionParameters) (b : BinaryBoardSchedule n J)
    (hn : 0 < n) : ∃ S : Finset (Grid n), NoThree S ∧
      b.meanDensity P * (n:ℝ) ≤ S.card := by
  obtain ⟨S, hS, hcard⟩ := schedule_exists_noThree_ge_exposure_sub_loss b.schedule b.mask
    b.mask_bounds P.Γ ((n:ℝ)^P.d) P.K P.ρ ((n:ℝ)^(-P.ζ)) ((n:ℝ)^P.γ) hn (cap_one_le P hn)
  refine ⟨S, hS, ?_⟩
  unfold meanDensity
  rw [dif_pos hn, div_mul_cancel₀ _ (by exact_mod_cast hn.ne'), schedule_card_loss]
  exact hcard

theorem eventually_exists_noThree_of_lt_mass (P : ReductionParameters) (hJ : 0 < J)
    (boards : ∀ n, BinaryBoardSchedule n J) {c A : ℝ} (hc : c < A)
    (hgeom : ∀ᶠ n in atTop, (boards n).MeetsBounds P)
    (hmass : Tendsto (fun n => (boards n).mass) atTop (𝓝 A)) :
    ∀ᶠ n in atTop, ∃ S : Finset (Grid n), NoThree S ∧ c*(n:ℝ) ≤ S.card := by
  have hmean := meanDensity_tendsto P hJ boards A hgeom hmass
  filter_upwards [hmean.eventually (lt_mem_nhds hc), eventually_ge_atTop 1] with n hcn hn
  obtain ⟨S, hS, hcard⟩ := exists_noThree_above_mean P (boards n) hn
  exact ⟨S, hS, (mul_le_mul_of_nonneg_right hcn.le (Nat.cast_nonneg n)).trans hcard⟩

end BinaryBoardSchedule
end NoThreeLine481

#print axioms NoThreeLine481.BinaryBoardSchedule.meanDensity_tendsto
#print axioms NoThreeLine481.BinaryBoardSchedule.eventually_exists_noThree_of_lt_mass
