import NoThreeLine481.FractionalMaskCells

/-! The deterministic inputs used by the original fractional process. -/
set_option autoImplicit false
noncomputable section
open Filter
open scoped BigOperators Topology
namespace NoThreeLine481.RectangularSchedule
open NoThreeLine PrimitiveLines FiniteDirections FinitePhase GridArea GridChord
  AuxiliaryODE BirthWitness SectionHeight SpecifiedBoardCount
variable {ι : Type*} {J : ℕ}

def mask (f : RectangularSchedule ι J) {n : ℕ} (j : Fin J) : Grid n → ℝ :=
  maskedTypedBoardWeight f.cells f.rect (f.rate j) f.vertical f.horizontal

theorem mask_bounds (f : RectangularSchedule ι J) {n : ℕ} (j : Fin J) (q : Grid n) :
    0 ≤ f.mask j q ∧ f.mask j q ≤ 1 := by
  have h := rectangleField_point_bounds f.cells f.rect (f.rate j (parity (gridEmbed q))) 1
    (normX n (gridEmbed q)) (normY n (gridEmbed q)) zero_le_one f.separated (f.bounded j _)
  have hb := maskedTypedBoardWeight_bounds f.cells f.rect (f.rate j) f.vertical f.horizontal q h.1
  exact ⟨hb.1,hb.2.trans h.2⟩

def cellCount (f : RectangularSchedule ι J) : ℕ := Fintype.card f.Piece

def cellsOnBoard (f : RectangularSchedule ι J) (n : ℕ) (i : Fin f.cellCount) : Finset (Grid n) :=
  f.piecePoints n ((Fintype.equivFin f.Piece).symm i)

def coefficients (f : RectangularSchedule ι J) (j : ℕ) (i : Fin f.cellCount) : ℝ :=
  if h : j < J then f.pieceRate ⟨j,h⟩ ((Fintype.equivFin f.Piece).symm i) else 0

theorem coefficients_bounds (f : RectangularSchedule ι J) (j : ℕ) (i : Fin f.cellCount) :
    0 ≤ f.coefficients j i ∧ f.coefficients j i ≤ 1 := by
  unfold coefficients
  split
  · exact f.pieceRate_bounds _ _
  · norm_num

theorem mask_eq_sum (f : RectangularSchedule ι J) (n : ℕ) (j : Fin J) :
    f.mask j = sectionCellMask (f.cellsOnBoard n) (f.coefficients j.val) := by
  rw [mask,f.phaseMask_eq_piece_sum n j]
  funext q
  unfold sectionCellMask
  exact Fintype.sum_equiv (Fintype.equivFin f.Piece) _ _ (fun i => by
    simp [cellsOnBoard, coefficients, j.isLt])

private theorem eventually_div_lt (C η : ℝ) (hη : 0 < η) : ∀ᶠ n : ℕ in atTop, C/(n:ℝ) < η := by
  obtain ⟨N, hN⟩ := exists_nat_gt (C/η)
  filter_upwards [eventually_ge_atTop N, eventually_ge_atTop 1] with n hn hpos
  apply (div_lt_iff₀ (by exact_mod_cast hpos : (0:ℝ) < n)).2
  rw [mul_comm]
  exact (div_lt_iff₀ hη).1 (hN.trans_le (by exact_mod_cast hn))

theorem mass_tendsto (f : RectangularSchedule ι J) :
    Tendsto (fun n => f.times.boardInputMass (f.mask (n := n))) atTop (𝓝 f.mass) := by
  apply Metric.tendsto_nhds.mpr
  intro η hη
  filter_upwards [eventually_ge_atTop 1, eventually_div_lt
    (f.times.total*(12*(f.cells.card:ℝ)+f.vertical.card+f.horizontal.card)) η hη] with n hn he
  rw [Real.dist_eq]
  exact (f.times.normalized_board_mass_error _ _ _ _ _ hn f.separated f.inUnit f.bounded).trans_lt he

theorem eventually_board_geometry (f : RectangularSchedule ι J)
    (P : ReductionParameters) (sieve : AngularSieve) (g : f.GeometricBounds P sieve) :
    ∀ᶠ n : ℕ in atTop,
      (∀ L ∈ specifiedBoardLines n P.Γ,
        (∑ q ∈ L.val, f.times.cumulative (fun j => f.mask j q) f.times.total)/(n:ℝ) ≤ P.H) ∧
      (∀ (p : Grid n) (L : RootBoardLineIndex p), ¬specified P.Γ L.val →
        (∑ q ∈ L.val.val.erase p, f.times.cumulative (fun j => f.mask j q) f.times.total)/(n:ℝ) ≤ P.lam) ∧
      (∀ p : Grid n, 0 < scheduleProcessDeadline f.times f.mask p →
        normalizedPairSum p (fun q => f.times.cumulative (fun j => f.mask j q)
          (scheduleProcessDeadline f.times f.mask p)) ≤ P.a*Real.log n) := by
  let w := f.times.prefixWeights f.rate f.times.total
  let C := (4*(f.cells.card:ℝ)+2)*f.times.total
  have hw := f.times.prefixWeights_bounds f.cells f.rate f.bounded f.times.total f.times.total_nonneg le_rfl
  have ha := sieve.eventually_pair_budget f.cells f.rect f.vertical f.horizontal f.times.total
    g.D g.riskCap P.a f.times.total_nonneg g.density_le g.risk_lt f.separated f.inUnit
  filter_upwards [eventually_ge_atTop 1, ha,
    eventually_div_lt C _ (sub_pos.mpr g.designated_lt),
    eventually_div_lt C _ (sub_pos.mpr g.ordinary_lt)] with n hn hpairs hD hO
  let u := fun q : Grid n => f.times.cumulative (fun j => f.mask j q) f.times.total
  have hfull (p : Grid n) (L : RootBoardLineIndex p) :
      (∑ q ∈ L.val.val, u q)/(n:ℝ) ≤
        shellChord f.cells f.rect w p (rootBoardLineDirection p L)/(2*(rootLineHeight p L:ℝ)) + C/n := by
    simpa only [one_mul,C] using fullLineInput_le_scaled_chord f.cells f.rect w p L u
      f.times.total 1 hn f.times.total_nonneg zero_le_one f.separated
      (fun z i hi => by rw [abs_of_nonneg (hw z i hi).1]; exact (hw z i hi).2) f.inUnit (fun q _ => by
        change f.times.cumulative (fun j => maskedTypedBoardWeight f.cells f.rect (f.rate j)
          f.vertical f.horizontal q) f.times.total ≤ 1*_
        rw [one_mul, f.times.integral_phaseBoard _ _ _ _ _ q _ f.times.total_nonneg]
        exact (maskedTypedBoardWeight_bounds _ _ _ _ _ q (rectangleField_point_bounds
          _ _ _ _ _ _ f.times.total_nonneg f.separated (hw _)).1).2)
  have hc (p : Grid n) (L : RootBoardLineIndex p) :=
    g.chords (gridEmbed p) (normX n (gridEmbed p)) (normY n (gridEmbed p))
      (normalized_coordinate_mem p.1) (normalized_coordinate_mem p.2) _ _
      (Finset.mem_sigma.mp (rootBoardLineDirection_mem p L)).2
  constructor
  · intro L hL
    have hs := (Finset.mem_filter.mp hL).2
    obtain ⟨p,hp,_⟩ := hs
    let Lp : RootBoardLineIndex p := ⟨L,hp⟩
    have h : shellChord f.cells f.rect w p (rootBoardLineDirection p Lp)/(2*(rootLineHeight p Lp:ℝ))
        ≤ g.designatedCap := (hc p Lp).1 ((specified_iff_direction _ p Lp).mp (Finset.mem_filter.mp hL).2)
    exact (hfull p Lp).trans (by linarith only [h,hD])
  constructor
  · intro p L hL
    have h : shellChord f.cells f.rect w p (rootBoardLineDirection p L)/(2*(rootLineHeight p L:ℝ))
        ≤ g.ordinaryCap := (hc p L).2 (fun hd => hL ((specified_iff_direction _ p L).mpr hd))
    have hnon (q : Grid n) : 0 ≤ u q := (f.times.cumulative_bounds _ (fun j => f.mask_bounds j q)
      f.times.total f.times.total_nonneg).1
    exact (div_le_div_of_nonneg_right (Finset.sum_le_sum_of_subset_of_nonneg (Finset.erase_subset p L.val.val)
      (fun q _ _ => hnon q)) (Nat.cast_nonneg n)).trans ((hfull p L).trans (by linarith only [h,hO]))
  · intro p hp
    let t := f.deadline (gridEmbed p) (normX n (gridEmbed p)) (normY n (gridEmbed p))
    have ht : 0 < t := hp
    change normalizedPairSum p (fun q => f.times.cumulative
      (fun j => maskedTypedBoardWeight f.cells f.rect (f.rate j) f.vertical f.horizontal q) t) ≤ _
    simp_rw [f.times.integral_phaseBoard _ _ _ _ _ _ t ht.le]
    exact hpairs p _ (f.times.prefixWeights_bounds _ _ f.bounded t ht.le (f.times.deadline_le_total _))
      (g.angular _ _ _ (normalized_coordinate_mem p.1) (normalized_coordinate_mem p.2) ht)

#print axioms eventually_board_geometry
end NoThreeLine481.RectangularSchedule
