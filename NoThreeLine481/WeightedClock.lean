import NoThreeLine481.WeightedClockCrossing
import NoThreeLine481.FractionalMaskCells

/-! The designated-line clock estimate for the original fractional rates. -/
set_option autoImplicit false
set_option maxHeartbeats 2450000
noncomputable section
open MeasureTheory Set Filter
open scoped BigOperators
namespace NoThreeLine481.WeightedClock
open NoThreeLine AuxiliaryODE BirthWitness PrimitiveLines SpecifiedBoardCount FinitePhase

private theorem line_crossing {n R : ℕ} {B : ℝ} (cs : ℕ → SharedPhase n B)
    (ε M K : ℝ) (hε : 0 < ε) (hM : 0 < M) (deadline : Grid n → ℝ) (start : ℝ)
    (L : LineIndex n) (hn : 0 < n) (hB : 1 ≤ B) (δ : ℝ) (J : ℕ) (Γ : Finset ZPoint)
    (hΓ : ∀ j, (cs j).directions = Γ) (hKcfg : ∀ j, (cs j).K ≤ K) (hK : K < 2)
    (hK0 : 0 ≤ K) (hsp : ∀ j, specified (cs j).directions L) (hδ : 0 ≤ δ)
    (cells : Fin R → Finset (Grid n)) (c : ℕ → Fin R → ℝ) (hc : ∀ j i, 0 ≤ c j i)
    (hm : ∀ j < J, (cs j).config.mask = sectionCellMask cells (c j))
    (hbudget : (∑ j ∈ Finset.range J, (cs j).horizon *
      ((∑ i, c j i * pieceCap L (cells i) δ)/n)) < K) :
    (boardClockMeasure n (B/n)).real (scheduledSpecifiedClockThreshold cs ε M K deadline start hn
      (augInitialState B hB deadline start) L J) ≤
      ∑ i, crossing cs ε M K deadline start L hn hB δ J (cells i) := by
  let s := protectedScheduleInitial B hB L deadline start
  let μ := boardClockMeasure n (B/n)
  have hB0 : 0<B := zero_lt_one.trans_le hB
  letI := boardClockMeasure_probability n (B/n) (div_pos hB0 (by exact_mod_cast hn))
  let D := fun i=>L.val ∩ cells i
  let lo := fun i => pieceCap L (cells i) (δ/2)
  let hi := fun i => pieceCap L (cells i) δ
  let E₀ := fun i=>scheduledProtectedExceedance cs ε M deadline start L 0 (D i) id hn (lo i) J s
  let E₁ := fun i=>scheduledProtectedExceedance cs ε M deadline start L 1 (D i) id hn (hi i) J s
  have hphys : s.1=augInitialState B hB deadline start := rfl
  have ho : occupancy s.1.val.physical.process L=0 := by
    rw [hphys]
    simp only [occupancy,augInitialState_selected,Finset.empty_inter,Finset.card_empty]
  have hs0 : s.1.val.physical.clocks L=0 := by
    rw [hphys,augInitialState,augValidDeadlineRetirement_clocks]
    rfl
  have hs : s.1.val.AuxReady Γ ε M := augInitialState_auxReady B hB deadline start Γ ε M hε hM
  have hsv (q : Grid n) (hq : q∈L.val) : 0≤s.2.1 q ∧ s.2.1 q≤2*B :=
    protectedDeadlineBook_saved_bounds L (cs 0).directions (hsp 0) q hq deadline start _
      ⟨le_rfl,mul_nonneg (by norm_num) hB0.le⟩
  obtain ⟨p,hpL,_⟩ := hsp 0
  have hcap (i) : 0 ≤ hi i := add_nonneg (Nat.cast_nonneg _) (mul_nonneg hδ (Nat.cast_nonneg n))
  have hlo (i) : lo i≤hi i := by
    unfold lo hi pieceCap
    exact add_le_add le_rfl (mul_le_mul_of_nonneg_right (by linarith) (Nat.cast_nonneg n))
  have hclock : s.1.val.physical.clocks L ≤ K := hs0.le.trans hK0
  have hsubset : scheduledSpecifiedClockThreshold cs ε M K deadline start hn
      (augInitialState B hB deadline start) L J⊆⋃i,E₀ i∪E₁ i := by
    intro ω hω
    by_contra hb
    have he (i : Fin R) : ω∉E₀ i∪E₁ i := fun h=>hb (mem_iUnion.mpr ⟨i,h⟩)
    have hno (i : Fin R) : ω∉scheduledProtectedExceedance cs ε M deadline start L 0 (D i) id hn (hi i) J s∪
        E₁ i := by
      rintro (h | h)
      · exact he i (Or.inl (scheduledProtectedExceedance_antitone_threshold cs ε M deadline start L 0
          (D i) id p hn J s (hlo i) h))
      · exact he i (Or.inr h)
    have hb' := scheduledProtectedClock_budget_le cs ε M deadline start L p hn J s hsp hsv ω
      cells c hi hc hcap hm hno J le_rfl
    rw [hs0, sub_zero] at hb'
    change K≤(recycledPhaseState cs ε M deadline start hn s.1 J ω).val.physical.clocks L at hω
    exact (not_lt_of_ge hω) (hb'.trans_lt hbudget)
  calc
    _ ≤ μ.real (⋃i,E₀ i∪E₁ i) := measureReal_mono hsubset
    _ ≤ ∑i,μ.real (E₀ i∪E₁ i) := measureReal_iUnion_fintype_le _
    _ ≤ _ := Finset.sum_le_sum (fun i _=>
      scheduledProtected_twoStage_shifted_crossing_le cs ε M K deadline start L (D i)
        Finset.inter_subset_left id continuous_id monotone_id p hpL hn hB0 (lo i) (hi i) J Γ hΓ
        hKcfg hK hsp s ho hclock hsv hs)

private theorem phase_cap {n R : ℕ} (L : LineIndex n) (hn : 0 < n) (δ margin : ℝ)
    (cells : Fin R → Finset (Grid n)) (c : Fin R → ℝ) (mask : Grid n → ℝ)
    (hm : mask = sectionCellMask cells c) (hcost : δ * (∑ i, c i) ≤ margin) :
    (∑ i, c i * pieceCap L (cells i) δ)/n ≤ (∑ q ∈ L.val, mask q)/n + margin := by
  rw [hm, sum_sectionCellMask]
  simp only [pieceCap, mul_add, Finset.sum_add_distrib, add_div, ← Finset.sum_mul]
  have hn0 : (n:ℝ) ≠ 0 := by exact_mod_cast hn.ne'
  linarith only [hcost, show (∑ i, c i)*(δ*(n:ℝ))/n = δ*(∑ i, c i) by field_simp]

/-- The number of observational cells R is independent of the phase count J.
The cell index and the sample path both refer to the original board. -/
theorem weighted_clock_small (R J : ℕ) (hJ : 0 < J) (P : ReductionParameters)
    (tol : ℝ) (htol : 0 < tol) :
    ∃ N : ℕ, 2 ≤ N ∧ ∀ n ≥ N, ∀ (B : ℝ) (cs : ℕ → SharedPhase n B)
      (ε : ℝ) (deadline : Grid n → ℝ) (p : Grid n) (hn : 0 < n) (hB : 1 ≤ B),
      0 < ε → B ≤ (n:ℝ)^P.d → phaseEndpoint cs 0 J ≤ P.T →
      (∀ j, (cs j).directions = P.Γ) → (∀ j, (cs j).K = P.K) →
      ∀ (cells : Fin R → Finset (Grid n)) (c : ℕ → Fin R → ℝ),
      (∀ j i, 0 ≤ c j i ∧ c j i ≤ 1) →
      (∀ j < J, (cs j).mask = sectionCellMask cells (c j)) →
      (∀ L ∈ specifiedBoardLines n P.Γ, specifiedClockScheduleInput cs L J ≤ P.H) →
      (phasePointMeasure cs ε ((n:ℝ)^P.γ) deadline 0 hn hB p J).real
        (scheduledBoundaryCauseBefore cs ε ((n:ℝ)^P.γ) deadline 0 hn
          (augInitialState B hB deadline 0) p .clock J) ≤ tol := by
  obtain ⟨margin, hmarg, hgap⟩ := exists_strictClockSlack P.T P.H P.K P.hT P.hH
  let δ := margin/((R:ℝ)+1)
  have hδ : 0 < δ := div_pos hmarg (by positivity)
  obtain ⟨N₀,hN₀,htails⟩ := uniform_piece_phase_tails P.T (1+2*(P.Γ.card:ℝ))
    P.d P.γ δ J P.hT (by positivity) (P.ha.trans P.had.le) P.hdγ.le P.hγ hδ hJ
  obtain ⟨N₁,_,hfinal⟩ := exists_clockFinitePhase_point_bound_le P.K J
    (lineCountConstant P.Γ * R) tol htol
  refine ⟨max N₀ N₁,hN₀.trans (le_max_left _ _),?_⟩
  intro n hN B cs ε deadline p hn hB hε hBn ht hΓ hK cells c hc hm hinput
  let M := (n:ℝ)^P.γ
  let tail := 2*(n:ℝ)^(-(3:ℝ))
  let W := (2/(2-P.K))^2*(J:ℝ)*tail + (tail + (2/(2-P.K))^2*((J-1:ℕ):ℝ)*tail)
  have hM : 0 < M := Real.rpow_pos_of_pos (by exact_mod_cast hn) _
  have htail : 0 ≤ tail := by dsimp [tail]; positivity
  have hW : 0 ≤ W := by dsimp [W]; positivity
  have htime (j : ℕ) (hj : j < J) : ((cs j).horizon:ℝ) ≤ P.T := by
    apply le_trans _ ht
    simpa [phaseEndpoint] using (Finset.single_le_sum (s := Finset.range J)
      (f := fun i => ((cs i).horizon:ℝ)) (fun i _ => (cs i).horizon.coe_nonneg) (Finset.mem_range.mpr hj))
  have hphase := htails n ((le_max_left _ _).trans hN) B cs P.Γ ε P.K hn hΓ le_rfl htime
    hB hBn (fun j => (hK j).le) P.hK₂
  have hcost (j) : δ*(∑ i, c j i) ≤ margin := by
    have hs : (∑ i, c j i) ≤ (R:ℝ) := by
      simpa using Finset.sum_le_sum (s := (Finset.univ : Finset (Fin R))) (fun i _ => (hc j i).2)
    exact (mul_le_mul_of_nonneg_left (by linarith only [hs] : (∑ i, c j i) ≤ (R:ℝ)+1) hδ.le).trans_eq
      (div_mul_cancel₀ _ (by positivity))
  let μ := boardClockMeasure n (B/n)
  letI := boardClockMeasure_probability n (B/n) (div_pos (zero_lt_one.trans_le hB) (by exact_mod_cast hn))
  let e := augInitialState B hB deadline 0
  let E := scheduledBoundaryCauseBefore cs ε M deadline 0 hn e p .clock J
  have hline (L : LineIndex n) (hL : L ∈ specifiedBoardLines n P.Γ) :
      μ.real (scheduledSpecifiedClockThreshold cs ε M P.K deadline 0 hn e L J) ≤ R*W := by
    have hsp (j) : specified (cs j).directions L := by rw [hΓ]; exact (Finset.mem_filter.mp hL).2
    have hbudget : (∑ j ∈ Finset.range J, (cs j).horizon *
        ((∑ i, c j i * pieceCap L (cells i) δ)/n)) < P.K := by
      have hb := Finset.sum_le_sum (s := Finset.range J) (fun j hj =>
        mul_le_mul_of_nonneg_left (phase_cap L hn δ margin cells (c j) (cs j).mask
          (hm j (Finset.mem_range.mp hj)) (hcost j)) (cs j).horizon.coe_nonneg)
      simp only [mul_add, Finset.sum_add_distrib, ← Finset.sum_mul] at hb
      have hT' : (∑ j ∈ Finset.range J, ((cs j).horizon:ℝ)) ≤ P.T := by
        simpa [phaseEndpoint] using ht
      exact hb.trans_lt ((add_le_add (hinput L hL)
        (mul_le_mul_of_nonneg_right hT' hmarg.le)).trans_lt hgap)
    apply (line_crossing cs ε M P.K hε hM deadline 0 L hn hB δ J P.Γ hΓ (fun j => (hK j).le)
      P.hK₂ P.hK₀ hsp hδ.le cells c (fun j i => (hc j i).1) hm hbudget).trans
    simpa [W, mul_add] using Finset.sum_le_sum (s := (Finset.univ : Finset (Fin R))) (fun i _ =>
      crossing_le cs ε M P.K deadline 0 L hn hB J hJ P.Γ hΓ (fun j => (hK j).le) P.hK₂ P.hK₀
        hsp hε hM δ tail hδ.le htail (cells i) (hphase L (Finset.mem_filter.mp hL).2 (cells i)))
  have hsum := (scheduledBoundaryCause_clock_real_le_terminal_sum cs ε M P.K deadline 0 hn e p
    P.Γ J (fun j _ => hΓ j) (fun j _ => hK j) μ).trans (Finset.sum_le_sum hline)
  rw [Finset.sum_const, nsmul_eq_mul] at hsum
  have hcnt : ((specifiedBoardLines n P.Γ).card:ℝ) ≤ (n:ℝ)*lineCountConstant P.Γ := by
    exact_mod_cast specifiedBoardLines_card_le n hn P.Γ
  have hJ1 : (1:ℝ) ≤ J := by exact_mod_cast hJ
  have hn1 : (1:ℝ) ≤ n := by exact_mod_cast hn
  have hBle : B ≤ n := hBn.trans (by
    simpa only [Real.rpow_one] using Real.rpow_le_rpow_of_exponent_le hn1 (P.hdγ.trans P.hγ).le)
  apply (phasePointMeasure_real_le_board cs ε M deadline 0 hn hB p J E
    (scheduledBoundaryCauseBefore_measurableSet cs ε M deadline 0 hn e p .clock J)).trans
  apply (mul_le_mul_of_nonneg_left (hsum.trans
    (mul_le_mul_of_nonneg_right hcnt (mul_nonneg (Nat.cast_nonneg R) hW))) (zero_le_one.trans hB)).trans
  apply le_trans _ (hfinal n ((le_max_right _ _).trans hN) B (zero_le_one.trans hB) hBle)
  change B * ((n * (lineCountConstant P.Γ : ℝ)) * ((R:ℝ)*W)) ≤
    B * (n * ((lineCountConstant P.Γ * R : ℕ):ℝ)) * ((J:ℝ)*W)
  push_cast
  have hpos : 0 ≤ B * ((n:ℝ) * lineCountConstant P.Γ * R) * W := by positivity
  nlinarith only [mul_nonneg (sub_nonneg.mpr hJ1) hpos]

#print axioms weighted_clock_small
end NoThreeLine481.WeightedClock
