import NoThreeLine481.FiniteSieveTransfer
import NoThreeLine481.TerminalFieldReduction

/-! The finite continuum input to the analytic reduction. All rates are in
[0,1]. The terminal chord constraints and the angular constraint at a used
root's own deadline are independent of the board size. -/
set_option autoImplicit false
noncomputable section
open Filter
open scoped BigOperators Topology

namespace NoThreeLine481
open NoThreeLine PrimitiveLines FinitePhase FiniteDirections GridChord GridArea
  AuxiliaryODE BirthWitness GridLines SectionHeight

structure RectangularSchedule (ι : Type*) (J : ℕ) where
  times : Schedule J
  cells : Finset ι
  rect : ι → Rect
  vertical : Finset ℝ
  horizontal : Finset ℝ
  rate : Fin J → ZPoint → ι → ℝ
  separated : RectanglesSeparated cells rect
  inUnit : ∀ i ∈ cells, (rect i).InUnitSquare
  bounded : ∀ j z i, i ∈ cells → 0 ≤ rate j z i ∧ rate j z i ≤ 1

namespace RectangularSchedule
variable {ι : Type*} {J : ℕ}

def mass (f : RectangularSchedule ι J) : ℝ :=
  f.times.areaMass f.cells f.rect f.rate f.vertical f.horizontal

def value (f : RectangularSchedule ι J) (j : Fin J) (z : ZPoint) (x y : ℝ) : ℝ :=
  eraseGrid f.vertical f.horizontal (rectangleField f.cells f.rect (f.rate j (parity z))) x y

def deadline (f : RectangularSchedule ι J) (z : ZPoint) (x y : ℝ) : ℝ :=
  f.times.deadline (fun j => f.value j z x y)

def risk (f : RectangularSchedule ι J) (D : ℝ) (z : ZPoint) (x y : ℝ) : ℝ :=
  let w := f.times.prefixWeights f.rate (f.deadline z x y)
  (D/24) * ∑ k : Fin 4 × Fin 3, ∫ u in (0:ℝ)..1,
    pairAngularSquare f.cells f.rect (w (parity z)) (w (parity (z + nonzeroParity k.2)))
      k.1 f.vertical f.horizontal x y u

/-- Canonical un-oriented primitive directions are indexed by their shell
height. The underlying line set discards duplicates and opposite vectors. -/
def designatedDirection (Γ : Finset ZPoint) (e : ZPoint) : Prop :=
  ∃ d ∈ Γ, d ≠ (0,0) ∧ det e d = 0

def lineCapacity (f : RectangularSchedule ι J) (z : ZPoint) (x y : ℝ)
    (h : ℕ) (d : ZPoint) : ℝ :=
  let w := f.times.prefixWeights f.rate f.times.total
  let field := rectangleField f.cells f.rect (fun i => w (parity z) i + w (parity (z+d)) i)
  (if d.1 = (h:ℤ) then directionalChord 0 field x y ((d.2:ℝ)/h)
   else directionalChord 2 field x y ((d.1:ℝ)/h)) / (2*(h:ℝ))

structure GeometricBounds (f : RectangularSchedule ι J) (P : ReductionParameters)
    (sieve : AngularSieve) where
  D : ℝ
  density_le : finiteSieveDensity sieve.factors ≤ D
  designatedCap : ℝ
  ordinaryCap : ℝ
  riskCap : ℝ
  time_le : f.times.total ≤ P.T
  designated_lt : designatedCap < P.H
  ordinary_lt : ordinaryCap < P.lam
  risk_lt : riskCap < P.a
  chords : ∀ (z : ZPoint) (x y : ℝ), x ∈ Set.Icc 0 1 → y ∈ Set.Icc 0 1 →
    ∀ (h : ℕ) (d : ZPoint), d ∈ primitiveShell h →
    (designatedDirection P.Γ d → f.lineCapacity z x y h d ≤ designatedCap) ∧
    (¬ designatedDirection P.Γ d → f.lineCapacity z x y h d ≤ ordinaryCap)
  angular : ∀ (z : ZPoint) (x y : ℝ), x ∈ Set.Icc 0 1 → y ∈ Set.Icc 0 1 →
    0 < f.deadline z x y → f.risk D z x y ≤ riskCap

theorem normalized_coordinate_mem {n : ℕ} (i : Fin n) : (i.val : ℝ)/n ∈ Set.Icc 0 1 := by
  have hn : 0 < (n:ℝ) := by exact_mod_cast Nat.zero_lt_of_lt i.isLt
  exact ⟨by positivity, (div_le_one hn).2 (by exact_mod_cast i.isLt.le)⟩

theorem specified_iff_direction {n : ℕ} (Γ : Finset ZPoint) (p : Grid n)
    (L : RootBoardLineIndex p) :
    specified Γ L.val ↔ designatedDirection Γ (rootBoardLineDirection p L).2 := by
  classical
  let e := (rootBoardLineDirection p L).2
  have hline : L.val.val = directionLine p e := rootBoardLineDirection_line p L
  have hprim : Primitive e :=
    (Finset.mem_filter.mp (Finset.mem_sigma.mp (rootBoardLineDirection_mem p L)).2).2
  obtain ⟨q,hq,hpq⟩ := boardLine_has_other L.val p
  have hqe : q ∈ directionLine p e := hline ▸ hq
  have heq := (mem_gridLinePoints (gridEmbed p) e q).mp hqe
  rw [specified_iff_designated Γ p L.val L.property]
  constructor
  · intro h
    obtain ⟨d,hd,he⟩ := Finset.mem_image.mp (Finset.mem_inter.mp h).1
    have hqd : q ∈ directionLine p d := he.symm ▸ hq
    have hdq := (mem_gridLinePoints (gridEmbed p) d q).mp hqd
    exact ⟨d, (Finset.mem_filter.mp hd).1, (Finset.mem_filter.mp hd).2,
      det_parallel_trans _ _ _ (grid_difference_ne_zero p q hpq)
        (by rw [det_swap _ e, heq, neg_zero]) (by rw [det_swap _ d, hdq, neg_zero])⟩
  · rintro ⟨d, hd, hd0, hpar⟩
    have same : directionLine p d = L.val.val := by
      rw [hline]
      ext q
      simp only [directionLine, mem_gridLinePoints]
      exact (det_parallel_iff e d _ (primitive_ne_zero _ hprim) hd0 hpar).symm
    apply Finset.mem_inter.mpr
    refine ⟨Finset.mem_image.mpr ⟨d, Finset.mem_filter.mpr ⟨hd, hd0⟩, same⟩, ?_⟩
    rw [MixedConnection.boardLine_eq L.val p q L.property hq hpq]
    exact lineThrough_mem_linesThrough p q hpq

def Binary (f : RectangularSchedule ι J) : Prop :=
  ∀ j z i, i ∈ f.cells → f.rate j z i = 0 ∨ f.rate j z i = 1

def board (f : RectangularSchedule ι J) (binary : f.Binary) (n : ℕ) : BinaryBoardSchedule n J where
  schedule := f.times
  mask j := maskedTypedBoardWeight f.cells f.rect (f.rate j) f.vertical f.horizontal
  binary := by
    classical
    intro j q
    unfold maskedTypedBoardWeight eraseGrid
    split_ifs
    · exact Or.inl rfl
    · by_cases h : ∃ i ∈ f.cells, (f.rect i).contains (normX n (gridEmbed q)) (normY n (gridEmbed q))
      · obtain ⟨i,hi,hcell⟩ := h
        rw [rectangleField_eq_weight_of_contains _ _ _ _ _ f.separated i hi hcell]
        exact binary _ _ _ hi
      · left
        exact rectangleField_eq_zero_of_no_cell _ _ _ _ _ (fun i hi hcell => h ⟨i,hi,hcell⟩)

#print axioms specified_iff_direction
end RectangularSchedule
end NoThreeLine481
