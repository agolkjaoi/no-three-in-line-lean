import NTL157.Local

/-!
The finite plane experiment feeds the conditional bound on the integer
grid. A witness for every sufficiently large board is still required.
-/
set_option autoImplicit false
noncomputable section
open Finset NoThreeLine

namespace NTL157.Plane
open Intercept

variable {n L : ℕ} [NeZero L] {E K I : Type} [Field K] [Fintype E] [Fintype K]

structure Board (n L : ℕ) (E K I : Type) [Field K] where
  sites : Finset (Grid n)
  spec : Grid n → Local L E K I
  lift : K →+ ZMod L

namespace Board
variable (b : Board n L E K I)

def asDraw (ε : ℝ) : DrawData n where
  Ω := Draw L E K
  I := I
  samples := univ
  w := uniform
  sites := b.sites
  p i := (b.spec i).pivot b.lift ε
  dirs i := (b.spec i).dirs
  y i := (b.spec i).y b.lift
  e i := (b.spec i).avgY b.lift
  cap i := (b.spec i).cap

structure Bounds (μ ε : ℝ) : Prop where
  baseline : (μ - ε) * n ≤ ∑ i ∈ b.sites, (b.spec i).site.b
  rows : ∑ i ∈ b.sites, (b.spec i).site.b ≤ 2 * (n : ℝ)
  sites : ∀ i ∈ b.sites, (b.spec i).Bounds ε

variable [Nonempty E] {μ ε : ℝ}

theorem estimates (h : b.Bounds μ ε) : (b.asDraw ε).Estimates μ ε := by
  refine ⟨fun o _ => uniform_nonneg o, uniform_total, h.baseline, h.rows,
    fun i hi => (b.spec i).directions b.lift (h.sites i hi),
    fun _ _ => le_rfl, fun _ _ => le_rfl, ?_⟩
  intro i hi
  let a := b.spec i
  change a.site.b * (a.cap * (a.B + a.T)) ≤ ε / 6 * a.site.b * a.T^2
  rw [mul_comm (ε/6), mul_assoc a.site.b (ε/6)]
  exact mul_le_mul_of_nonneg_left (h.sites i hi).tolerance a.site.nonneg

/-- This part uses no sweep, and no threshold other than the given tolerance. -/
theorem filtered (hn : 0 < n) (he : 0 < ε) (h : b.Bounds μ ε) :
    ∃ o : Draw L E K, (μ - 3*ε) * n < (b.asDraw ε).mass o := by
  let d := b.asDraw ε
  have hd := b.estimates h
  have hn' : (0:ℝ) < n := by exact_mod_cast hn
  have hb : (μ - 3*ε) * n < ∑ i ∈ d.sites, ((d.p i).base - (d.p i).loss) := by
    rw [sum_sub_distrib]
    linarith only [hd.baseline, d.total_loss μ ε he.le hd, mul_pos he hn']
  obtain ⟨o, _, ok⟩ := select_mass d.samples d.w d.sites d.p _
    hd.nonneg hd.normalized (fun i hi => Pivot.Directions.valid _ _ _
      (hd.directions i hi) hd.nonneg) hb
  exact ⟨o, ok⟩

/-- Only the large-mass draws need a sweep. -/
def Completes (ε μ : ℝ) : Prop :=
  ∀ o : Draw L E K, (μ - 3*ε) * n < (b.asDraw ε).mass o →
    Nonempty (BoardSweep n ((b.asDraw ε).mass o) ε)

theorem finish (hn : 0 < n) (h : b.Bounds tableMass tol)
    (sw : b.Completes tol tableMass) :
    ∃ a : Finset (Grid n), NoThree a ∧ 157802 * n ≤ 100000 * a.card := by
  obtain ⟨o, high⟩ := b.filtered hn (by norm_num [tol]) h
  obtain ⟨s⟩ := sw o high
  obtain ⟨a, ha, hm⟩ := s.run
  have hc : (157802:ℝ)/100000 ≤ (1 - tol) * (tableMass - 3*tol) := by
    norm_num [tol, tableMass]
  have h1 := mul_le_mul_of_nonneg_right hc (Nat.cast_nonneg n)
  have h2 := mul_le_mul_of_nonneg_left high.le (show 0 ≤ 1 - tol by norm_num [tol])
  rw [mul_assoc] at h1
  have goal : (157802:ℝ) * n ≤ 100000 * (a.card : ℝ) := by linarith only [h1,h2,hm]
  exact ⟨a, ha, by exact_mod_cast goal⟩

end Board

/-- The board-dependent arithmetic and the sweep witnesses remain open. -/
def Inputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L : ℕ) (_ : NeZero L) (E K I : Type)
    (_ : Field K) (_ : Fintype E) (_ : Fintype K) (_ : Nonempty E)
    (b : Board n L E K I), b.Bounds tableMass tol ∧ b.Completes tol tableMass

theorem target_of_plane_inputs (h : Inputs) : Target157802 := by
  obtain ⟨N, hh⟩ := h
  refine ⟨N+1, fun n hn => ?_⟩
  obtain ⟨L,hL,E,K,I,hK,e,k,ne,b,hb,hw⟩ := hh n (by omega)
  exact b.finish (by omega) hb hw

end NTL157.Plane

#print axioms NTL157.Plane.Board.estimates
#print axioms NTL157.Plane.Board.filtered
#print axioms NTL157.Plane.Board.finish
#print axioms NTL157.Plane.target_of_plane_inputs
