import NTL157.Moments
import NTL157.Assembly

/-!
A direct interface to Part A. The finite marginal and directional estimates
are separated from constructing valid sweeps. The tolerance ε is arbitrary.
-/
noncomputable section
open Finset NoThreeLine
set_option autoImplicit false

namespace NTL157

structure DrawData (n : ℕ) where
  Ω : Type
  I : Type
  samples : Finset Ω
  w : Ω → ℝ
  sites : Finset (Grid n)
  p : Grid n → Pivot Ω
  dirs : Grid n → Finset I
  y : Grid n → I → Ω → ℝ
  e : Grid n → I → Ω → ℝ
  cap : Grid n → ℝ

namespace DrawData

variable {n : ℕ} (d : DrawData n) (μ ε : ℝ)

def mass (o : d.Ω) : ℝ := ∑ i ∈ d.sites, (d.p i).kept o

/-- Directed second moments and small error allowances are sufficient.
The total 2n upper bound on the original mass follows from row capacity
in the intended application. -/
structure Estimates : Prop where
  nonneg : ∀ o ∈ d.samples, 0 ≤ d.w o
  normalized : ∑ o ∈ d.samples, d.w o = 1
  baseline : (μ - ε) * n ≤ ∑ i ∈ d.sites, (d.p i).base
  rows : ∑ i ∈ d.sites, (d.p i).base ≤ 2 * (n : ℝ)
  directions : ∀ i ∈ d.sites, (d.p i).Directions d.samples d.w
    (d.dirs i) (d.y i) (d.e i) (d.cap i)
  low : ∀ i ∈ d.sites, (d.p i).lowCost ≤ (ε/6) * (d.p i).base
  mean : ∀ i ∈ d.sites, (d.p i).meanCost ≤ (ε/6) * (d.p i).base
  slope : ∀ i ∈ d.sites, (d.p i).squareCost ≤
    (ε/6) * (d.p i).base * (d.p i).T^2

theorem total_loss (he : 0 ≤ ε) (h : d.Estimates μ ε) :
    ∑ i ∈ d.sites, (d.p i).loss ≤ ε * n := by
  calc
    _ ≤ ∑ i ∈ d.sites, (ε/2) * (d.p i).base := by
      refine sum_le_sum fun i hi => ?_
      have hs := (div_le_iff₀ (pow_pos (h.directions i hi).gap 2)).mpr (h.slope i hi)
      unfold Pivot.loss
      linarith only [hs, h.low i hi, h.mean i hi]
    _ ≤ ε * n := by
      rw [← mul_sum]
      linarith only [mul_le_mul_of_nonneg_left h.rows he]

def batch (he : 0 ≤ ε) (h : d.Estimates μ ε)
    (sw : ∀ o ∈ d.samples, BoardSweep n (d.mass o) ε) : Batch n μ ε where
  Draw := d.Ω
  samples := d.samples
  w := d.w
  sites := d.sites
  p := d.p
  nonneg := h.nonneg
  normalized := h.normalized
  valid := fun i hi => Pivot.Directions.valid _ _ _ (h.directions i hi) h.nonneg
  baseline := h.baseline
  budget := d.total_loss μ ε he h
  sweep := sw

end DrawData

/-- For the fixed integer target it is sufficient to request one tolerance.
The remaining margin is 9 / 2560000000000000 after allowing five tolerances. -/
def tol : ℝ := 1 / 500000000000

theorem residual : tableMass - 5*tol - 157802/100000 = 9/2560000000000000 := by
  norm_num [tableMass, tol]

theorem fixed_board {n : ℕ} (hn : 0 < n) (d : DrawData n)
    (h : d.Estimates tableMass tol)
    (sw : ∀ o ∈ d.samples, BoardSweep n (d.mass o) tol) :
    ∃ a : Finset (Grid n), NoThree a ∧ 157802 * n ≤ 100000 * a.card := by
  have he : 0 < tol := by norm_num [tol]
  obtain ⟨a, ha, hm⟩ := (d.batch tableMass tol he.le h sw).output hn he
    (by norm_num [tol]) (by norm_num [tableMass])
  refine ⟨a, ha, ?_⟩
  have hb : (157802 : ℝ)/100000 ≤ tableMass - 5*tol := by linarith only [residual]
  have hk := (mul_le_mul_of_nonneg_right hb (Nat.cast_nonneg n)).trans hm
  have goal : (157802 : ℝ) * n ≤ 100000 * (a.card : ℝ) := by linarith only [hk]
  exact_mod_cast goal

/-- Explicit remaining obligations at one tolerance. The finite estimates
and sweep data have not yet been constructed for the family of boards. -/
def FixedInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ d : DrawData n, d.Estimates tableMass tol ∧
    Nonempty (∀ o ∈ d.samples, BoardSweep n (d.mass o) tol)

theorem target_of_fixed_inputs (h : FixedInputs) : Target157802 := by
  obtain ⟨N, hN⟩ := h
  refine ⟨N + 1, fun n hn => ?_⟩
  obtain ⟨d, hd, ⟨sw⟩⟩ := hN n (by omega)
  exact fixed_board (by omega) d hd sw

end NTL157

#print axioms NTL157.DrawData.total_loss
#print axioms NTL157.residual
#print axioms NTL157.fixed_board
#print axioms NTL157.target_of_fixed_inputs
