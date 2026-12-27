import NTL157.SweepValid

/-! E2 on every history of the actual process. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

structure Accounts (s : State J) : Prop where
  line : ∀ L ∈ a.net.lines, LineLedger (a.heavy L) (s.hits L) (s.F L) (s.S L)
    (s.P L) a.ε a.t (a.A L)
  pair : ∀ x y, s.Q x y ≤ 3*a.t

variable {a} {s : State J} {i : J}

theorem Fit.accounts (h : a.Fit) : a.Accounts a.start := by
  refine ⟨?_, fun _ _ => show (0:ℝ) ≤ 3*a.t by linarith only [h.pos]⟩
  intro L hl
  have hh : a.start.hits L = 0 := by simp [State.hits, start]
  rw [hh]
  exact LineLedger.init (h.line hl)

theorem Accounts.step (u : a.Accounts s) (h : a.Fit) (v : a.Valid s)
    (hi : i ∈ s.live) (X : Bool) : a.Accounts (a.advance s i X) := by
  obtain ⟨hp,hp1,ht⟩ := v.prob h hi
  constructor
  · intro L hl
    by_cases him : i ∈ L
    · rw [a.hits_on (v.fresh i hi) him]
      have hb := (v.quiet _ hi).2.2.1 L hl him
      simp only [advance,attempt,if_pos him,update,c]
      exact (u.line L hl).step (h.line hl) (v.free L hl i hi him) hb hp.le hp1 ht X
    · rw [a.hits_off him]
      simp only [advance,attempt,if_neg him]
      exact u.line _ hl
  · intro x y
    simp only [advance,attempt]
    split
    · rename_i ht'
      have hx := (mem_erase.mp ht'.2.1).2
      have hq := ((v.quiet _ hx).2.2.2 y).1
      linarith only [hq,ht,h.pos]
    · exact u.pair x y

theorem Path.accounts (h : a.Fit) {l} (q : a.Path l) : a.Accounts (a.run l) := by
  induction q with
  | nil => exact h.accounts
  | step q hd X ih => exact ih.step h (q.valid h) hd.1 X

theorem Path.limits (h : a.Fit) {l} (q : a.Path l) :
    (∀ x y, (a.run l).Q x y ≤ 3*a.t) ∧
    ∀ L ∈ a.net.lines, (a.run l).P L ≤ 2*(4/a.ε) ∧
      (a.A L ≤ a.t → (a.run l).P L ≤ 5*(4/a.ε)*a.t) := by
  have u := q.accounts h
  exact ⟨u.pair,fun L hl =>
    ⟨(u.line _ hl).total (h.line hl),(u.line _ hl).short (h.line hl)⟩⟩

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Accounts.step
#print axioms NTL157.Sweep.Params.Path.accounts
#print axioms NTL157.Sweep.Params.Path.limits
