import NTL157.SweepFrozen
import NTL157.SweepGross
import NTL157.Penalty
import NTL157.Assembly

/-!
Instantiate the finite score theorem with the actual ordered trials.
The remaining work for the sweep concerns the penalties and their
bounds, including coverage for every possible reason for a freeze.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset NoThreeLine
open scoped Classical
variable {J R : Type} [DecidableEq J] (a : Params J)

abbrev History (J : Type) := List (J × Bool)

structure Certificate (loss : ℝ) (P : Penalties (History J) J R) : Prop where
  initial : P.Initial a.sites loss []
  step : ∀ l, a.Path l → ∀ i, a.due (a.run l) i →
    P.Step l ((i,false)::l) ((i,true)::l) ((a.run l).credit i)
  nonneg : ∀ l, a.Path l → (a.run l).live.card = 0 →
    ∀ r ∈ P.records, (P.tree r).Nonnegative l
  cover : ∀ l, a.Path l → (a.run l).live.card = 0 →
    ∀ x ∈ a.sites, 0 < (a.run l).credit x → a.fired (a.run l) x →
      ∃ r ∈ P.records, P.v r = x ∧ (P.tree r).Covers l (a.m x) ((a.run l).credit x)

variable {a} {loss : ℝ} {P : Penalties (History J) J R}

theorem Certificate.terminal (w : a.Certificate loss P) (h : a.Fit)
    {l} (q : a.Path l) (he : (a.run l).live.card = 0) :
    P.Terminal a.sites l a.m (a.run l).credit := by
  refine ⟨w.initial.roots,w.nonneg l q he,?_⟩
  intro x hx hp
  have hn : x ∉ (a.run l).live := by rw [card_eq_zero.mp he]; exact notMem_empty _
  exact w.cover l q he x hx hp (q.frozen h x hx hn hp)

variable {n H : ℕ}

/-- Exactly the two children computed by the line and pair rules. -/
def board (a : Params (Grid n)) (h : a.Fit) (net : a.net = gridNet n H)
    {P : Penalties (History (Grid n)) (Grid n) R} (w : a.Certificate loss P) :
    BoardSweep n a.mass loss where
  State := History (Grid n)
  Record := R
  valid := a.Path
  rank := fun l => (a.run l).live.card
  gross := fun l => a.gross (a.run l)
  out := fun l => (a.run l).out
  records := P.records
  pay := P.pay a.m
  start := []
  init := .nil
  credit := by simp [run,start,mass,gross]
  cost := P.initial (fun j hj => (h.bound j hj).1.le) w.initial
  terminal := by
    intro l q he
    constructor
    · apply net_legal H
      rw [← net]
      exact (q.valid h).legal
    · have hh := P.terminal (fun j hj => (h.bound j hj).1.le) (w.terminal h q he)
      exact add_le_add le_rfl hh
  step := by
    intro l q he
    obtain ⟨i,hi⟩ := a.exists_due he
    have v := q.valid h
    obtain ⟨hp,hp1,_⟩ := v.prob h hi.1
    refine ⟨(i,false)::l,(i,true)::l,(a.run l).credit i,.step q hi false,.step q hi true,
      a.decreases hi.1 false,a.decreases hi.1 true,hp.le,hp1.le,?_,?_⟩
    · exact (a.gross_average _ _ hi.1 (v.sub hi.1) (v.fresh i hi.1) hp.le hp1).ge
    · exact P.step (fun r hr => (h.bound _ (w.initial.roots r hr)).1.le)
        (w.step l q i hi)

theorem output (a : Params (Grid n)) (h : a.Fit) (net : a.net = gridNet n H)
    {P : Penalties (History (Grid n)) (Grid n) R} (w : a.Certificate loss P) :
    ∃ s : Finset (Grid n), NoThree s ∧ (1-loss)*a.mass ≤ (s.card:ℝ) :=
  (a.board h net w).run

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Certificate.terminal
#print axioms NTL157.Sweep.Params.board
#print axioms NTL157.Sweep.Params.output
