import NTL157.Incident
import NTL157.HighFamily
import NTL157.LowRisk

/-!
D3 on the plan. One fixed high-line family, one low test per site and
the original single draw. Neither a rare-event hypothesis for lines
nor a post-deletion load or low-risk bound is an input.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane.Plan
open Finset NoThreeLine LowRole
open scoped Classical

variable {n L M : ℕ} [NeZero L] [Fact M.Prime] {E I : Type}
    (p : Plan n L E (ZMod M) I) (ε : ℝ)

/-- Data to be supplied by the board, together with the finite margins.
The high family is a collection of sets of sites, shared by all pivots. -/
structure Lines where
  C : ℝ
  U : ℝ
  W : ℝ
  Y : ℝ
  Z : ℝ
  roles : ℕ
  small : n < M
  grid : 8*n^2 ≤ M
  root : U^128 = (n:ℝ)
  large : 3 ≤ U
  pos : 0 < C
  width : 0 ≤ W
  gap : 0 ≤ Y
  ratio : 0 ≤ Z
  fit : W ≤ U^15
  pivot : C*W ≤ U^15
  cost : lineCost roles C W Y Z U ≤ ε/6
  layout : Layout p.site p.lift n roles C (W*U^112)
  family : Finset (Finset (Grid n))
  rest : Grid n → I → Finset (Grid n)
  height : Grid n → I → ℕ
  low : ∀ x ∈ p.sites, p.LowLines x (rest x) U (height x)
  prime : ∀ r, Fact (layout.p r).Prime
  widths : ∀ r, layout.Widths r Y Z
  view : ∀ x ∈ p.sites, letI := prime (layout.role x); Nonempty (layout.View family (layout.role x) x)
  ray : ∀ x ∈ p.sites, ∀ i ∈ p.high x, ∃ S ∈ family, (p.ray x i).prev ⊆ S
  alarm : ∀ x o, p.alarm x o ↔ p.lowFailure x (rest x) U o ∨ layout.overload family x o
  base : ∀ x ∈ p.sites, p.lowRisk x (fun j => (p.site j).b) ≤ p.A x
  margin : ∀ x ∈ p.sites, lowCost n C U (p.A x) ≤ 2*p.T x
  cap : ∀ x ∈ p.sites, 4*roles*C/U ≤ p.h x

variable {p ε} (d : p.Lines ε)

namespace Lines
theorem up : 0 < d.U := by linarith only [d.large]

theorem low_rule (x : Grid n) (o : Draw L E (ZMod M)) :
    p.lowFailure x (d.rest x) d.U o → p.alarm x o :=
  fun h => (d.alarm x o).mpr (.inl h)

theorem high_rule (x : Grid n) (o : Draw L E (ZMod M)) :
    d.layout.overload d.family x o → p.alarm x o :=
  fun h => (d.alarm x o).mpr (.inr h)

theorem covered {x : Grid n} (hx : x ∈ p.sites)
    (u : ZMod L) (hu : u ∈ (p.site x).window) :
    Four.Covered n M d.U d.Y d.Z (p.remainder x (d.rest x) d.U u) := by
  letI := d.prime (d.layout.role x)
  obtain ⟨v⟩ := d.view x hx
  apply d.layout.cover d.family _ rfl v (d.widths _) d.small hu
  intro e V h
  exact ((d.alarm x _).mp h.1).resolve_left h.2

include d in
theorem line [Fintype E] (x : Grid n) (hx : x ∈ p.sites) :
    (p.spec x).rare (p.spec x).low ε :=
  p.line_of_cover x (d.rest x) d.layout (d.low x hx) d.small d.grid d.pos d.width
    d.gap d.ratio d.large d.root (d.covered hx) d.cost

include d in
theorem risk (o : Draw L E (ZMod M)) (x : Grid n) (hx : x ∈ p.sites)
    (hm : 0 < p.marked o x) :
    p.lowRisk x (p.marked o) ≤ p.A x + p.T x :=
  p.low_after x (d.rest x) d.layout (d.low x hx) d.up (d.base x hx)
    (d.margin x hx) (d.low_rule x) o hm

theorem high_full (o : Draw L E (ZMod M)) (f : Grid n → ℝ)
    (hf : ∀ j, 0 ≤ f j ∧ f j ≤ p.marked o j)
    {S : Finset (Grid n)} (hS : S ∈ d.family) :
    ∑ j ∈ S, f j ≤ 4*d.roles*d.C/d.U :=
  d.layout.retained d.family d.up d.pos d.root d.fit o f (fun j => (hf j).1)
    (fun j => (hf j).2.trans (p.marked_sandwich o j).2)
    (fun j hj hh => p.no_alarm j o (hj.trans_le (hf j).2) (d.high_rule j o hh)) hS

include d in
theorem loads (o : Draw L E (ZMod M)) (x : Grid n) (hx : x ∈ p.sites)
    (i : I) (hi : i ∈ p.high x) :
    ∑ j ∈ (p.ray x i).prev, p.marked o j ≤ p.h x := by
  obtain ⟨S,hS,sub⟩ := d.ray x hx i hi
  have hn (j) := (p.marked_sandwich o j).1
  exact (sum_le_sum_of_subset_of_nonneg sub (fun j _ _ => hn j)).trans
    ((d.high_full o (p.marked o) (fun j => ⟨hn j, le_rfl⟩) hS).trans (d.cap x hx))

theorem low_full (o : Draw L E (ZMod M)) (f : Grid n → ℝ)
    (hf : ∀ j, f j ≤ p.marked o j) {x : Grid n} (hx : 0 < f x)
    {i : I} (hi : i ∈ p.low x) (omitX : x ∉ d.rest x i) :
    (∑ j ∈ insert x (d.rest x i), f j) ≤
      (∑ j ∈ insert x (d.rest x i), (p.site j).b) + 1/d.U :=
  p.low_line_after x (d.rest x) d.layout d.up d.pos d.root d.pivot
    (d.low_rule x) o f hf hx hi omitX

end Lines
end NTL157.Plane.Plan

#print axioms NTL157.Plane.Plan.Lines.covered
#print axioms NTL157.Plane.Plan.Lines.line
#print axioms NTL157.Plane.Plan.Lines.risk
#print axioms NTL157.Plane.Plan.Lines.high_full
#print axioms NTL157.Plane.Plan.Lines.loads
#print axioms NTL157.Plane.Plan.Lines.low_full
