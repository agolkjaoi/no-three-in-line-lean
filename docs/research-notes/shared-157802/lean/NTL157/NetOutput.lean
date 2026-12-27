import NTL157.SweepBoard

/-!
# Part E. Finite output on an arbitrary line system

Only the given sites can be tried, and every prefix obeys the two-hit
limit. A certificate supplies a bound on the loss in the deterministic
choice of a terminal path. No coordinates or enumeration of the ambient
type are required.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J R : Type} [DecidableEq J] {a : Params J}

theorem Path.out_subset {l} (q : a.Path l) (h : a.Fit) :
    (a.run l).out ⊆ a.sites := by
  induction q with
  | nil => exact empty_subset _
  | @step l i q hd X ih =>
    cases X
    · exact ih
    · exact insert_subset ((q.valid h).sub hd.1) ih

theorem Certificate.output {loss : ℝ} {P : Penalties (History J) J R}
    (w : a.Certificate loss P) (h : a.Fit) :
    ∃ s : Finset J, s ⊆ a.sites ∧ (∀ L ∈ a.net.lines, (s ∩ L).card ≤ 2) ∧
      (1-loss)*a.mass ≤ (s.card:ℝ) := by
  have hm : ∀ j ∈ a.sites, 0 ≤ a.m j := fun j hj => (h.bound j hj).1.le
  have win : ∃ l, a.Path l ∧ (a.run l).live.card = 0 ∧
      (1-loss)*a.mass ≤ ((a.run l).out.card:ℝ) := by
    refine Score.sweep_bound a.Path (fun l => (a.run l).live.card)
      (fun l => a.gross (a.run l)) (fun l => ((a.run l).out.card:ℝ))
      P.records (P.pay a.m) [] a.mass loss .nil ?_ (P.initial hm w.initial) ?_ ?_
    · simp [run,start,mass,gross]
    · intro l q he
      exact add_le_add le_rfl (P.terminal hm (w.terminal h q he))
    · intro l q he
      obtain ⟨i,hi⟩ := a.exists_due he
      have v := q.valid h
      obtain ⟨hp,hp1,_⟩ := v.prob h hi.1
      refine ⟨(i,false)::l,(i,true)::l,(a.run l).credit i,.step q hi false,.step q hi true,
        a.decreases hi.1 false,a.decreases hi.1 true,hp.le,hp1.le,?_,?_⟩
      · exact (a.gross_average _ _ hi.1 (v.sub hi.1) (v.fresh i hi.1) hp.le hp1).ge
      · exact P.step (fun r hr => hm _ (w.initial.roots r hr)) (w.step l q i hi)
  obtain ⟨l,q,_,size⟩ := win
  exact ⟨(a.run l).out,q.out_subset h,(q.valid h).legal,size⟩

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Path.out_subset
#print axioms NTL157.Sweep.Params.Certificate.output
