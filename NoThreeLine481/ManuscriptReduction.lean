import NoThreeLine481.AnalyticReduction

/-! Theorem 1.1 of the English manuscript, in its continuum notation.
The capacity uses the time integral of the actual boundary-zero field,
including for both coordinate directions. -/
set_option autoImplicit false
noncomputable section
open MeasureTheory Filter
open scoped BigOperators Topology Interval
namespace NoThreeLine481.RectangularSchedule
open NoThreeLine FinitePhase FiniteDirections PrimitiveLines
variable {ι : Type*} {J : ℕ}

/-- Grid lines are cell boundaries: no open cell contains a point on them.
An open-cell partition can also be supplied with both extra erasure sets empty. -/
def GridAligned (f : RectangularSchedule ι J) : Prop :=
  ∀ i ∈ f.cells, ∀ x y, (f.rect i).contains x y → x ∉ f.vertical ∧ y ∉ f.horizontal

theorem gridAligned_of_empty (f : RectangularSchedule ι J) (hv : f.vertical = ∅)
    (hh : f.horizontal = ∅) : f.GridAligned := by
  intro i hi x y hc
  simp [hv,hh]

private theorem erase_eq (f : RectangularSchedule ι J) (hg : f.GridAligned) (w : ι → ℝ) :
    eraseGrid f.vertical f.horizontal (rectangleField f.cells f.rect w) =
      rectangleField f.cells f.rect w := by
  classical
  funext x y
  by_cases hb : x ∈ f.vertical ∨ y ∈ f.horizontal
  · rw [eraseGrid, if_pos hb]
    exact (rectangleField_eq_zero_of_no_cell _ _ _ _ _ (fun i hi h =>
      hb.elim (hg i hi x y h).1 (hg i hi x y h).2)).symm
  · simp [eraseGrid,hb]

/-- Time-integrated field of the parity type represented by z. -/
def cumulativeField (f : RectangularSchedule ι J) (z : ZPoint) (t x y : ℝ) : ℝ :=
  ∫ u in (0:ℝ)..t, f.times.phaseField f.cells f.rect f.rate f.vertical f.horizontal (parity z) u x y

private theorem cumulativeField_eq (f : RectangularSchedule ι J) (hg : f.GridAligned)
    (z : ZPoint) (t : ℝ) (ht : 0 ≤ t) (x y : ℝ) :
    f.cumulativeField z t x y = rectangleField f.cells f.rect (f.times.prefixWeights f.rate t (parity z)) x y := by
  rw [cumulativeField, f.times.integral_phaseField _ _ _ _ _ _ _ _ _ ht, f.erase_eq hg]

/-- Major-coordinate chord of the two alternating parity fields divided by twice
the primitive height. The vector is taken from the canonical primitive shell. -/
def terminalCapacity (f : RectangularSchedule ι J) (z : ZPoint) (x y : ℝ) (h : ℕ) (d : ZPoint) : ℝ :=
  let field := fun a b => f.cumulativeField z f.times.total a b + f.cumulativeField (z+d) f.times.total a b
  (if d.1 = (h:ℤ) then directionalChord 0 field x y ((d.2:ℝ)/h)
   else directionalChord 2 field x y ((d.1:ℝ)/h)) / (2*(h:ℝ))

theorem terminalCapacity_eq (f : RectangularSchedule ι J) (hg : f.GridAligned) (z : ZPoint)
    (x y : ℝ) (h : ℕ) (d : ZPoint) : f.terminalCapacity z x y h d = f.lineCapacity z x y h d := by
  simp only [terminalCapacity,lineCapacity,f.cumulativeField_eq hg _ _ f.times.total_nonneg,rectangleField_add_weights]

/-- Four charts and three partner types; all four fields use the same
deadline of the root (z,x,y). -/
def deadlineRisk (f : RectangularSchedule ι J) (D : ℝ) (z : ZPoint) (x y : ℝ) : ℝ :=
  let t := f.deadline z x y
  (D/24) * ∑ k : Fin 4 × Fin 3, ∫ u in (0:ℝ)..1,
    (directionalChord k.1 (fun a b => f.cumulativeField z t a b +
      f.cumulativeField (z + nonzeroParity k.2) t a b) x y u)^2

theorem deadlineRisk_eq (f : RectangularSchedule ι J) (hg : f.GridAligned)
    (D : ℝ) (z : ZPoint) (x y : ℝ) (ht : 0 ≤ f.deadline z x y) :
    f.deadlineRisk D z x y = f.risk D z x y := by
  simp only [deadlineRisk,risk,pairAngularSquare_eq_add_weights,angularSquare,f.erase_eq hg]
  simp only [rectangleField_add_weights,f.cumulativeField_eq hg _ _ ht]

/-- Geometric conditions and exponents of the manuscript. All constants are
chosen before the board size. -/
structure Admissible (f : RectangularSchedule ι J) (sieve : AngularSieve) where
  Γ : Finset ZPoint
  K : ℝ
  ρ : ℝ
  lam : ℝ
  d : ℝ
  γ : ℝ
  ξ : ℝ
  ζ : ℝ
  κH : ℝ
  κL : ℝ
  rstar : ℝ
  D : ℝ
  density_le : finiteSieveDensity sieve.factors ≤ D
  hK : 0 < K ∧ K < 2
  hρ : 0 < ρ ∧ ρ < 1
  hlam : 0 ≤ lam ∧ lam < 1-ρ
  hexponents : 0 < d ∧ d < γ ∧ γ < 1
  hξ : 0 < ξ ∧ ξ < d
  hζ : 0 < ζ
  hgap : 0 < 1-d-2*ξ-ζ
  hκH : 0 < κH
  hκL : 0 < κL
  hrstar : 0 ≤ rstar ∧ rstar < d
  gridAligned : f.GridAligned
  capacity : ∀ (z : ZPoint) (x y : ℝ), x ∈ Set.Icc 0 1 → y ∈ Set.Icc 0 1 →
    ∀ h dvec, dvec ∈ primitiveShell h →
    (designatedDirection Γ dvec → f.terminalCapacity z x y h dvec ≤ K-κH) ∧
    (¬designatedDirection Γ dvec → f.terminalCapacity z x y h dvec ≤ lam-κL)
  angular : ∀ (z : ZPoint) (x y : ℝ), x ∈ Set.Icc 0 1 → y ∈ Set.Icc 0 1 →
    0 < f.deadline z x y → f.deadlineRisk D z x y ≤ rstar

/-- Intermediate bounds absorb the vanishing lattice errors. The process
itself uses the manuscript's unchanged guards, cutoffs and exponents. -/
def Admissible.parameters {f : RectangularSchedule ι J} {sieve : AngularSieve}
    (a : f.Admissible sieve) : ReductionParameters where
  Γ := a.Γ
  K := a.K
  ρ := a.ρ
  T := f.times.total
  H := a.K-a.κH/2
  lam := a.lam
  a := (a.rstar+a.d)/2
  d := a.d
  γ := a.γ
  ζ := a.ζ
  hK₀ := a.hK.1.le
  hK₂ := a.hK.2
  hρ₀ := a.hρ.1
  hρ₁ := a.hρ.2.le
  hT := f.times.total_nonneg
  hH := by linarith only [a.hκH]
  hlam := a.hlam.2
  ha := by linarith only [a.hrstar.1,a.hrstar.2]
  had := by linarith only [a.hrstar.2]
  hdγ := a.hexponents.2.1
  hγ := a.hexponents.2.2
  hζ := a.hζ
  hζd := by linarith only [a.hgap,a.hξ.1]

private def Admissible.geometry {f : RectangularSchedule ι J} {sieve : AngularSieve}
    (a : f.Admissible sieve) : f.GeometricBounds a.parameters sieve where
  D := a.D
  density_le := a.density_le
  designatedCap := a.K-a.κH
  ordinaryCap := a.lam-a.κL
  riskCap := a.rstar
  time_le := le_rfl
  designated_lt := by change a.K-a.κH < a.K-a.κH/2; linarith only [a.hκH]
  ordinary_lt := by change a.lam-a.κL < a.lam; linarith only [a.hκL]
  risk_lt := by change a.rstar < (a.rstar+a.d)/2; linarith only [a.hrstar.2]
  chords := by
    intro z x y hx hy h d hd
    simpa only [Admissible.parameters, ← f.terminalCapacity_eq a.gridAligned] using a.capacity z x y hx hy h d hd
  angular := by
    intro z x y hx hy ht
    exact (f.deadlineRisk_eq a.gridAligned a.D z x y ht.le).ge.trans (a.angular z x y hx hy ht)

/-- Theorem 1.1, including the empty time partition. -/
theorem theorem_1_1 (f : RectangularSchedule ι J) (sieve : AngularSieve) (a : f.Admissible sieve) :
    (∀ n ω, NoThree (f.output a.parameters n ω)) ∧
    Tendsto (f.meanDensity a.parameters) atTop (𝓝 f.mass) ∧
    ∀ c < f.mass, ∀ᶠ n in atTop, ∃ S : Finset (Grid n), NoThree S ∧ c*(n:ℝ) ≤ S.card := by
  cases J with
  | succ k => exact f.analytic_reduction a.parameters (Nat.succ_pos k) sieve a.geometry
  | zero =>
    have hmass : f.mass = 0 := by simp [mass,Schedule.areaMass_eq_phase_sum]
    have hempty (n : ℕ) (ω : BoardClockPath n) : f.output a.parameters n ω = ∅ := by
      by_cases hn : 0 < n
      · simp only [output,dif_pos hn,scheduleProcessOutput,scheduleProcessState,recycledPhaseState,
          recycledPhases,RecycledBoardProcess.iterate,augInitialState_selected]
      · simp [output,hn]
    have hmean (n : ℕ) : f.meanDensity a.parameters n = 0 := by simp [meanDensity,hempty]
    refine ⟨f.output_legal a.parameters, ?_, ?_⟩
    · simpa only [hmass, funext hmean] using (tendsto_const_nhds (x := (0:ℝ)) (f := (atTop : Filter ℕ)))
    · intro c hc
      apply Filter.Eventually.of_forall
      intro n
      refine ⟨∅, by simp [NoThree], ?_⟩
      rw [hmass] at hc
      simpa using mul_nonpos_of_nonpos_of_nonneg hc.le (Nat.cast_nonneg n : (0:ℝ) ≤ n)

#print axioms theorem_1_1
end NoThreeLine481.RectangularSchedule
