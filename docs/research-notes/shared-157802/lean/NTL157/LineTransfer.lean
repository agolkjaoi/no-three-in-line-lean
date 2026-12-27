import NTL157.Lines
import NTL157.Rare

/-!
A finite transfer with the two line tests implemented. The remaining
analytic estimate on the filtering side concerns the original mean
over slopes. The sweep may use all the line bounds established below.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane
open Finset NoThreeLine LowRole
open scoped Classical

variable {n L M q : ℕ} [NeZero L] [Fact M.Prime] {E I : Type}
    (p : Plan n L E (ZMod M) I) {C W U μ ε : ℝ}

namespace Plan

/-- The alarm can be installed without a fixed point. Neither part of
this definition reads the previous alarm or the marked field. -/
def tested (layout : Layout p.site p.lift n q C (W*U^112))
    (family : Finset (Finset (Grid n))) (rest : Grid n → I → Finset (Grid n)) :=
  {p with alarm := fun x o => p.lowFailure x (rest x) U o ∨ layout.overload family x o}

theorem tested_rule (layout : Layout p.site p.lift n q C (W*U^112))
    (family : Finset (Finset (Grid n))) (rest : Grid n → I → Finset (Grid n))
    (x : Grid n) (o : Draw L E (ZMod M)) :
    (p.tested layout family rest).alarm x o ↔
    (p.tested layout family rest).lowFailure x (rest x) U o ∨ layout.overload family x o :=
  Iff.rfl

variable [Fintype E]

/-- D4 and D5 still have to provide the deterministic allowance, excess
and exceptional set, together with the last outer sum bound. -/
def MeanInput (ε : ℝ) (x : Grid n) : Prop :=
  ∃ (D : ZMod L → E → Prop) (F : ZMod L → E → ℝ) (d : ℝ),
    d < p.T x ∧
    (∀ u ∈ (p.site x).window, ∀ z, 0 ≤ F u z) ∧
    (∀ u ∈ (p.site x).window, ∀ z, ¬D u z →
      p.originalMean x u z ≤ p.B x + d + F u z) ∧
    p.outer x F + (p.T x - d) * p.outer x (fun u z => if D u z then 1 else 0) ≤
      (p.T x - d) * (p.size x * (ε/6))

structure Remaining (μ ε : ℝ) : Prop where
  baseline : (μ - ε) * n ≤ ∑ i ∈ p.sites, (p.site i).b
  rows : ∑ i ∈ p.sites, (p.site i).b ≤ 2 * (n : ℝ)
  gap : ∀ x ∈ p.sites, 0 < p.T x
  risk : ∀ x ∈ p.sites, 0 ≤ p.B x
  single : ∀ x ∈ p.sites, ∀ i ∈ p.high x, (p.ray x i).d ≠ 0
  pair : ∀ x ∈ p.sites, ∀ i ∈ p.high x, ∀ j ∈ p.high x, i ≠ j →
    Slope.det (p.ray x i).d (p.ray x j).d ≠ 0
  aligned : ∀ x ∈ p.sites, ∀ i ∈ p.high x, (p.ray x i).aligned (p.site x) p.site
  mean : ∀ x ∈ p.sites, p.MeanInput ε x
  tolerance : ∀ x ∈ p.sites, (p.h x)^2 / 2 * (p.B x + p.T x) ≤ ε/6 * (p.T x)^2

theorem bounds_of_lines (a : p.Lines ε) (b : p.Remaining μ ε) : p.Bounds μ ε := by
  refine ⟨b.baseline, b.rows, b.gap, b.risk, b.single, b.pair, b.aligned, a.line,
    ?_, b.tolerance, a.risk, fun o x hx _ => a.loads o x hx⟩
  intro x hx
  obtain ⟨D,F,d,hd,hf,hm,hc⟩ := b.mean x hx
  exact p.mean_of_excess x D F d hd hf hm hc

/-- No draw is mentioned in the conditions on the selected field. -/
structure Ready (a : p.Lines ε) (f : Grid n → ℝ) : Prop where
  support : ∀ x, 0 < f x → x ∈ p.sites
  small : ∀ x, 0 ≤ f x ∧ f x ≤ 1/(2*a.U)
  risk : ∀ x, 0 < f x → p.lowRisk x f + p.highRisk x f ≤ p.A x + p.B x + 3*p.T x
  high : ∀ S ∈ a.family, ∑ j ∈ S, f j ≤ 4*a.roles*a.C/a.U
  low : ∀ x, 0 < f x → ∀ i ∈ p.low x, x ∉ a.rest x i →
    (∑ j ∈ insert x (a.rest x i), f j) ≤
      (∑ j ∈ insert x (a.rest x i), (p.site j).b) + 1/a.U

omit [Fintype E] in
theorem ready (a : p.Lines ε) (o : Draw L E (ZMod M)) (f : Grid n → ℝ)
    (hf : p.Safe o f) : p.Ready a f := by
  refine ⟨hf.support, ?_, hf.risk, fun _ hs => a.high_full o f hf.sandwich hs,
    fun _ hx _ hi hn => a.low_full o f (fun j => (hf.sandwich j).2) hx hi hn⟩
  intro j
  refine ⟨(hf.sandwich j).1, (hf.sandwich j).2.trans ((p.marked_sandwich o j).2.trans ?_)⟩
  rw [Site.raw_formula]
  split
  · exact (a.layout.site_allow j).trans (a.layout.allow_le a.up a.pos a.root a.pivot _)
  · exact div_nonneg (by norm_num) (mul_nonneg (by norm_num) a.up.le)

variable [Nonempty E]

theorem selected_of_lines (a : p.Lines ε) (b : p.Remaining μ ε) (he : 0 < ε) :
    ∃ f : Grid n → ℝ, p.Ready a f ∧ (μ-3*ε)*n < ∑ x ∈ p.sites, f x := by
  have hn : 0 < n := Nat.cast_pos.mp (show 0 < (n:ℝ) by rw [← a.root]; exact pow_pos a.up _)
  obtain ⟨o,f,hf,hm⟩ := p.selected hn he (p.bounds_of_lines a b)
  exact ⟨f,p.ready a o f hf,hm⟩

def FromReady (a : p.Lines ε) (μ : ℝ) : Prop :=
  ∀ f : Grid n → ℝ, p.Ready a f → (μ-3*ε)*n < ∑ x ∈ p.sites, f x →
    Nonempty (BoardSweep n (∑ x ∈ p.sites, f x) ε)

theorem finish_lines (a : p.Lines tol) (b : p.Remaining tableMass tol)
    (sw : p.FromReady a tableMass) :
    ∃ s : Finset (Grid n), NoThree s ∧ 157802*n ≤ 100000*s.card := by
  have hn : 0 < n := Nat.cast_pos.mp (show 0 < (n:ℝ) by rw [← a.root]; exact pow_pos a.up _)
  exact p.finish hn (p.bounds_of_lines a b)
    (fun o f hf hm => sw f (p.ready a o f hf) hm)

end Plan

def LineInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E I : Type) (_ : Fintype E) (_ : Nonempty E)
    (p : Plan n L E (ZMod M) I) (a : p.Lines tol),
    p.Remaining tableMass tol ∧ p.FromReady a tableMass

theorem target_of_line_inputs (h : LineInputs) : Target157802 := by
  obtain ⟨N,h⟩ := h
  refine ⟨N, fun n hn => ?_⟩
  obtain ⟨L,M,hL,hM,E,I,fE,ne,p,a,b,sw⟩ := h n hn
  exact p.finish_lines a b sw

end NTL157.Plane

#print axioms NTL157.Plane.Plan.tested_rule
#print axioms NTL157.Plane.Plan.bounds_of_lines
#print axioms NTL157.Plane.Plan.ready
#print axioms NTL157.Plane.Plan.selected_of_lines
#print axioms NTL157.Plane.Plan.finish_lines
#print axioms NTL157.Plane.target_of_line_inputs
