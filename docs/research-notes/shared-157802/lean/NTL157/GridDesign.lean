import NTL157.LineTransfer
import NTL157.GridFamily

/-!
Construct the tested plan on Fin n × Fin n. The user of this theorem
supplies a support and a rank, not a set of predecessor rays, a list of
segments, or any probabilities for the two line tests.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Plane LowRole
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} {μ ε : ℝ}

/-- Numerical and label data before any estimates of the angular sums. -/
structure Design (n L M : ℕ) [Fact M.Prime] (E : Type) where
  sites : Finset (Grid n)
  rank : Grid n → ℕ
  inj : Set.InjOn rank ↑sites
  site : Grid n → Site L E (ZMod M)
  positions : ∀ x, (site x).pos = pos M x
  lift : ZMod M →+ ZMod L
  A : Grid n → ℝ
  B : Grid n → ℝ
  T : Grid n → ℝ
  C : ℝ
  U : ℝ
  W : ℝ
  Y : ℝ
  Z : ℝ
  q : ℕ
  layout : Layout site lift n q C (W*U^112)
  prime : ∀ r, Fact (layout.p r).Prime
  forms : ∀ r, letI := prime r; layout.FormData r
  coordinates : ∀ r, letI := prime r; ∀ x, (forms r).pos x = pos (layout.p r) x

namespace Design
variable (a : Design n L M E)

def H := Four.boundary a.U

def prev (x : Grid n) (d : Dir) :=
  (rest x d).filter fun y => y ∈ a.sites ∧ a.rank y < a.rank x

omit [NeZero L] in
theorem subset (x : Grid n) (d : Dir) : a.prev x d ⊆ rest x d := filter_subset _ _

omit [NeZero L] in
theorem mem_prev {x y : Grid n} {d : Dir} :
    y ∈ a.prev x d ↔ y ∈ line x d ∧ y ∈ a.sites ∧ a.rank y < a.rank x := by
  simp only [prev, mem_filter, rest, mem_erase]
  exact ⟨fun h => ⟨h.1.2,h.2⟩,fun h =>
    ⟨⟨fun he => (ne_of_lt h.2.2) (congrArg a.rank he),h.1⟩,h.2⟩⟩

def cap := 4*a.q*a.C/a.U

def rawPlan : Plan n L E (ZMod M) Dir where
  sites := a.sites
  site := a.site
  lift := a.lift
  alarm := fun _ _ => False
  low := fun _ => dirs 0 a.H
  lowPrev := a.prev
  high := fun _ => dirs a.H n
  ray := fun x d => ⟨a.prev x d,vec M d,fun y => (idx x d y : ZMod M)⟩
  h := fun _ => a.cap
  A := a.A
  B := a.B
  T := a.T

def plan := a.rawPlan.tested a.layout (family n a.H) rest

/-- The numerical costs use only the original site and risk data. -/
structure Margins (ε : ℝ) : Prop where
  small : n < M
  grid : 8*n^2 ≤ M
  root : a.U^128 = (n:ℝ)
  large : 3 ≤ a.U
  pos : 0 < a.C
  width : 0 ≤ a.W
  gap : 0 ≤ a.Y
  ratio : 0 ≤ a.Z
  fit : a.W ≤ a.U^15
  pivot : a.C*a.W ≤ a.U^15
  cost : Plan.lineCost a.q a.C a.W a.Y a.Z a.U ≤ ε/6
  widths : ∀ r, a.layout.Widths r a.Y a.Z
  base : ∀ x ∈ a.sites, a.plan.lowRisk x (fun j => (a.site j).b) ≤ a.A x
  margin : ∀ x ∈ a.sites, Plan.lowCost n a.C a.U (a.A x) ≤ 2*a.T x

def lines (b : a.Margins ε) : a.plan.Lines ε where
  C := a.C
  U := a.U
  W := a.W
  Y := a.Y
  Z := a.Z
  roles := a.q
  small := b.small
  grid := b.grid
  root := b.root
  large := b.large
  pos := b.pos
  width := b.width
  gap := b.gap
  ratio := b.ratio
  fit := b.fit
  pivot := b.pivot
  cost := b.cost
  layout := a.layout
  family := family n a.H
  rest := rest
  height := fun _ => ht
  low := fun x _ => low_charts a.plan a.positions x rfl (fun d _ => a.subset x d)
  prime := a.prime
  widths := b.widths
  view := by
    intro x _
    letI := a.prime (a.layout.role x)
    exact ⟨high_view a.layout _ (a.forms _) a.positions (a.coordinates _) x⟩
  ray := by
    intro x _ d hd
    exact ⟨line x d,line_mem x hd,fun y hy => (a.mem_prev.mp hy).1⟩
  alarm := a.rawPlan.tested_rule a.layout (family n a.H) rest
  base := b.base
  margin := b.margin
  cap := fun _ _ => le_rfl

variable [Fintype E]

/-- Baseline and mean hypotheses remaining after the line construction. -/
structure Estimates (μ ε : ℝ) : Prop where
  baseline : (μ - ε) * n ≤ ∑ i ∈ a.sites, (a.site i).b
  rows : ∑ i ∈ a.sites, (a.site i).b ≤ 2 * (n:ℝ)
  gap : ∀ x ∈ a.sites, 0 < a.T x
  risk : ∀ x ∈ a.sites, 0 ≤ a.B x
  mean : ∀ x ∈ a.sites, a.plan.MeanInput ε x
  tolerance : ∀ x ∈ a.sites, a.cap^2/2 * (a.B x + a.T x) ≤ ε/6 * (a.T x)^2

theorem remaining (b : a.Margins ε) (e : a.Estimates μ ε) :
    a.plan.Remaining μ ε := by
  refine ⟨e.baseline,e.rows,e.gap,e.risk,?_,?_,?_,e.mean,e.tolerance⟩
  · intro x _ d hd
    exact vec_ne (mem_dirs.mp (show d ∈ dirs a.H n from hd)).1
  · intro x _ d hd d' hd' hne
    obtain ⟨hg,_,dh⟩ := mem_dirs.mp (show d ∈ dirs a.H n from hd)
    obtain ⟨hg',_,eh⟩ := mem_dirs.mp (show d' ∈ dirs a.H n from hd')
    have hM := b.small
    have h8 := b.grid
    exact det_ne hg hg' dh eh hne (by omega)
  · intro x _ d _ y hy
    change (a.site y).pos - (a.site x).pos =
      ((idx x d y : ZMod M)*(vec M d).1, (idx x d y : ZMod M)*(vec M d).2)
    rw [a.positions, a.positions]
    exact displacement M (spec (a.mem_prev.mp hy).1)

end Design
end NTL157.GridLine

#print axioms NTL157.GridLine.Design.mem_prev
#print axioms NTL157.GridLine.Design.lines
#print axioms NTL157.GridLine.Design.remaining
