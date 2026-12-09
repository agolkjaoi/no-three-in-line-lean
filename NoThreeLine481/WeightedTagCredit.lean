import NoThreeLine481.FractionalMaskCells
import NoThreeLine.SectionScheduledRawCredit

/-! Accumulate a credit rate bound through the original stopped process.
It suffices to control each executed step while its root is open, including
the raw transition at the end of the last phase. -/
set_option autoImplicit false
noncomputable section
open scoped BigOperators

namespace NoThreeLine481
open NoThreeLine AuxiliaryODE BirthWitness PrimitiveLines

private def StepBound {n : ℕ} (cfg : FlowConfig n) (ε M : ℝ)
    (L : LineIndex n) (p : Grid n) (rate : ℝ) (x : TimedObservation cfg × BoardClockPath n)
    (hn : 0 < n) : Prop :=
  ¬phaseRootClosed p (observedTimedProjection cfg x.1) →
    let z := WinnerMarkLaw.firstMarkedRace hn x.2
    augTimedLineLoss cfg ε M L (x.1.1,z) ≤ birthElapsed cfg ε M (x.1.1,z)*rate

private theorem credit_prefix {n : ℕ} (cfg : FlowConfig n) (ε M start : ℝ)
    (hn : 0 < n) (L : LineIndex n) (p : Grid n) (rate : ℝ)
    (s : TimedObservation cfg) (ω : BoardClockPath n) (k : ℕ)
    (hopen : ¬phaseRootClosed p (observedTimedProjection cfg (observedRecycledPair cfg ε M start hn s k ω).1))
    (steps : ∀ j < k, StepBound cfg ε M L p rate (observedRecycledPair cfg ε M start hn s j ω) hn) :
    s.1.val.1.physical.lineCredits L -
      (observedRecycledPair cfg ε M start hn s k ω).1.1.val.1.physical.lineCredits L ≤
      (s.1.val.2 - (observedRecycledPair cfg ε M start hn s k ω).1.1.val.2)*rate := by
  induction k with
  | zero => simp [observedRecycledPair, RecycledBoardProcess.iterate]
  | succ k ih =>
    let x := observedRecycledPair cfg ε M start hn s k ω
    let z := WinnerMarkLaw.firstMarkedRace hn x.2
    have hold : ¬phaseRootClosed p (observedTimedProjection cfg x.1) := fun h =>
      hopen (observedStep_permanentRootClosed cfg ε M start p x.1 z h)
    have hprev := ih hold (fun j hj => steps j (by omega))
    have hstep := steps k (by omega) hold
    change augTimedLineLoss cfg ε M L (x.1.1,z) ≤ birthElapsed cfg ε M (x.1.1,z)*rate at hstep
    rw [augTimedLineLoss_eq, birthElapsed_eq_remaining_drop] at hstep
    change x.1.1.val.1.physical.lineCredits L - (augTimedStep cfg ε M (x.1.1,z)).val.1.physical.lineCredits L ≤
      (x.1.1.val.2 - (augTimedStep cfg ε M (x.1.1,z)).val.2)*rate at hstep
    change s.1.val.1.physical.lineCredits L - x.1.1.val.1.physical.lineCredits L ≤
      (s.1.val.2 - x.1.1.val.2)*rate at hprev
    change s.1.val.1.physical.lineCredits L - (augTimedStep cfg ε M (x.1.1,z)).val.1.physical.lineCredits L ≤
      (s.1.val.2 - (augTimedStep cfg ε M (x.1.1,z)).val.2)*rate
    linarith only [hprev, hstep]

private theorem credit_raw {n : ℕ} (cfg : FlowConfig n) (ε M start : ℝ) (hn : 0 < n)
    (L : LineIndex n) (p : Grid n) (rate : ℝ) (hrate : 0 ≤ rate)
    (s : TimedObservation cfg) (ω : BoardClockPath n) (k : ℕ)
    (hd : ¬observationDone cfg (observedRecycledPair cfg ε M start hn s k ω).1)
    (hopen : ¬phaseRootClosed p (observedTimedProjection cfg (observedRecycledPair cfg ε M start hn s k ω).1))
    (steps : ∀ j ≤ k, StepBound cfg ε M L p rate (observedRecycledPair cfg ε M start hn s j ω) hn) :
    let x := observedRecycledPair cfg ε M start hn s k ω
    s.1.val.1.physical.lineCredits L -
      (augRawOutcome cfg ε M (augTimedInput cfg x.1.1,WinnerMarkLaw.firstMarkedRace hn x.2)).physical.lineCredits L ≤
        s.1.val.2*rate := by
  intro x
  let z := WinnerMarkLaw.firstMarkedRace hn x.2
  have hprev := credit_prefix cfg ε M start hn L p rate s ω k hopen (fun j hj => steps j hj.le)
  have hstep := steps k le_rfl hopen
  change augTimedLineLoss cfg ε M L (x.1.1,z) ≤ birthElapsed cfg ε M (x.1.1,z)*rate at hstep
  rw [augTimedLineLoss_eq, birthElapsed_eq_remaining_drop] at hstep
  change x.1.1.val.1.physical.lineCredits L - (augTimedStep cfg ε M (x.1.1,z)).val.1.physical.lineCredits L ≤
    (x.1.1.val.2 - (augTimedStep cfg ε M (x.1.1,z)).val.2)*rate at hstep
  have hraw : (augTimedStep cfg ε M (x.1.1,z)).val.1.physical.lineCredits L =
      (augRawOutcome cfg ε M (augTimedInput cfg x.1.1,z)).physical.lineCredits L := by
    change ¬(x.1.1.val.2 ≤ 0 ∨ x.1.1.val.1.physical.process.stopped = true) at hd
    change (augTimedStepPair cfg ε M (x.1.1,z)).1.physical.lineCredits L = _
    rw [augTimedStepPair, if_neg hd]
    exact congrFun (AugmentedState.resolve_lineCredits _ _ _ _ _ _ _) L
  rw [← hraw]
  change s.1.val.1.physical.lineCredits L - x.1.1.val.1.physical.lineCredits L ≤
    (s.1.val.2 - x.1.1.val.2)*rate at hprev
  linarith only [hprev,hstep,mul_nonneg (augTimedStep cfg ε M (x.1.1,z)).property.2.1 hrate]

/-- A weighted phase, up to and including the first raw boundary under
consideration. Every application of the section bound is on the original
clock path. A fixed common slack controls all sums of cell coefficients. -/
theorem weighted_phase_raw_credit {n : ℕ} {α : Type*} [Fintype α]
    (cfg : FlowConfig n) (ε M start : ℝ) (hn : 0 < n) (hB : 0 ≤ cfg.B)
    (L : LineIndex n) (p : Grid n) (hpL : p ∈ L.val) (δ margin : ℝ) (hmargin : 0 ≤ margin)
    (cells : α → Finset (Grid n)) (c : α → ℝ)
    (hc : ∀ i, 0 ≤ c i) (hm : cfg.mask = sectionCellMask cells c)
    (hunit : ∀ q, cfg.mask q ≤ 1) (hcost : δ*(∑ i, c i) ≤ margin)
    (s : TimedObservation cfg) (ω : BoardClockPath n) (k : ℕ)
    (hd : ¬observationDone cfg (observedRecycledPair cfg ε M start hn s k ω).1)
    (hopen : ¬phaseRootClosed p (observedTimedProjection cfg (observedRecycledPair cfg ε M start hn s k ω).1))
    (good : ∀ j ≤ k, ∀ i, ¬lineSectionAllTimeExceedance cfg ε M L p (cells i)
      ((((L.val ∩ cells i).erase p).card:ℝ) + δ*n)
      ((observedRecycledPair cfg ε M start hn s j ω).1,
       WinnerMarkLaw.firstMarkedRace hn (observedRecycledPair cfg ε M start hn s j ω).2)) :
    let x := observedRecycledPair cfg ε M start hn s k ω
    s.1.val.1.physical.lineCredits L -
      (augRawOutcome cfg ε M (augTimedInput cfg x.1.1,WinnerMarkLaw.firstMarkedRace hn x.2)).physical.lineCredits L ≤
        s.1.val.2*(binaryLineInputRate cfg.mask L p + margin + cfg.B/n) := by
  apply credit_raw cfg ε M start hn L p _
    (add_nonneg (add_nonneg (binaryLineInputRate_nonneg _ cfg.mask_nonneg _ _) hmargin)
      (div_nonneg hB (Nat.cast_nonneg n))) s ω k hd hopen
  intro j hj ho
  let x := observedRecycledPair cfg ε M start hn s j ω
  let z := WinnerMarkLaw.firstMarkedRace hn x.2
  have h := observed_step_weighted_credit_budget cfg ε M cells c hc hm hunit hn hB L p hpL δ
    (x.1,z) ho (good j hj)
  exact h.trans (mul_le_mul_of_nonneg_left (by linarith only [hcost])
    (birthElapsed_mem cfg ε M (x.1.1,z)).1)

private theorem completed_phases_credit {n : ℕ} {B : ℝ} (cs : ℕ → SharedPhase n B)
    (ε M : ℝ) (deadline : Grid n → ℝ) (start : ℝ) (hn : 0 < n)
    (L : LineIndex n) (p : Grid n) (rate : ℕ → ℝ) (hrate : ∀ j, 0 ≤ rate j)
    (s : PhaseObservation n B) (ω : BoardClockPath n) (N : ℕ)
    (hopen : ¬phaseRootClosed p (observedRecycledPhaseState cs ε M deadline start hn s N ω))
    (steps : ∀ j < N, ∀ k, StepBound (cs j).config ε M L p (rate j)
      (phaseObservedStepPair cs ε M deadline start hn s j k ω) hn) :
    s.1.val.physical.lineCredits L -
        (observedRecycledPhaseState cs ε M deadline start hn s N ω).1.val.physical.lineCredits L ≤
      ∑ j ∈ Finset.range N, (cs j).horizon * rate j := by
  induction N with
  | zero => simp [observedRecycledPhaseState, observedRecycledPhases, RecycledBoardProcess.iterate]
  | succ j ih =>
    let sj := observedRecycledPhaseState cs ε M deadline start hn s j ω
    let ωj := (observedRecycledPhases cs ε M deadline start hn s j ω).2
    let cfg := (cs j).config
    let ts := observedPhaseStart cfg ε M sj
    let terminal := observedRecycledTerminal cfg ε M (phaseEndpoint cs start j) hn (ts,ωj)
    have he : observedRecycledPhaseState cs ε M deadline start hn s (j+1) ω =
        (observedScheduledPair cs ε M deadline start hn j (sj,ωj)).1 := by
      unfold observedRecycledPhaseState
      rw [observedRecycledPhases_succ]
      rfl
    rw [he] at hopen ⊢
    have ht : ¬phaseRootClosed p (observedTimedProjection cfg terminal) := fun h =>
      hopen (observedDeadline_rootClosed deadline (phaseEndpoint cs start (j+1)) _ p h)
    have hi := ih (fun h => hopen
        (observedScheduledPair_permanentRootClosed cs ε M deadline start hn p j sj ωj h))
      (fun i h => steps i (by omega))
    have hs := credit_prefix cfg ε M (phaseEndpoint cs start j) hn L p (rate j) ts ωj
      (augRecycledCompletionIndex cfg ε M hn ts.1 ωj) ht (fun k _ => steps j (by omega) k)
    have hline : (observedScheduledPair cs ε M deadline start hn j (sj,ωj)).1.1.val.physical.lineCredits L =
        terminal.1.val.1.physical.lineCredits L := by
      change (augValidDeadlineRetirement deadline (phaseEndpoint cs start (j+1)) _).val.physical.lineCredits L = _
      rw [augValidDeadlineRetirement_lineCredits]
      rfl
    change s.1.val.physical.lineCredits L - sj.1.val.physical.lineCredits L ≤ _ at hi
    change sj.1.val.physical.lineCredits L - terminal.1.val.1.physical.lineCredits L ≤
      ((cs j).horizon - terminal.1.val.2)*rate j at hs
    rw [hline, Finset.sum_range_succ]
    linarith only [hi, hs, mul_nonneg terminal.1.property.2.1 (hrate j)]

/-- Good sections on a finite collection of cells bound the total credit
loss through a raw step of phase N, even if a tag is created at that step. -/
theorem weighted_schedule_raw_credit {n R : ℕ} {B : ℝ} (cs : ℕ → SharedPhase n B)
    (ε M : ℝ) (deadline : Grid n → ℝ) (start : ℝ) (hn : 0 < n) (hB : 0 ≤ B)
    (L : LineIndex n) (p : Grid n) (hpL : p ∈ L.val) (δ margin : ℝ) (hmargin : 0 ≤ margin)
    (cells : Fin R → Finset (Grid n)) (c : ℕ → Fin R → ℝ)
    (s : PhaseObservation n B) (ω : BoardClockPath n) (N k J : ℕ) (hN : N < J)
    (hc : ∀ j ≤ N, ∀ i, 0 ≤ c j i)
    (hm : ∀ j ≤ N, (cs j).mask = sectionCellMask cells (c j))
    (hcost : ∀ j ≤ N, δ*(∑ i, c j i) ≤ margin)
    (hd : ¬observationDone (cs N).config (phaseObservedStepPair cs ε M deadline start hn s N k ω).1)
    (hopen : ¬phaseRootClosed p (observedTimedProjection (cs N).config
      (phaseObservedStepPair cs ε M deadline start hn s N k ω).1))
    (good : ∀ j ≤ N, ∀ l i, ¬lineSectionAllTimeExceedance (cs j).config ε M L p (cells i)
      ((((L.val ∩ cells i).erase p).card:ℝ) + δ*n)
      ((phaseObservedStepPair cs ε M deadline start hn s j l ω).1,
       WinnerMarkLaw.firstMarkedRace hn (phaseObservedStepPair cs ε M deadline start hn s j l ω).2)) :
    let x := phaseObservedStepPair cs ε M deadline start hn s N k ω
    s.1.val.physical.lineCredits L -
      (augRawOutcome (cs N).config ε M (augTimedInput (cs N).config x.1.1,
        WinnerMarkLaw.firstMarkedRace hn x.2)).physical.lineCredits L ≤ sectionScheduleBudget cs L p margin J := by
  let rate := fun j => binaryLineInputRate (cs j).mask L p + margin + B/n
  have hr (j) : 0 ≤ rate j := add_nonneg
    (add_nonneg (binaryLineInputRate_nonneg _ (cs j).mask_nonneg L p) hmargin)
    (div_nonneg hB (Nat.cast_nonneg _))
  have hi := completed_phases_credit cs ε M deadline start hn L p rate hr s ω N
    (phaseObservedStepPair_open_initial cs ε M deadline start hn p s N k ω hopen) (by
      intro j hj l ho
      let x := phaseObservedStepPair cs ε M deadline start hn s j l ω
      let z := WinnerMarkLaw.firstMarkedRace hn x.2
      have h := observed_step_weighted_credit_budget (cs j).config ε M cells (c j) (hc j hj.le)
        (hm j hj.le) (cs j).mask_le_one hn hB L p hpL δ (x.1,z) ho (good j hj.le l)
      exact h.trans (mul_le_mul_of_nonneg_left (by dsimp [rate]; linarith only [hcost j hj.le])
        (birthElapsed_mem (cs j).config ε M (x.1.1,z)).1))
  let sj := observedRecycledPhaseState cs ε M deadline start hn s N ω
  let ωj := (observedRecycledPhases cs ε M deadline start hn s N ω).2
  have hs := weighted_phase_raw_credit (cs N).config ε M (phaseEndpoint cs start N) hn hB L p hpL
    δ margin hmargin cells (c N) (hc N le_rfl) (hm N le_rfl) (cs N).mask_le_one (hcost N le_rfl)
    (observedPhaseStart (cs N).config ε M sj) ωj k hd hopen (fun l _ => good N le_rfl l)
  intro x
  apply le_trans _ (sectionScheduleBudget_mono cs L p margin hmargin hB (show N+1 ≤ J from hN))
  change s.1.val.physical.lineCredits L - sj.1.val.physical.lineCredits L ≤ _ at hi
  change sj.1.val.physical.lineCredits L -
    (augRawOutcome (cs N).config ε M (augTimedInput (cs N).config x.1.1,
      WinnerMarkLaw.firstMarkedRace hn x.2)).physical.lineCredits L ≤ (cs N).horizon * rate N at hs
  change _ ≤ ∑ j ∈ Finset.range (N+1), (cs j).horizon * rate j
  rw [Finset.sum_range_succ]
  linarith only [hi, hs]

#print axioms weighted_phase_raw_credit
#print axioms weighted_schedule_raw_credit
end NoThreeLine481
