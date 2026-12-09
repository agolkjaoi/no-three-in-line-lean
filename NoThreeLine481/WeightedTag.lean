import NoThreeLine481.WeightedTagCredit
import NoThreeLine.SectionTagSmall

/-! The ordinary-line tag probability for the original fractional schedule.
Only the number of cell pieces and the duration bound are fixed as n grows.
The rates, cells and time partition may vary between boards. -/
set_option autoImplicit false
noncomputable section
open MeasureTheory Set
open scoped BigOperators
namespace NoThreeLine481
open NoThreeLine AuxiliaryODE BirthWitness PrimitiveLines FiniteDirections

private theorem tag_subset {n J R : ℕ} {B : ℝ} (cs : ℕ → SharedPhase n B)
    (ε M : ℝ) (deadline : Grid n → ℝ) (start : ℝ) (hn : 0 < n) (hB : 1 ≤ B)
    (Γ : Finset ZPoint) (p : Grid n) (δ margin ρ : ℝ) (hmargin : 0 ≤ margin)
    (hΓ : ∀ j, (cs j).directions = Γ) (hρ : ∀ j < J, (cs j).rho ≤ ρ)
    (cells : Fin R → Finset (Grid n)) (c : ℕ → Fin R → ℝ) (hnonneg : ∀ j < J, ∀ i, 0 ≤ c j i)
    (hm : ∀ j < J, (cs j).mask = sectionCellMask cells (c j))
    (hcost : ∀ j < J, δ*(∑ i, c j i) ≤ margin)
    (hgap : ∀ L : RootBoardLineIndex p, ¬specified Γ L.val → sectionScheduleBudget cs L.val p margin J < 1-ρ) :
    scheduledBoundaryCauseBefore cs ε M deadline start hn (augInitialState B hB deadline start) p .tag J ⊆
      scheduledFiniteCellMaximumBefore cs ε M deadline start Γ p cells δ hn hB J := by
  classical
  rintro ω ⟨N,hN,k,hcause⟩
  by_contra hgood
  let s := (initialGoodPhaseObservation B hB deadline start).val
  let x := phaseObservedStepPair cs ε M deadline start hn s N k ω
  have hbase := phaseObservedStepPair_physical cs ε M deadline start hn s N k ω
  have he := congrArg (fun y : AugTimedState (cs N).config × BoardClockPath n =>
    rawBoundaryCauseHit (cs N).config ε M p .tag (y.1,WinnerMarkLaw.firstMarkedRace hn y.2)) hbase
  have hc : rawBoundaryCauseHit (cs N).config ε M p .tag (x.1.1,WinnerMarkLaw.firstMarkedRace hn x.2) :=
    (iff_of_eq he).mpr hcause
  have hd : ¬observationDone (cs N).config x.1 := by
    intro h
    exact hc.1 ((birthDone_iff (cs N).config x.1.1).mp h)
  have hpold : (x.1.1.val.1.physical.process.accounts p).status=.active :=
    (ProcessState.mem_activeEvents _ p).mp (augRawOutcome_active_subset (cs N).config ε M _
      ((ProcessState.mem_activeEvents _ p).mpr hc.2.1))
  have hopen : ¬phaseRootClosed p (observedTimedProjection (cs N).config x.1) := by
    rintro (hstop | hi)
    · exact hd (Or.inr hstop)
    · exact hi hpold
  obtain ⟨L,hnew,hpL⟩ := hc.2.2
  have hnew' : (¬specified (cs N).directions L ∧
      occupancy (augRawOutcome (cs N).config ε M (augTimedInput (cs N).config x.1.1,
        WinnerMarkLaw.firstMarkedRace hn x.2)).physical.process L=1 ∧
      (augRawOutcome (cs N).config ε M (augTimedInput (cs N).config x.1.1,
        WinnerMarkLaw.firstMarkedRace hn x.2)).physical.lineCredits L≤(cs N).rho) ∧
      L∉(augRawOutcome (cs N).config ε M (augTimedInput (cs N).config x.1.1,
        WinnerMarkLaw.firstMarkedRace hn x.2)).physical.handled := by
    simpa only [newTags,triggeredTags,Finset.mem_sdiff,Finset.mem_filter,Finset.mem_univ,true_and] using hnew
  have hL : ¬specified Γ L := by simpa only [hΓ N] using hnew'.1.1
  have hall (j : ℕ) (hj : j ≤ N) (l : ℕ) (i : Fin R) :=
    finiteCellMaximum_complement_actual cs ε M deadline start Γ p cells δ hn hB J ω hgood
      i ⟨L,hpL⟩ hL j l (hj.trans_lt hN)
  have hb := weighted_schedule_raw_credit cs ε M deadline start hn (zero_le_one.trans hB)
    L p hpL δ margin hmargin cells c s ω N k J hN (fun j hj => hnonneg j (hj.trans_lt hN))
    (fun j hj => hm j (hj.trans_lt hN)) (fun j hj => hcost j (hj.trans_lt hN)) hd hopen hall
  have hi : s.1.val.physical.lineCredits L=1 := initialGoodPhaseObservation_lineCredits B hB deadline start L
  change s.1.val.physical.lineCredits L-
    (augRawOutcome (cs N).config ε M (augTimedInput (cs N).config x.1.1,
      WinnerMarkLaw.firstMarkedRace hn x.2)).physical.lineCredits L ≤ sectionScheduleBudget cs L p margin J at hb
  rw [hi] at hb
  have hg := hgap ⟨L,hpL⟩ hL
  have hr := hnew'.1.2.2.trans (hρ N hN)
  linarith

/-- The tag bound tends to zero uniformly over fixed-size spatial
decompositions with coefficients in [0,1]. No positive lower bound on the
coefficients or line occupancy is needed. -/
theorem weighted_tag_small (R : ℕ) (T lam ρ d ζ tol : ℝ) (hT : 0 ≤ T)
    (hgap : lam < 1-ρ) (hd : d < 1) (hζ : 0 < ζ) (htol : 0 < tol) :
    ∃ N : ℕ, 2 ≤ N ∧ ∀ n ≥ N, ∀ (B : ℝ) (cs : ℕ → SharedPhase n B) (M : ℝ)
      (deadline : Grid n → ℝ) (start : ℝ) (Γ : Finset ZPoint) (p : Grid n)
      (cells : Fin R → Finset (Grid n)) (c : ℕ → Fin R → ℝ) (J : ℕ) (hn : 0 < n) (hB : 1 ≤ B),
      ((augInitialState B hB deadline start).val.physical.process.accounts p).status = .active →
      (∀ j, (cs j).directions = Γ) → (∀ j, (cs j).K < 2) → (∀ j < J, (cs j).rho ≤ ρ) →
      (∀ j < J, ∀ i, 0 ≤ c j i ∧ c j i ≤ 1) →
      (∀ j < J, (cs j).mask = sectionCellMask cells (c j)) →
      B ≤ (n:ℝ)^d → phaseEndpoint cs 0 J ≤ T →
      (∀ L : RootBoardLineIndex p, ¬specified Γ L.val → sectionScheduleInput cs L.val p J ≤ lam) →
      (phasePointMeasure cs ((n:ℝ)^(-ζ)) M deadline start hn hB p J).real
        (scheduledBoundaryCauseBefore cs ((n:ℝ)^(-ζ)) M deadline start hn
          (augInitialState B hB deadline start) p .tag J) < tol := by
  obtain ⟨margin, hmargin, N₀, _, hbudget⟩ := exists_sectionScheduleBudget_gap T lam ρ d hT hgap hd
  let δ := margin/((R:ℝ)+1)
  have hδ : 0 < δ := div_pos hmargin (by positivity)
  obtain ⟨N₁, hN₁, hmax⟩ := exists_uniform_finiteCellMaximum_threshold R δ d ζ tol hδ hd hζ htol
  refine ⟨max N₀ N₁, hN₁.trans (le_max_right _ _), ?_⟩
  intro n hN B cs M deadline start Γ p cells c J hn hB hp hΓ hK hρ hc hm hBn ht hinput
  have hcost (j : ℕ) (hj : j < J) : δ*(∑ i, c j i) ≤ margin := by
    have hsum : (∑ i, c j i) ≤ (R:ℝ) := by
      simpa using Finset.sum_le_sum (s := (Finset.univ : Finset (Fin R)))
        (fun i _ => (hc j hj i).2)
    calc
      _ ≤ δ*((R:ℝ)+1) := mul_le_mul_of_nonneg_left (by linarith only [hsum]) hδ.le
      _ = _ := div_mul_cancel₀ _ (by positivity)
  have hsub := tag_subset cs ((n:ℝ)^(-ζ)) M deadline start hn hB Γ p δ margin ρ hmargin.le
    hΓ hρ cells c (fun j hj i => (hc j hj i).1) hm hcost (fun L hL =>
      hbudget n ((le_max_left _ _).trans hN) B cs L.val p J (zero_le_one.trans hB) hBn ht (hinput L hL))
  letI := phasePointMeasure_probability cs ((n:ℝ)^(-ζ)) M deadline start hn hB p J
  exact (measureReal_mono hsub).trans_lt
    (hmax n ((le_max_right _ _).trans hN) B cs M deadline start Γ p cells hn hB J hp hΓ hK hBn)

#print axioms weighted_tag_small
end NoThreeLine481
