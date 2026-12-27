import NTL157.ScaleFinish
import NTL157.ScaleFrequency
import NTL157.ScaleTrim
import NTL157.ScaleWeight

/-! An averaged alternative. Prune once, before running the unchanged
random filter. Only the original board has to satisfy the weighted test. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine
open scoped Classical
namespace Design
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E]
    (a : Design n L M E) (r : Fin a.q → Table.Role)

def failure (x : Grid n) := a.plan.freq x (a.room r x)

structure Aggregate : Prop extends a.Parameters r where
  baseline : (tableMass - tol/2)*n ≤ ∑ x ∈ a.sites, (a.site x).b
  budget : (∑ x ∈ a.sites, (a.site x).b * a.failure r x) ≤ tol^2/12*n

variable {r} [Nonempty E]

theorem raw_of_aggregate (p : a.Aggregate r) :
    (a.trim (fun x => a.failure r x ≤ tol/6)).Raw r := by
  refine ⟨⟨p.grid,p.root,p.positive,p.density,p.roles,p.W,p.Y,p.Z,p.widths,p.peak,p.low⟩,
    Scale.retain a.sites (fun x => (a.site x).b) (a.failure r) n
      (fun x _ => (a.site x).nonneg) (fun x _ => a.plan.freq_nonneg x _)
      p.baseline p.budget,?_⟩
  intro x hx
  exact a.tail_trim _ r x ((a.plan.freq_iff x _).mp (mem_filter.mp hx).2)

end Design

def AggregateInputs : Prop :=
  ∃ N : ℕ, ∀ n ≥ N, ∃ (L M : ℕ) (_ : NeZero L) (_ : Fact M.Prime)
    (E : Type) (_ : Fintype E) (_ : Nonempty E) (a : Design n L M E)
    (r : Fin a.q → Table.Role), a.Aggregate r

theorem raw_of_aggregate_inputs (h : AggregateInputs) : RawInputs := by
  obtain ⟨N,g⟩ := h
  refine ⟨N,?_⟩
  intro n hn
  obtain ⟨L,M,nz,hp,E,fe,ne,a,r,p⟩ := g n hn
  exact ⟨L,M,nz,hp,E,fe,ne,a.trim (fun x => a.failure r x ≤ tol/6),r,
    a.raw_of_aggregate p⟩

theorem target_of_aggregate (h : AggregateInputs) : Target157802 :=
  target_of_raw (raw_of_aggregate_inputs h)

end NTL157.GridLine

#print axioms NTL157.GridLine.Design.raw_of_aggregate
#print axioms NTL157.GridLine.raw_of_aggregate_inputs
#print axioms NTL157.GridLine.target_of_aggregate
