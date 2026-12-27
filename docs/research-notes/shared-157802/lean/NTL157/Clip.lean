import NTL157.Pairs
import NTL157.Board

/-!
D6 and A. One common draw, an arbitrary simultaneous deletion, and
a bound on every remaining pivot. One frequency premise concerns alarms,
the other concerns unmarked conditional means. Capping replaces the need
to model separate local marking experiments in the second moment.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane
open Finset NoThreeLine
open scoped Classical

structure Plan (n L : ℕ) (E K I : Type) [Field K] where
  sites : Finset (Grid n)
  site : Grid n → Site L E K
  lift : K →+ ZMod L
  alarm : Grid n → Draw L E K → Prop
  low : Grid n → Finset I
  lowPrev : Grid n → I → Finset (Grid n)
  high : Grid n → Finset I
  ray : Grid n → I → Ray K (Grid n)
  h : Grid n → ℝ
  A : Grid n → ℝ
  B : Grid n → ℝ
  T : Grid n → ℝ

variable {n L : ℕ} [NeZero L] {E K I : Type} [Field K] [Fintype E] [Fintype K]
namespace Plan
variable (p : Plan n L E K I)

def spec (x : Grid n) : Local L E K I where
  site := p.site x
  dirs := p.high x
  d i := (p.ray x i).d
  value i := (p.ray x i).clipped (p.site x) p.lift p.site (p.h x)
  low o := p.alarm x (((p.site x).atPivot p.lift).symm o)
  B := p.B x
  T := p.T x
  cap := (p.h x)^2 / 2

def board : Board n L E K I := ⟨p.sites, p.spec, p.lift⟩

def originalMean (x : Grid n) (u : ZMod L) (z : E) :=
  ∑ i ∈ p.high x, Slope.avg ((p.ray x i).unmarked (p.site x) p.lift p.site u z)

def bad (x : Grid n) (o : Draw L E K) :=
  p.B x + p.T x < p.originalMean x o.1 o.2.1

/-- The alarm is evaluated once, on the common draw before the high-risk test. -/
def marked (o : Draw L E K) (x : Grid n) :=
  if p.alarm x o then 0 else (p.site x).mass p.lift o

def lowRisk (x : Grid n) (f : Grid n → ℝ) :=
  ∑ i ∈ p.low x, Pairs.risk (p.lowPrev x i) f

def highRisk (x : Grid n) (f : Grid n → ℝ) :=
  ∑ i ∈ p.high x, Pairs.risk (p.ray x i).prev f

structure Bounds (μ ε : ℝ) : Prop where
  baseline : (μ - ε) * n ≤ ∑ i ∈ p.sites, (p.site i).b
  rows : ∑ i ∈ p.sites, (p.site i).b ≤ 2 * (n : ℝ)
  gap : ∀ x ∈ p.sites, 0 < p.T x
  risk : ∀ x ∈ p.sites, 0 ≤ p.B x
  single : ∀ x ∈ p.sites, ∀ i ∈ p.high x, (p.ray x i).d ≠ 0
  pair : ∀ x ∈ p.sites, ∀ i ∈ p.high x, ∀ j ∈ p.high x, i ≠ j →
    Slope.det (p.ray x i).d (p.ray x j).d ≠ 0
  aligned : ∀ x ∈ p.sites, ∀ i ∈ p.high x, (p.ray x i).aligned (p.site x) p.site
  line : ∀ x ∈ p.sites, (p.spec x).rare (p.spec x).low ε
  mean : ∀ x ∈ p.sites, (p.spec x).rare (p.bad x) ε
  tolerance : ∀ x ∈ p.sites, (p.h x)^2 / 2 * (p.B x + p.T x) ≤ ε/6 * (p.T x)^2
  low : ∀ o x, x ∈ p.sites → 0 < p.marked o x →
    p.lowRisk x (p.marked o) ≤ p.A x + p.T x
  loads : ∀ o x, x ∈ p.sites → 0 < p.marked o x → ∀ i ∈ p.high x,
    ∑ j ∈ (p.ray x i).prev, p.marked o j ≤ p.h x

variable {μ ε : ℝ}

omit [NeZero L] [Fintype E] in
theorem mean_le (x : Grid n) (u : ZMod L) (z : E) :
    (p.spec x).center u z ≤ p.originalMean x u z := by
  refine sum_le_sum fun i _ => div_le_div_of_nonneg_right
    (sum_le_sum fun v _ => min_le_left _ _) (Nat.cast_nonneg _)

theorem board_bounds (b : p.Bounds μ ε) : p.board.Bounds μ ε := by
  refine ⟨b.baseline, b.rows, fun x hx => ⟨b.gap x hx, b.risk x hx,
    div_nonneg (sq_nonneg _) (by norm_num), b.single x hx, b.pair x hx,
    fun i _ => (p.ray x i).bounds _ _ _ _, b.line x hx, ?_, b.tolerance x hx⟩⟩
  apply le_trans _ (b.mean x hx)
  refine sum_le_sum fun u _ => sum_le_sum fun v _ => ?_
  by_cases hh : (p.board.spec x).large (u,v)
  · have hb : p.bad x (u,v) := lt_of_lt_of_le hh (p.mean_le x u v.1)
    rw [if_pos hh, if_pos hb]
  · rw [if_neg hh]
    split <;> norm_num

/-- Use the alarm and the capped test on the support, and zero outside. -/
def cut (ε : ℝ) (o : Draw L E K) (x : Grid n) :=
  if x ∈ p.sites then ((p.spec x).pivot p.lift ε).kept o else 0

def peak (o : Draw L E K) (x : Grid n) :=
  ∑ i ∈ p.high x, (p.spec x).y p.lift i o

omit [Fintype E] [Fintype K] in
theorem marked_sandwich (o : Draw L E K) (x : Grid n) :
    0 ≤ p.marked o x ∧ p.marked o x ≤ (p.site x).mass p.lift o := by
  have hn : 0 ≤ (p.site x).mass p.lift o := Intercept.raw_nonneg
    (A := (p.site x).window) (off := (p.site x).shift p.lift)
    (p.site x).nonneg (p.site x).gain_nonneg o
  unfold marked
  split
  · exact ⟨le_rfl, hn⟩
  · exact ⟨hn, le_rfl⟩

omit [Fintype E] in
theorem cut_eq (o : Draw L E K) (x : Grid n) :
    p.cut ε o x =
    if x ∈ p.sites ∧ p.peak o x ≤ p.B x + 2*p.T x then p.marked o x else 0 := by
  by_cases h : x ∈ p.sites
  · unfold cut
    rw [if_pos h]
    simp only [Pivot.kept, Local.pivot, spec, Equiv.symm_apply_apply, marked, h,
      true_and, peak, ← not_le]
    split_ifs <;> tauto
  · simp [cut, h]

omit [Fintype E] in
theorem cut_sandwich (o : Draw L E K) (x : Grid n) :
    0 ≤ p.cut ε o x ∧ p.cut ε o x ≤ p.marked o x := by
  rw [p.cut_eq]
  split
  · exact ⟨(p.marked_sandwich o x).1, le_rfl⟩
  · exact ⟨le_rfl, (p.marked_sandwich o x).1⟩

/-- The high bound involves the marked load only for a surviving pivot. -/
theorem risk_bound (b : p.Bounds μ ε) (o : Draw L E K) (x : Grid n)
    (hx : 0 < p.cut ε o x) :
    p.lowRisk x (p.cut ε o) + p.highRisk x (p.cut ε o) ≤ p.A x + p.B x + 3*p.T x := by
  have hx' : x ∈ p.sites ∧ p.peak o x ≤ p.B x + 2*p.T x := by
    rw [p.cut_eq] at hx
    split at hx
    · assumption
    · exact (lt_irrefl _ hx).elim
  have hm := hx.trans_le (p.cut_sandwich o x).2
  have hf : ∀ j, 0 ≤ p.cut ε o j := fun j => (p.cut_sandwich o j).1
  have hg : ∀ j, p.cut ε o j ≤ p.marked o j := fun j => (p.cut_sandwich o j).2
  have low : p.lowRisk x (p.cut ε o) ≤ p.A x + p.T x := by
    apply le_trans _ (b.low o x hx'.1 hm)
    exact sum_le_sum fun _ _ => Pairs.mono _ (fun j _ => hf j) (fun j _ => hg j)
  have high : p.highRisk x (p.cut ε o) ≤ p.peak o x := by
    refine sum_le_sum fun i hi => ?_
    exact (p.ray x i).dominates (p.site x) p.lift p.site (b.aligned x hx'.1 i hi)
      o (p.h x) (p.cut ε o) (fun j _ => hf j)
      (fun j _ => (hg j).trans (p.marked_sandwich o j).2)
      ((sum_le_sum fun j _ => hg j).trans (b.loads o x hx'.1 hm i hi))
  linarith only [low, high, hx'.2]

/-- These finite deterministic conditions can be used by a sweep construction. -/
structure Safe (o : Draw L E K) (f : Grid n → ℝ) : Prop where
  sandwich : ∀ j, 0 ≤ f j ∧ f j ≤ p.marked o j
  support : ∀ j, 0 < f j → j ∈ p.sites
  risk : ∀ x, 0 < f x → p.lowRisk x f + p.highRisk x f ≤ p.A x + p.B x + 3*p.T x

theorem safe (b : p.Bounds μ ε) (o : Draw L E K) :
    p.Safe o (p.cut ε o) := by
  refine ⟨p.cut_sandwich o, ?_, p.risk_bound b o⟩
  intro j hj
  by_contra hh
  simp [cut, hh] at hj

theorem mass_eq (ε : ℝ) (o : Draw L E K) :
    (p.board.asDraw ε).mass o = ∑ x ∈ p.sites, p.cut ε o x := by
  refine sum_congr rfl fun j hj => ?_
  rw [cut, if_pos hj]
  rfl

variable [Nonempty E]

theorem selected (hn : 0 < n) (he : 0 < ε) (b : p.Bounds μ ε) :
    ∃ (o : Draw L E K) (f : Grid n → ℝ), p.Safe o f ∧
      (μ - 3*ε) * n < ∑ x ∈ p.sites, f x := by
  obtain ⟨o, ho⟩ := p.board.filtered hn he (p.board_bounds b)
  exact ⟨o, p.cut ε o, p.safe b o, ho.trans_eq (p.mass_eq ε o)⟩

def Sweeps (μ ε : ℝ) : Prop :=
  ∀ (o : Draw L E K) (f : Grid n → ℝ), p.Safe o f →
    (μ - 3*ε) * n < ∑ x ∈ p.sites, f x →
      Nonempty (BoardSweep n (∑ x ∈ p.sites, f x) ε)

theorem finish (hn : 0 < n) (b : p.Bounds tableMass tol) (sw : p.Sweeps tableMass tol) :
    ∃ a : Finset (Grid n), NoThree a ∧ 157802 * n ≤ 100000 * a.card := by
  apply p.board.finish hn (p.board_bounds b)
  intro o ho
  rw [p.mass_eq] at ho ⊢
  exact sw o _ (p.safe b o) ho

end Plan

def ClipInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L : ℕ) (_ : NeZero L) (E K I : Type)
    (_ : Field K) (_ : Fintype E) (_ : Fintype K) (_ : Nonempty E)
    (p : Plan n L E K I), p.Bounds tableMass tol ∧ p.Sweeps tableMass tol

theorem target_of_clip_inputs (h : ClipInputs) : Target157802 := by
  obtain ⟨N, hh⟩ := h
  refine ⟨N+1, fun n hn => ?_⟩
  obtain ⟨L,hL,E,K,I,hK,e,k,ne,p,hb,hw⟩ := hh n (by omega)
  exact p.finish (by omega) hb hw

end NTL157.Plane

#print axioms NTL157.Plane.Plan.mean_le
#print axioms NTL157.Plane.Plan.board_bounds
#print axioms NTL157.Plane.Plan.cut_eq
#print axioms NTL157.Plane.Plan.risk_bound
#print axioms NTL157.Plane.Plan.selected
#print axioms NTL157.Plane.Plan.finish
#print axioms NTL157.Plane.target_of_clip_inputs
