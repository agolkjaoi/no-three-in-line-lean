import NoThreeLine.ClockFinitePhaseUniformTail

/-! Uniform two-stage protected-clock crossings for an arbitrary cell. The
same process runs at the given fractional rates throughout both stages. -/
set_option autoImplicit false
set_option maxHeartbeats 2350000
noncomputable section
open MeasureTheory
namespace NoThreeLine481.WeightedClock
open NoThreeLine AuxiliaryODE BirthWitness PrimitiveLines

def pieceCap {n : ℕ} (L : LineIndex n) (cell : Finset (Grid n)) (δ : ℝ) : ℝ :=
  ((L.val ∩ cell).card:ℝ) + δ*n

def PhaseTails {n : ℕ} {B : ℝ} (cs : ℕ→SharedPhase n B)
    (ε M K : ℝ) (L : LineIndex n) (hn : 0<n) (δ : ℝ) (J : ℕ) (cell : Finset (Grid n)) (tail : ℝ) : Prop :=
  let E := L.val ∩ cell
  let lo := pieceCap L cell (δ/2)
  let hi := pieceCap L cell δ
  let step := (δ/2)*n/J
  protectedUniformPhaseGapTail cs ε M K L 0 E id hn J (E.card:ℝ) lo step tail ∧
    protectedUniformPhaseGapTail cs ε M K L 1 E id hn J lo hi step tail

theorem uniform_piece_phase_tails (T D d γ δ : ℝ) (J : ℕ)
    (hT : 0≤T) (hD : 0<D) (hd : 0≤d) (hdγ : d≤γ) (hγ : γ<1)
    (hδ : 0<δ) (hJ : 0<J) :
    ∃n0 : ℕ,2≤n0 ∧ ∀n≥n0,∀(B : ℝ) (cs : ℕ→SharedPhase n B)
      (Γ : Finset ZPoint) (ε K : ℝ) (hn : 0<n),
      (∀j,(cs j).directions=Γ) → 1+2*(Γ.card:ℝ)≤D →
      (∀j<J,((cs j).horizon:ℝ)≤T) → 1≤B → B≤(n:ℝ)^d →
      (∀j,(cs j).K≤K) → K<2 →
      ∀(L : LineIndex n),specified Γ L → ∀ cell : Finset (Grid n),
      PhaseTails cs ε ((n:ℝ)^γ) K L hn δ J cell (2*(n:ℝ)^(-(3:ℝ))) := by
  let g := (δ/2)/(J:ℝ)
  have hg : 0<g := div_pos (by linarith) (by exact_mod_cast hJ)
  obtain ⟨n0,hn0,htail⟩ := exists_protectedCell_onePhase_power_tail T (1+δ) D d γ g 3
    hT (by linarith) hD hd hdγ hγ hg (by norm_num)
  refine ⟨n0,hn0,?_⟩
  intro n hnn B cs Γ ε K hn hΓ hcount htime hB hBd hKcfg hK L hsp cell
  let E := L.val ∩ cell
  let step := (δ/2)*(n:ℝ)/(J:ℝ)
  have hstep : g*(n:ℝ)=step := by dsimp [g,step]; ring
  have hsize := (Finset.card_le_card (Finset.inter_subset_left : L.val ∩ cell ⊆ L.val)).trans
    (specified_line_card_le_side hn Γ L hsp)
  have hcard : ((L.val ∩ cell).card:ℝ) ≤ n := by exact_mod_cast hsize
  have hcap : pieceCap L cell δ ≤ (1+δ)*n := by unfold pieceCap; linarith
  have hpart (N : ℕ) (hN : N≤1) (lo hi : ℝ)
      (hhi : hi≤pieceCap L cell δ) :
      protectedUniformPhaseGapTail cs ε ((n:ℝ)^γ) K L N E id hn J lo hi step
        (2*(n:ℝ)^(-(3:ℝ))) := by
    intro j hj b _ hbhi v ho hk hs hsv hb
    have hspj : specified (cs j).config.directions L := by
      change specified (cs j).directions L
      rw [hΓ j]
      exact hsp
    have hcountj : 1+2*((cs j).config.directions.card:ℝ)≤D := by
      change 1+2*((cs j).directions.card:ℝ)≤D
      rw [hΓ j]
      exact hcount
    have hcredit : protectedTimedCreditTotal (cs j).config L E v≤b := hb
    exact htail n hnn (cs j).config ε K L N E hn v (b+step)
      (htime j hj) hcountj hB hBd (hKcfg j) hK (cs j).mask_le_one
      hspj hN Finset.inter_subset_left ho hk hs
      (fun q hq=>hsv q (Finset.mem_inter.mp hq).1)
      ((hbhi.trans hhi).trans hcap)
      (by rw [hstep]; exact add_le_add hcredit le_rfl)
  constructor
  · exact hpart 0 (by omega) (E.card:ℝ) (pieceCap L cell (δ/2)) (by
      unfold pieceCap
      have hprod : 0≤δ*(n:ℝ) := mul_nonneg hδ.le (Nat.cast_nonneg _)
      nlinarith)
  · exact hpart 1 le_rfl (pieceCap L cell (δ/2)) (pieceCap L cell δ) le_rfl

private theorem stage_zero {n : ℕ} {B : ℝ} (cs : ℕ→SharedPhase n B)
    (ε M K : ℝ) (deadline : Grid n→ℝ) (start : ℝ) (L : LineIndex n) (p : Grid n)
    (hn : 0<n) (hB : 1≤B) (J : ℕ) (hJ : 0<J) (cell : Finset (Grid n))
    (Γ : Finset ZPoint) (hΓ : ∀j,(cs j).directions=Γ)
    (hKcfg : ∀j,(cs j).K≤K) (hK : K<2) (hK0 : 0≤K)
    (hsp : ∀j,specified (cs j).directions L) (hε : 0<ε) (hM : 0<M)
    (δ tail : ℝ) (hδ : 0≤δ) (htail : 0≤tail) :
    let E := L.val ∩ cell
    let step := (δ/2)*n/J
    (∀ j<J,∀v : ProtectedTimedState (cs j).config,
      occupancy v.1.val.1.physical.process L=0 → v.1.val.1.physical.clocks L≤K →
      v.1.val.1.AuxReady (cs j).directions ε M →
      (∀q∈L.val,0≤v.2 q ∧ v.2 q≤2*B) →
      protectedStateTotal (cs j).config L E id v≤(E.card:ℝ)+(j:ℝ)*step →
      (phaseLineForbiddenLaw (cs j).config ε M K L 0 hn v.1).real
        (protectedActualExceedance (cs j).config ε M L 0 E id hn v ((E.card:ℝ)+(j+1:ℕ)*step))≤tail) →
    (scheduledLineForbiddenLaw cs ε M K deadline start hn L 0 (augInitialState B hB deadline start) J).real
      (scheduledProtectedExceedance cs ε M deadline start L 0 E id hn
        (pieceCap L cell (δ/2)) J (protectedScheduleInitial B hB L deadline start))≤
      (2/(2-K))^2*(J:ℝ)*tail := by
  intro E step hphase
  let s := protectedScheduleInitial B hB L deadline start
  have hB0 : 0<B := zero_lt_one.trans_le hB
  have hphys : s.1=augInitialState B hB deadline start := rfl
  have ho : occupancy s.1.val.physical.process L=0 := by
    rw [hphys]
    simp only [occupancy,augInitialState_selected,Finset.empty_inter,Finset.card_empty]
  have hk : s.1.val.physical.clocks L≤K := by
    rw [hphys,augInitialState,augValidDeadlineRetirement_clocks]
    exact hK0
  have hs : s.1.val.AuxReady Γ ε M := augInitialState_auxReady B hB deadline start Γ ε M hε hM
  have hsv (q : Grid n) (hq : q∈L.val) : 0≤s.2.1 q ∧ s.2.1 q≤2*B :=
    protectedDeadlineBook_saved_bounds L (cs 0).directions (hsp 0) q hq deadline start _
      ⟨le_rfl,mul_nonneg (by norm_num) hB0.le⟩
  have hJ' : (0:ℝ)<J := by exact_mod_cast hJ
  have hstep : 0≤step := div_nonneg (mul_nonneg (by linarith) (Nat.cast_nonneg n)) hJ'.le
  have he : (E.card:ℝ)+(J:ℝ)*step=pieceCap L cell (δ/2) := by
    change (E.card:ℝ)+(J:ℝ)*((δ/2)*(n:ℝ)/(J:ℝ))=(E.card:ℝ)+(δ/2)*(n:ℝ)
    field_simp
  have h := scheduledLineForbidden_crossing_le_finite_phase cs ε M K deadline start L 0 (by omega)
    E id continuous_id p hn hB0 J s Γ hΓ hKcfg hK hsp ho hk hsv hs (E.card:ℝ) step tail hstep htail
    (protectedScheduleInitial_total_credit B hB L E deadline start).le hphase
  rw [he] at h
  exact h

private theorem stage_one {n : ℕ} {B : ℝ} (cs : ℕ→SharedPhase n B)
    (ε M K : ℝ) (deadline : Grid n→ℝ) (start : ℝ) (L : LineIndex n) (p : Grid n) (hp : p∈L.val)
    (hn : 0<n) (hB : 1≤B) (J : ℕ) (hJ : 0<J) (cell : Finset (Grid n))
    (Γ : Finset ZPoint) (hΓ : ∀j,(cs j).directions=Γ)
    (hKcfg : ∀j,(cs j).K≤K) (hK : K<2) (hK0 : 0≤K)
    (hsp : ∀j,specified (cs j).directions L) (hε : 0<ε) (hM : 0<M)
    (δ tail : ℝ) (hδ : 0≤δ) (htail : 0≤tail) :
    let E := L.val ∩ cell
    let lo := pieceCap L cell (δ/2)
    let hi := pieceCap L cell δ
    let step := (δ/2)*n/J
    protectedUniformPhaseGapTail cs ε M K L 1 E id hn J lo hi step tail →
    (scheduledLineRestartLaw cs ε M K deadline start L hn J (protectedScheduleInitial B hB L deadline start)).real
      (scheduledRestartGoodCrossing cs ε M deadline start L E id hn lo hi J
        (protectedScheduleInitial B hB L deadline start))≤
      tail+(2/(2-K))^2*((J-1:ℕ):ℝ)*tail := by
  intro E lo hi step hphase
  let s := protectedScheduleInitial B hB L deadline start
  have hB0 : 0<B := zero_lt_one.trans_le hB
  have ho : occupancy s.1.val.physical.process L=0 := by
    change occupancy (augInitialState B hB deadline start).val.physical.process L=0
    simp only [occupancy,augInitialState_selected,Finset.empty_inter,Finset.card_empty]
  have hk : s.1.val.physical.clocks L≤K := by
    change (augInitialState B hB deadline start).val.physical.clocks L≤K
    rw [augInitialState,augValidDeadlineRetirement_clocks]
    exact hK0
  have hs : s.1.val.AuxReady Γ ε M := augInitialState_auxReady B hB deadline start Γ ε M hε hM
  have hsv (q : Grid n) (hq : q∈L.val) : 0≤s.2.1 q ∧ s.2.1 q≤2*B :=
    protectedDeadlineBook_saved_bounds L (cs 0).directions (hsp 0) q hq deadline start _
      ⟨le_rfl,mul_nonneg (by norm_num) hB0.le⟩
  have hJ' : (0:ℝ)<J := by exact_mod_cast hJ
  have hstep : 0≤step := div_nonneg (mul_nonneg (by linarith) (Nat.cast_nonneg n)) hJ'.le
  have hgap : lo+(J:ℝ)*step≤hi := by
    change (E.card:ℝ)+(δ/2)*n+(J:ℝ)*((δ/2)*n/J)≤(E.card:ℝ)+δ*n
    have he : (J:ℝ)*((δ/2)*n/J)=(δ/2)*n := by field_simp
    rw [he]
    linarith
  refine scheduledRestartGoodCrossing_le_of_sections cs ε M K deadline start L E Finset.inter_subset_left
    id continuous_id monotone_id p hp hn hB0 lo hi J Γ hΓ hKcfg hK hsp s ho hk hsv hs _
    (add_nonneg htail (mul_nonneg (mul_nonneg (sq_nonneg _) (Nat.cast_nonneg _)) htail)) ?_
  rintro ⟨j,a⟩ hj v hv hkv hready hsv' hcredit
  have h := scheduledRemainderSection_crossing_le_finite_phase cs ε M K deadline start L 1 (by omega)
    E id continuous_id p hn hB0 j J hj Γ hΓ hKcfg hK hsp a hv hkv hready hsv'
    lo hi step tail hstep htail hgap hcredit hphase
  have hle : ((J-(j+1):ℕ):ℝ)≤((J-1:ℕ):ℝ) := by exact_mod_cast (show J-(j+1)≤J-1 by omega)
  exact h.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left hle (sq_nonneg _)) htail))

def crossing {n : ℕ} {B : ℝ} (cs : ℕ → SharedPhase n B)
    (ε M K : ℝ) (deadline : Grid n → ℝ) (start : ℝ) (L : LineIndex n)
    (hn : 0 < n) (hB : 1 ≤ B) (δ : ℝ) (J : ℕ) (cell : Finset (Grid n)) : ℝ :=
  let s := protectedScheduleInitial B hB L deadline start
  let E := L.val ∩ cell
  let lo := pieceCap L cell (δ/2)
  let hi := pieceCap L cell δ
  (scheduledLineForbiddenLaw cs ε M K deadline start hn L 0 s.1 J).real
    (scheduledProtectedExceedance cs ε M deadline start L 0 E id hn lo J s) +
  (scheduledLineRestartLaw cs ε M K deadline start L hn J s).real
    (scheduledRestartGoodCrossing cs ε M deadline start L E id hn lo hi J s)

theorem crossing_le {n : ℕ} {B : ℝ} (cs : ℕ → SharedPhase n B)
    (ε M K : ℝ) (deadline : Grid n → ℝ) (start : ℝ) (L : LineIndex n)
    (hn : 0 < n) (hB : 1 ≤ B) (J : ℕ) (hJ : 0 < J)
    (Γ : Finset ZPoint) (hΓ : ∀ j, (cs j).directions = Γ)
    (hKcfg : ∀ j, (cs j).K ≤ K) (hK : K < 2) (hK0 : 0 ≤ K)
    (hsp : ∀ j, specified (cs j).directions L) (hε : 0 < ε) (hM : 0 < M)
    (δ tail : ℝ) (hδ : 0 ≤ δ) (htail : 0 ≤ tail) (cell : Finset (Grid n))
    (hphase : PhaseTails cs ε M K L hn δ J cell tail) :
    crossing cs ε M K deadline start L hn hB δ J cell ≤
      (2/(2-K))^2*(J:ℝ)*tail + (tail + (2/(2-K))^2*((J-1:ℕ):ℝ)*tail) := by
  obtain ⟨p,hp,_⟩ := hsp 0
  unfold crossing
  apply add_le_add
  · apply stage_zero cs ε M K deadline start L p hn hB J hJ cell Γ hΓ
      hKcfg hK hK0 hsp hε hM δ tail hδ htail
    intro j hj v ho hk hs hsv hb
    let E := L.val ∩ cell
    let step := (δ/2)*(n:ℝ)/(J:ℝ)
    have hstep : 0≤step := div_nonneg (mul_nonneg (by linarith) (Nat.cast_nonneg n)) (Nat.cast_nonneg J)
    have hb0 : (E.card:ℝ)≤(E.card:ℝ)+(j:ℝ)*step :=
      le_add_of_nonneg_right (mul_nonneg (Nat.cast_nonneg _) hstep)
    have hJ' : (0:ℝ)<J := by exact_mod_cast hJ
    have hcap : (E.card:ℝ)+(J:ℝ)*step=pieceCap L cell (δ/2) := by
      change (E.card:ℝ)+(J:ℝ)*((δ/2)*(n:ℝ)/(J:ℝ))=(E.card:ℝ)+(δ/2)*(n:ℝ)
      field_simp
    have hle : (E.card:ℝ)+((j+1:ℕ):ℝ)*step≤pieceCap L cell (δ/2) := by
      rw [←hcap]
      exact add_le_add le_rfl (mul_le_mul_of_nonneg_right (by exact_mod_cast Nat.succ_le_of_lt hj) hstep)
    have he : (E.card:ℝ)+(j:ℝ)*step+step=(E.card:ℝ)+((j+1:ℕ):ℝ)*step := by push_cast; ring
    have hbound := hphase.1 j hj ((E.card:ℝ)+(j:ℝ)*step) hb0 (he.symm ▸ hle) v ho hk hs hsv hb
    change (phaseLineForbiddenLaw (cs j).config ε M K L 0 hn v.1).real
      (protectedActualExceedance (cs j).config ε M L 0 E id hn v ((E.card:ℝ)+(j:ℝ)*step+step))≤tail at hbound
    simpa only [he] using hbound
  · exact stage_one cs ε M K deadline start L p hp hn hB J hJ cell
      Γ hΓ hKcfg hK hK0 hsp hε hM δ tail hδ htail hphase.2

#print axioms uniform_piece_phase_tails
#print axioms crossing_le
end NoThreeLine481.WeightedClock
