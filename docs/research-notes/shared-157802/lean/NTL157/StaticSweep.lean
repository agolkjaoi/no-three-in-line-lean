import NTL157.ThreeParts
import NTL157.RetireGrid

/-!
# Static numerical conditions for the grid sweep

The proof of the sweep needs no further user-supplied certificate.
All inequalities below are on the design before selection. The three
depths and the incident-load cutoffs may be chosen separately.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Sweep Sweep.Params Finset NoThreeLine
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type}
    {ε b t s loss : ℝ} {d e k : ℕ} (a : Design n L M E) {f : Grid n → ℝ}

structure Tuning where
  ε : ℝ
  b : ℝ
  t : ℝ
  u : ℝ
  s : ℝ
  R : ℝ
  d : ℕ
  e : ℕ
  g : ℕ
  h : ℕ
  k : ℕ
  j : ℕ

def staticRate (w : Tuning) (x : Grid n) :=
  a.lineBound w.ε w.t w.u w.h +
    (retRate w.ε w.b w.t (a.pivotMass x) (a.pivotRisk x) w.d w.e w.k +
      (n:ℝ)^2 * pairFee w.ε w.t (pairPrice w.s w.R (1/(2*a.U)) w.d w.g w.j) w.j)

structure Tests (loss : ℝ) (w : Tuning) : Prop where
  scales : a.SweepScales w.ε w.b w.t
  peak : 1/(2*a.U) < w.b
  depth : 4 ≤ w.h
  lineScale : 3*(w.h:ℝ)*w.b ≤ w.t
  low : 2/a.U ≤ w.u
  high : a.cap ≤ w.u
  retire : a.Retirement w.ε w.b w.t w.d w.e w.k
  pairDepth : 0 < w.j
  pairScale : 3*(w.j:ℝ)*w.b ≤ w.t
  pairSmall : w.s ≤ 1/4
  pairCount : a.Degree w.s w.g
  risk_nn : 0 ≤ w.R
  risk : ∀ x ∈ a.sites, 0 < a.pivotMass x → a.pivotRisk x ≤ w.R
  cost : ∀ x ∈ a.sites, 0 < a.pivotMass x → a.staticRate w x ≤ loss

variable [NeZero L] {w : Tuning}

theorem pair_limits (mg : a.Margins loss) (hf : a.Exact f) (z : a.Tests loss w) :
    (a.sweepParams f w.ε w.b w.t).PairLimits w.s w.R (1/(2*a.U)) w.g w.j := by
  have up := (a.lines mg).up
  refine ⟨z.pairDepth,z.pairScale,
    lt_of_lt_of_le (div_pos (by norm_num) up) z.pairCount.low,z.pairSmall,
    by positivity,z.risk_nn,fun x _ => a.sweep_degree mg hf _ _ _ z.pairCount x,
    fun x _ => (hf.small x).2,?_⟩
  intro x hx
  obtain ⟨hs,hp,_⟩ := a.sweep_value hf x hx
  exact (a.sweep_retRisk_le hf x w.ε w.b w.t ((a.sweep_mem hf x).mp hx)).trans
    (z.risk x hs hp)

theorem total_le (mg : a.Margins loss) (hf : a.Exact f) (z : a.Tests loss w)
    (fit : (a.sweepParams f w.ε w.b w.t).Fit) (x : Grid n)
    (hx : x ∈ (a.sweepParams f w.ε w.b w.t).sites) :
    (a.sweepParams f w.ε w.b w.t).totalRate a.pivotRisk w.s w.R (1/(2*a.U))
        w.d w.e w.g w.h w.k w.j x ≤ loss := by
  obtain ⟨hs,hp,eq⟩ := a.sweep_value hf x hx
  have ls := a.line_setup hf fit z.depth z.lineScale
  have rs := a.retire_setup mg hf fit z.retire
  have ps := (a.pair_limits mg hf z).setup ls rs
  apply le_trans _ (z.cost x hs hp)
  unfold totalRate staticRate
  refine add_le_add (a.sweep_lineBound mg hf fit x z.low z.high z.depth) (add_le_add ?_ ?_)
  · change retRate w.ε w.b w.t (f x) _ _ _ _ ≤ _
    rw [eq]
  · apply mul_le_mul_of_nonneg_right _ ps.fee_nn
    have hN := card_le_univ (a.sweepParams f w.ε w.b w.t).sites
    simp only [Grid,Fintype.card_prod,Fintype.card_fin] at hN
    rw [sq]
    exact_mod_cast hN

theorem static_certificates (mg : a.Margins loss) (z : a.Tests loss w) (μ : ℝ) :
    a.SweepCertificates μ loss w.ε w.b w.t := by
  refine ⟨z.scales,z.peak,?_⟩
  intro f hf _
  have fit := a.sweep_fit hf z.scales (fun x _ => (hf.small x).2.trans_lt z.peak)
  exact all_penalties (a.line_setup hf fit z.depth z.lineScale)
    (a.retire_setup mg hf fit z.retire) (a.pair_limits mg hf z) (a.total_le mg hf z fit)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.pair_limits
#print axioms NTL157.GridLine.Design.total_le
#print axioms NTL157.GridLine.Design.static_certificates
