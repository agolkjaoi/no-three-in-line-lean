import NTL157.Filter
import NTL157.Score

/-!
Part A. Finite hypotheses are exposed at the level of pivot estimates and
one-step sweep certificates. The construction of those certificates is open.
The output uses the original integer determinant on Fin n × Fin n.
-/

set_option autoImplicit false
noncomputable section
open Finset NoThreeLine

namespace NTL157

/-- Local score data. The legal set occurs only at terminals. Intermediate states
do not need to be finite in number, provided their natural ranks decrease. -/
structure BoardSweep (n : ℕ) (mass σ : ℝ) where
  State : Type
  Record : Type
  valid : State → Prop
  rank : State → ℕ
  gross : State → ℝ
  out : State → Finset (Grid n)
  records : Finset Record
  pay : State → Record → ℝ
  start : State
  init : valid start
  credit : mass ≤ gross start
  cost : ∑ i ∈ records, pay start i ≤ σ * mass
  terminal : ∀ s, valid s → rank s = 0 →
    NoThree (out s) ∧ gross s ≤ ((out s).card : ℝ) + ∑ i ∈ records, pay s i
  step : ∀ s, valid s → 0 < rank s →
    ∃ a b p, valid a ∧ valid b ∧ rank a < rank s ∧ rank b < rank s ∧
      0 ≤ p ∧ p ≤ 1 ∧ gross s ≤ Score.average p (gross a) (gross b) ∧
      ∀ i ∈ records, Score.average p (pay a i) (pay b i) ≤ pay s i

theorem BoardSweep.run {n : ℕ} {mass σ : ℝ} (s : BoardSweep n mass σ) :
    ∃ a : Finset (Grid n), NoThree a ∧ (1 - σ) * mass ≤ (a.card : ℝ) := by
  obtain ⟨t, hv, ht, h⟩ := Score.sweep_bound s.valid s.rank s.gross
    (fun x => ((s.out x).card : ℝ)) s.records s.pay s.start mass σ
    s.init s.credit s.cost (fun x hx h0 => (s.terminal x hx h0).2) s.step
  exact ⟨s.out t, (s.terminal t hv ht).1, h⟩

/-- The finite inputs for a board. The last field describes the data needed
to start a sweep after a draw. None of these fields assumes a target size. -/
structure Batch (n : ℕ) (μ ε : ℝ) where
  Draw : Type
  samples : Finset Draw
  w : Draw → ℝ
  sites : Finset (Grid n)
  p : Grid n → Pivot Draw
  nonneg : ∀ o ∈ samples, 0 ≤ w o
  normalized : ∑ o ∈ samples, w o = 1
  valid : ∀ i ∈ sites, (p i).Valid samples w
  baseline : (μ - ε) * n ≤ ∑ i ∈ sites, (p i).base
  budget : ∑ i ∈ sites, (p i).loss ≤ ε * n
  sweep : ∀ o ∈ samples, BoardSweep n (∑ i ∈ sites, (p i).kept o) ε

/-- The pivot failures can be correlated across the whole board. -/
theorem Batch.output {n : ℕ} {μ ε : ℝ} (b : Batch n μ ε) (hn : 0 < n)
    (he : 0 < ε) (he1 : ε ≤ 1) (hm : μ ≤ 2) :
    ∃ s : Finset (Grid n), NoThree s ∧ (μ - 5*ε) * n ≤ (s.card : ℝ) := by
  have hn' : 0 < (n : ℝ) := by exact_mod_cast hn
  have hb : (μ - 3*ε) * n < ∑ i ∈ b.sites, ((b.p i).base - (b.p i).loss) := by
    rw [sum_sub_distrib]
    linarith only [b.baseline, b.budget, mul_pos he hn']
  obtain ⟨o, ho, hdraw⟩ := select_mass b.samples b.w b.sites b.p _
    b.nonneg b.normalized b.valid hb
  obtain ⟨s, hs, hcard⟩ := (b.sweep o ho).run
  refine ⟨s, hs, ?_⟩
  have h1 : μ - 5*ε ≤ (1 - ε)*(μ - 3*ε) := by
    linarith only [mul_le_mul_of_nonneg_right hm he.le, sq_nonneg ε]
  have h2 := mul_le_mul_of_nonneg_right h1 hn'.le
  rw [mul_assoc] at h2
  exact h2.trans ((mul_le_mul_of_nonneg_left hdraw.le (sub_nonneg.mpr he1)).trans hcard)

/-- The asymptotic obligation left to the geometry, filter and sweep. -/
def HasBatches (μ : ℝ) : Prop :=
  ∀ ε : ℝ, 0 < ε → ε ≤ 1 → ∃ N : ℕ, ∀ n ≥ N, Nonempty (Batch n μ ε)

def LowerEnvelope (μ : ℝ) : Prop :=
  ∀ c : ℝ, 0 ≤ c → c < μ → ∃ N : ℕ, ∀ n ≥ N,
    ∃ s : Finset (Grid n), NoThree s ∧ c * n ≤ (s.card : ℝ)

theorem transfer {μ : ℝ} (hm : μ ≤ 2) (h : HasBatches μ) : LowerEnvelope μ := by
  intro c hc hlt
  let ε := (μ - c) / 5
  have he : 0 < ε := by unfold ε; linarith
  have he1 : ε ≤ 1 := by unfold ε; linarith
  obtain ⟨N, hN⟩ := h ε he he1
  refine ⟨N+1, fun n hn => ?_⟩
  obtain ⟨b⟩ := hN n (by omega)
  have eq : μ - 5*ε = c := by unfold ε; ring
  have hres := b.output (by omega) he he1 hm
  rwa [eq] at hres

def tableMass : ℝ := 4039731200025609 / 2560000000000000

def Target157802 : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ s : Finset (Grid n), NoThree s ∧
    157802 * n ≤ 100000 * s.card

theorem table_margin :
    tableMass - 157802 / 100000 = 25609 / 2560000000000000 := by
  norm_num [tableMass]

/-- Conditional theorem. No instance of HasBatches tableMass is claimed. -/
theorem target_of_batches (h : HasBatches tableMass) : Target157802 := by
  obtain ⟨N, hN⟩ := transfer (μ := tableMass) (by norm_num [tableMass]) h
    (157802 / 100000) (by norm_num) (by norm_num [tableMass])
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨s, hs, hcard⟩ := hN n hn
  refine ⟨s, hs, ?_⟩
  have hr : (157802 : ℝ) * n ≤ 100000 * (s.card : ℝ) := by linarith
  exact_mod_cast hr

end NTL157

#print axioms NTL157.Batch.output
#print axioms NTL157.transfer
#print axioms NTL157.table_margin
#print axioms NTL157.target_of_batches
