import NoThreeLine481.RectangularReduction
import NoThreeLine.SectionCreditIntegral

/-! A fractional rectangle schedule has a fixed number of cell/type pieces
on every board. Their coefficients recover the rates of the original process
without subdividing time. -/
set_option autoImplicit false
noncomputable section
open MeasureTheory Set
open scoped BigOperators

namespace NoThreeLine481
open NoThreeLine PrimitiveLines FiniteDirections FinitePhase GridArea GridChord
  AuxiliaryODE BirthWitness EtaMixedGenerator

namespace RectangularSchedule
variable {ι : Type*} {J : ℕ}

abbrev Piece (f : RectangularSchedule ι J) := GridType × ↥f.cells

def piecePoints (f : RectangularSchedule ι J) (n : ℕ) (i : f.Piece) : Finset (Grid n) := by
  classical
  exact Finset.univ.filter (fun q =>
    pointType q = i.1 ∧ normX n (gridEmbed q) ∉ f.vertical ∧
    normY n (gridEmbed q) ∉ f.horizontal ∧
    (f.rect i.2).contains (normX n (gridEmbed q)) (normY n (gridEmbed q)))

def pieceRate (f : RectangularSchedule ι J) (j : Fin J) (i : f.Piece) : ℝ :=
  f.rate j (gridTypeZ i.1) i.2

theorem piece_count (f : RectangularSchedule ι J) : Fintype.card f.Piece = 4*f.cells.card := by
  simp [Piece, GridType, Fintype.card_prod]

theorem pieceRate_bounds (f : RectangularSchedule ι J) (j : Fin J) (i : f.Piece) :
    0 ≤ f.pieceRate j i ∧ f.pieceRate j i ≤ 1 :=
  f.bounded j (gridTypeZ i.1) i.2 i.2.property

theorem phaseMask_eq_piece_sum (f : RectangularSchedule ι J) (n : ℕ) (j : Fin J) :
    maskedTypedBoardWeight f.cells f.rect (f.rate j) f.vertical f.horizontal =
      sectionCellMask (f.piecePoints n) (f.pieceRate j) := by
  classical
  funext q
  let x := normX n (gridEmbed q)
  let y := normY n (gridEmbed q)
  change eraseGrid f.vertical f.horizontal
    (rectangleField f.cells f.rect (f.rate j (parity (gridEmbed q)))) x y = _
  by_cases hb : x ∈ f.vertical ∨ y ∈ f.horizontal
  · have hnone (i : f.Piece) : q ∉ f.piecePoints n i := by
      intro h
      obtain ⟨_,hx,hy,_⟩ := (Finset.mem_filter.mp h).2
      exact hb.elim hx hy
    simp [eraseGrid, hb, sectionCellMask, hnone]
  · have hx : x ∉ f.vertical := fun h => hb (Or.inl h)
    have hy : y ∉ f.horizontal := fun h => hb (Or.inr h)
    simp only [eraseGrid, hb, if_false]
    unfold rectangleField sectionCellMask
    rw [Fintype.sum_prod_type, Finset.sum_eq_single (pointType q)]
    · rw [← Finset.sum_attach]
      apply Finset.sum_congr rfl
      intro i _
      have hmem : q ∈ f.piecePoints n (pointType q,i) ↔ (f.rect i.val).contains x y := by
        simpa only [piecePoints, Finset.mem_filter, Finset.mem_univ, true_and] using
          (show (pointType q = pointType q ∧ x ∉ f.vertical ∧ y ∉ f.horizontal ∧
            (f.rect i.val).contains x y) ↔ _ by simp [hx, hy])
      by_cases hi : (f.rect i.val).contains x y <;>
        simp [pieceRate, Rect.field, gridTypeZ_pointType, hmem, hi]
    · intro t _ ht
      apply Finset.sum_eq_zero
      intro i _
      have hout : q ∉ f.piecePoints n (t,i) := fun h => ht (Finset.mem_filter.mp h).2.1.symm
      simp [hout]
    · simp

end RectangularSchedule

/-- Integrating a section-cell mask over a finite set counts each piece with
its actual coefficient. This also holds when the pieces overlap. -/
theorem sum_sectionCellMask {n : ℕ} {α : Type*} [Fintype α]
    (U : Finset (Grid n)) (cells : α → Finset (Grid n)) (c : α → ℝ) :
    (∑ q ∈ U, sectionCellMask cells c q) = ∑ i, c i * ((U ∩ cells i).card:ℝ) := by
  classical
  unfold sectionCellMask
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  rw [← Finset.mul_sum, ← Finset.sum_filter]
  have he : U.filter (fun q => q ∈ cells i) = U ∩ cells i := by ext q; simp
  simp [he]

/-- The deterministic error in the line credit is the cell tolerance times
the sum of the coefficients. The self-point term occurs once. -/
theorem physicalLineCreditRate_weighted_budget {n : ℕ} {α : Type*} [Fintype α]
    (cfg : FlowConfig n) (cells : α → Finset (Grid n)) (c : α → ℝ)
    (hc : ∀ i, 0 ≤ c i) (hm : cfg.mask = sectionCellMask cells c)
    (hunit : ∀ q, cfg.mask q ≤ 1)
    (hn : 0 < n) (hB : 0 ≤ cfg.B) (L : LineIndex n) (p : Grid n) (hpL : p ∈ L.val)
    (a : AugmentedState n) (ha : a.Valid cfg.B) (δ : ℝ)
    (hsec : ∀ i, actualLineSectionMass L p (cells i) a ≤
      (((L.val ∩ cells i).erase p).card:ℝ) + δ*n) :
    physicalLineCreditRate cfg.directions cfg.mask L a.physical ≤
      binaryLineInputRate cfg.mask L p + δ*(∑ i, c i) + cfg.B/n := by
  have h := physicalLineCreditRate_cell_budget hn cfg.directions cells c hc
    (fun q => hm ▸ ⟨cfg.mask_nonneg q, hunit q⟩) L p hpL a cfg.B δ hB ha hsec
  have he (i : α) : (L.val.erase p) ∩ cells i = (L.val ∩ cells i).erase p := by
    ext q
    simp
  simpa only [hm, binaryLineInputRate, sum_sectionCellMask, he] using h

/-- A single original stopped observation: if none of its cells crosses the
section threshold during this segment, integrate the weighted credit rate
only through its executed time. -/
theorem observed_step_weighted_credit_budget {n : ℕ} {α : Type*} [Fintype α]
    (cfg : FlowConfig n) (ε M : ℝ) (cells : α → Finset (Grid n)) (c : α → ℝ)
    (hc : ∀ i, 0 ≤ c i) (hm : cfg.mask = sectionCellMask cells c)
    (hunit : ∀ q, cfg.mask q ≤ 1) (hn : 0 < n) (hB : 0 ≤ cfg.B)
    (L : LineIndex n) (p : Grid n) (hpL : p ∈ L.val) (δ : ℝ)
    (x : TimedObservation cfg × CandidateData n)
    (hopen : ¬phaseRootClosed p (observedTimedProjection cfg x.1))
    (hgood : ∀ i, ¬lineSectionAllTimeExceedance cfg ε M L p (cells i)
      ((((L.val ∩ cells i).erase p).card:ℝ) + δ*n) x) :
    augTimedLineLoss cfg ε M L (x.1.1,x.2) ≤ birthElapsed cfg ε M (x.1.1,x.2) *
      (binaryLineInputRate cfg.mask L p + δ*(∑ i, c i) + cfg.B/n) := by
  let s := x.1.1
  let z := x.2
  let t := augAdvance cfg ε M (augTimedInput cfg s,z.1.1)
  let rate := binaryLineInputRate cfg.mask L p + δ*(∑ i, c i) + cfg.B/n
  by_cases hd : AugTimedDone cfg s
  · have hd' : s.val.2 ≤ 0 ∨ s.val.1.physical.process.stopped = true := (birthDone_iff cfg s).mpr hd
    change augTimedLineLoss cfg ε M L (s,z) ≤ birthElapsed cfg ε M (s,z)*rate
    simp only [augTimedLineLoss, birthElapsed, birthDone, hd', if_true, zero_mul, le_refl]
  · have hd' : ¬ (s.val.2 ≤ 0 ∨ s.val.1.physical.process.stopped = true) :=
      (birthDone_iff cfg s).not.mpr hd
    have ht := augAdvance_mem cfg ε M (augTimedInput cfg s) s.property.1.1 z.1.1
    have hb (u : ℝ) (hu : u ∈ Icc 0 t) :
        selectedLineCreditRate cfg (augTimedInput cfg s).1.1 L u ≤ rate := by
      apply physicalLineCreditRate_weighted_budget cfg cells c hc hm hunit hn hB L p hpL _
        (selectedAugmentedCurve_valid cfg (augTimedInput cfg s).1 s.property.1.1 s.property.1.2 u
          ⟨hu.1,hu.2.trans (ht.2.trans (augGuardTime_mem cfg ε M _ s.property.1.1).2)⟩) δ
      intro i
      exact le_of_not_gt (fun h => hgood i ((lineSectionAllTimeExceedance_iff cfg ε M L p
        (cells i) _ x).mpr ⟨hopen,u,hu.1,hu.2,h⟩))
    change augTimedLineLoss cfg ε M L (s,z) ≤ birthElapsed cfg ε M (s,z)*rate
    simp only [augTimedLineLoss, birthElapsed, birthDone, hd', if_false]
    calc
      _ ≤ ∫ _u in (0:ℝ)..t, rate := intervalIntegral.integral_mono_on ht.1
        ((selectedLineCreditRate_continuous cfg _ L).intervalIntegrable 0 t) intervalIntegrable_const hb
      _ = _ := by simp only [intervalIntegral.integral_const, sub_zero, smul_eq_mul, t]

#print axioms RectangularSchedule.phaseMask_eq_piece_sum
#print axioms physicalLineCreditRate_weighted_budget
#print axioms observed_step_weighted_credit_budget
end NoThreeLine481
