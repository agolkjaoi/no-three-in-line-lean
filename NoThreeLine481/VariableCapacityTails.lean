import NoThreeLine.ScheduledActualWeightCapTailSmall
import NoThreeLine.EtaCausePointTail
import NoThreeLine.VirtualCausePointTail
import NoThreeLine.ClockFinitePhaseUniformTail
import NoThreeLine.ClockFinitePhasePolynomialLoss
import NoThreeLine.ScheduleSpecifiedClockInput

/-! Uniform stopping estimates with variable line capacity. The clock accepts a
strict upper bound H below K. The other three estimates use positive slack
below both the ordinary-line retirement level and the singularity at K = 2. -/
set_option autoImplicit false
set_option maxHeartbeats 3500000
noncomputable section
open MeasureTheory Filter
open scoped BigOperators Topology

namespace NoThreeLine481
open NoThreeLine AuxiliaryODE BirthWitness PrimitiveLines FiniteDirections FinitePhase
  SpecifiedBoardCount FiniteWitnessMoments

theorem binary_clock_small_of_capacity_gap
    (K T H d γ tol : ℝ) (Γ : Finset ZPoint) (J : ℕ) (hT : 0 ≤ T) (hJ : 0 < J)
    (hK₀ : 0 ≤ K) (hK₂ : K < 2) (hH : H < K) (hd : 0 ≤ d) (hdγ : d ≤ γ) (hγ : γ < 1)
    (htol : 0 < tol) :
    ∃ n0 : ℕ, 2 ≤ n0 ∧ ∀ n ≥ n0,
      ∀ (s : Schedule J) (mask : Fin J → Grid n → ℝ)
        (hm : ∀ j q, 0 ≤ mask j q ∧ mask j q ≤ 1)
        (B ρ ε : ℝ) (_hε : 0 < ε) (hn : 0 < n) (hB : 1 ≤ B),
        B ≤ (n:ℝ)^d → s.total ≤ T →
        (∀ j q, mask j q = 0 ∨ mask j q = 1) →
        (∀ L ∈ specifiedBoardLines n Γ,
          (∑ q ∈ L.val, s.cumulative (fun j => mask j q) s.total)/(n:ℝ) ≤ H) →
        ∀ p : Grid n,
        let cs := scheduleSharedPhases s mask hm Γ B K ρ
        let deadline := scheduleProcessDeadline s mask
        (phasePointMeasure cs ε ((n:ℝ)^γ) deadline 0 hn hB p J).real
          (scheduledBoundaryCauseBefore cs ε ((n:ℝ)^γ) deadline 0 hn
            (augInitialState B hB deadline 0) p .clock J) ≤ tol := by
  obtain ⟨δ, hδ, hgap⟩ := exists_strictClockSlack T H K hT hH
  obtain ⟨nP, hnP, hP⟩ := exists_canonicalClockCell_phase_power_tail T (1+2*(Γ.card:ℝ)) d γ δ J
    hT (by positivity) hd hdγ hγ hδ hJ
  obtain ⟨nF, _, hF⟩ := exists_clockFinitePhase_point_bound_le K J (lineCountConstant Γ) tol htol
  refine ⟨max nP nF, hnP.trans (le_max_left _ _), ?_⟩
  intro n hnn s mask hm B ρ ε hε hn hB hBd hTn hbin hinput p
  let cs := scheduleSharedPhases s mask hm Γ B K ρ
  let deadline := scheduleProcessDeadline s mask
  have hΓ (j : ℕ) : (cs j).directions = Γ :=
    scheduleSharedPhases_directions s mask hm Γ B K ρ j
  have hK (j : ℕ) : (cs j).K = K := by
    dsimp only [cs, scheduleSharedPhases]
    split <;> rfl
  have hb (j : ℕ) (hj : j < J) (q : Grid n) : (cs j).mask q = 0 ∨ (cs j).mask q = 1 := by
    let i : Fin J := ⟨j, hj⟩
    change (cs i.val).mask q = 0 ∨ (cs i.val).mask q = 1
    rw [scheduleSharedPhases_mask]
    exact hbin i q
  have hbudget (L : LineIndex n) (hL : L ∈ specifiedBoardLines n Γ) :
      specifiedClockScheduleInput cs L J + (phaseEndpoint cs 0 J - 0)*δ < K := by
    change specifiedClockScheduleInput (scheduleSharedPhases s mask hm Γ B K ρ) L J +
      (phaseEndpoint (scheduleSharedPhases s mask hm Γ B K ρ) 0 J - 0)*δ < K
    rw [schedule_specifiedClockInput, scheduleSharedPhases_total, sub_zero]
    exact (add_le_add (hinput L hL) (mul_le_mul_of_nonneg_right hTn hδ.le)).trans_lt hgap
  have hphase := hP n ((le_max_left _ _).trans hnn) B cs Γ ε K hn hΓ
    le_rfl
    (fun j hj => (scheduleSharedPhases_horizon_le_total s mask hm Γ B K ρ j hj).trans hTn)
    hB hBd (fun j => (hK j).le) hK₂
  have hM : 0 < (n:ℝ)^γ := Real.rpow_pos_of_pos (by exact_mod_cast hn) _
  have hclock := canonicalScheduledClockCause_point_real_le_of_phase cs ε ((n:ℝ)^γ) K
    hε hM deadline 0 p hn hB Γ δ J hJ hΓ hK hK₂ hK₀ hδ.le hb
    hbudget (2*(n:ℝ)^(-(3:ℝ))) (by positivity)
    (fun L hL i => hphase L (Finset.mem_filter.mp hL).2 i)
  have hn1 : (1:ℝ) ≤ n := by exact_mod_cast (show 1 ≤ n by omega)
  have hBn : B ≤ n := hBd.trans (by
    simpa only [Real.rpow_one] using Real.rpow_le_rpow_of_exponent_le hn1 (hdγ.trans_lt hγ).le)
  exact hclock.trans (hF n ((le_max_right _ _).trans hnn) B (zero_le_one.trans hB) hBn)

theorem weight_eta_virtual_small_of_pair_budget (Γ : Finset ZPoint) (K ρ T a d γ ζ κ : ℝ)
    (hK₀ : 0 ≤ K) (hK₂ : K < 2) (hρ₀ : 0 < ρ) (hρ₁ : ρ ≤ 1)
    (hT : 0≤T) (ha : 0≤a) (had : a<d) (hdγ : d<γ) (hγ : γ<1)
    (hζ : 0<ζ) (hζd : ζ<1-d) (hκ : 0<κ) :
    ∃n0 : ℕ,∃h02 : 2≤n0,∀n (hn0 : n0≤n),
      let hn : 0<n := by omega
      let B := (n:ℝ)^d
      let hB : 1≤B := Real.one_le_rpow (by exact_mod_cast (show 1≤n by omega)) (ha.trans had.le)
      let ε := (n:ℝ)^(-ζ)
      let M := (n:ℝ)^γ
      ∀ (J : ℕ) (s : Schedule J) (mask : Fin J→Grid n→ℝ)
        (hmask : ∀j q,0≤mask j q ∧ mask j q≤1) (p : Grid n),
      s.total≤T → 0<scheduleProcessDeadline s mask p →
      normalizedPairSum p (fun q=>s.cumulative (fun j=>mask j q) (scheduleProcessDeadline s mask p))≤a*Real.log n →
      let cs := scheduleSharedPhases s mask hmask Γ B K ρ
      let deadline := scheduleProcessDeadline s mask
      let e := augInitialState B hB deadline 0
      let μ := phasePointMeasure cs ε M deadline 0 hn hB p J
      μ.real (scheduledActualWeightCapBefore cs ε M deadline 0 hn e p J)≤κ ∧
      μ.real (scheduledBoundaryCauseBefore cs ε M deadline 0 hn e p .eta J)≤κ ∧
      μ.real (scheduledBoundaryCauseBefore cs ε M deadline 0 hn e p .virtual J)≤κ := by
  let δ := min ρ ((2-K)/2)
  have hδ : 0 < δ := lt_min hρ₀ (by linarith)
  have hδρ : δ ≤ ρ := min_le_left _ _
  have hδ₁ := hδρ.trans hρ₁
  have hδK : δ ≤ (2-K)/2 := min_le_right _ _
  let ξ := min (d/2) ((1-d-ζ)/4)
  let r := (a+d)/2
  have hd : 0<d := ha.trans_lt had
  have hξ : 0<ξ := lt_min (by linarith) (by linarith)
  have hξd : ξ<d := (min_le_left _ _).trans_lt (by linarith)
  have hξ1 := hξd.trans (hdγ.trans hγ)
  have hξgap : 0<1-d-2*ξ-ζ := by
    have h : ξ≤(1-d-ζ)/4 := min_le_right _ _
    linarith
  have hr : 0<r := by dsimp [r]; linarith
  have har : a<r := by dsimp [r]; linarith
  have hrd : r<d := by dsimp [r]; linarith
  obtain ⟨nW,hnW,hW⟩ := exists_uniform_actual_weightCap_tail_threshold Γ
    K T ξ ρ δ d γ ζ a r κ hξ hξ1 hdγ hγ hζ ha hr har hrd hκ
    hK₀ hK₂ hρ₁ hδ hδ₁ hδρ hδK
  obtain ⟨_,_,nE,_,hE⟩ := etaCause_uniform_point_polynomial_tail Γ K ρ δ T ξ d ζ 1
    hT hξ hζ hξgap hK₀ hK₂ hρ₁ hδ hδ₁ hδρ hδK
  obtain ⟨_,_,nV,_,hV⟩ := virtualCause_uniform_point_polynomial_tail Γ K ρ δ T ξ d γ 1
    hξ hξd hdγ hK₀ hK₂ hρ₁ hδ hδ₁ hδρ hδK
  obtain ⟨nA,hA⟩ := eventually_atTop.mp
    (((tendsto_nat_rpow_negative 1 (by norm_num)).eventually (gt_mem_nhds hκ)).and
      ((tendsto_nat_rpow_negative ζ hζ).eventually (gt_mem_nhds (show (0:ℝ)<1/2 by norm_num))))
  refine ⟨max nW (max nE (max nV nA)),hnW.trans (le_max_left _ _),?_⟩
  intro n hnn
  dsimp only
  intro J s mask hmask p htime huse hpair
  have hnWn : nW≤n := (le_max_left _ _).trans hnn
  have hnEn : nE≤n := (le_max_left _ _).trans ((le_max_right _ _).trans hnn)
  have hnVn : nV≤n := (le_max_left _ _).trans ((le_max_right _ _).trans ((le_max_right _ _).trans hnn))
  have hnAn : nA≤n := (le_max_right _ _).trans ((le_max_right _ _).trans ((le_max_right _ _).trans hnn))
  have hn : 0<n := by omega
  let B := (n:ℝ)^d
  have hB : 1≤B := Real.one_le_rpow (by exact_mod_cast (show 1≤n by omega)) hd.le
  let ε := (n:ℝ)^(-ζ)
  let M := (n:ℝ)^γ
  let cs := scheduleSharedPhases s mask hmask Γ B K ρ
  let deadline := scheduleProcessDeadline s mask
  have hΓ : ∀j,(cs j).directions=Γ := scheduleSharedPhases_directions s mask hmask Γ B K ρ
  have hKcs (j : ℕ) : (cs j).K≤K := by dsimp [cs,scheduleSharedPhases]; split <;> exact le_rfl
  have hρcs (j : ℕ) : ρ≤(cs j).rho := by dsimp [cs,scheduleSharedPhases]; split <;> exact le_rfl
  have htime' : phaseEndpoint cs 0 J-0≤T := by
    rw [show phaseEndpoint cs 0 J=s.total from scheduleSharedPhases_total s mask hmask Γ B K ρ,sub_zero]
    exact htime
  have hA₁ : (n:ℝ)^(-(1:ℝ))≤κ := (hA n hnAn).1.le
  have hA₂ : ε≤1/2 := (hA n hnAn).2.le
  have hε : 0≤ε := Real.rpow_nonneg (Nat.cast_nonneg n) _
  obtain ⟨k,hk,hdeadline⟩ := s.exists_prefix_total_deadline (fun j=>mask j p)
  have hinit := augInitialState_active_of_before_deadline B hB deadline 0 p huse
  have hWeight := hW n hnWn J s mask hmask M p k hk hinit hdeadline htime hpair
  have hEta := hE n hnEn B M cs deadline 0 hn hB p p J J le_rfl hΓ hKcs hρcs htime'
  have hVirt := hV n hnVn B ε cs deadline 0 hn hB p p J J le_rfl hΓ hKcs hρcs hε hA₂ htime'
  exact ⟨hWeight.le,hEta.trans hA₁,hVirt.trans hA₁⟩

end NoThreeLine481

#print axioms NoThreeLine481.binary_clock_small_of_capacity_gap
#print axioms NoThreeLine481.weight_eta_virtual_small_of_pair_budget
