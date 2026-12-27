import NTL157.SweepState
import NTL157.LineBounds

/-! The safety invariant for the live queue and its credit. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

structure Fit : Prop where
  eps : 0 < a.ε
  eps1 : a.ε ≤ 1
  pos : 0 < a.t
  small : a.t ≤ a.ε/16
  scale : 2*a.b ≤ a.t
  bound : ∀ j ∈ a.sites, 0 < a.m j ∧ a.m j < a.b
  inc : ∀ L ∈ a.net.lines, 0 ≤ a.A L ∧ a.A L ≤ 2-a.ε

structure Valid (s : State J) : Prop where
  sub : s.live ⊆ a.sites
  fresh : ∀ i ∈ s.live, i ∉ s.out
  credit : ∀ j ∈ a.sites, 0 ≤ s.credit j
  quiet : ∀ i ∈ s.live, a.quiet s i
  legal : ∀ L ∈ a.net.lines, s.hits L ≤ 2
  free : ∀ L ∈ a.net.lines, ∀ i ∈ s.live, i ∈ L → s.hits L ≤ 1

variable {a} {s : State J} {i x : J}

omit [DecidableEq J] in
theorem Fit.half (h : a.Fit) : a.b ≤ 1/2 := by
  linarith only [h.scale,h.small,h.eps1]

omit [DecidableEq J] in
theorem Fit.line (h : a.Fit) {L : Finset J} (hl : L ∈ a.net.lines) :
    LineParams (a.heavy L) a.ε a.t (a.A L) :=
  LineParams.of_mass h.eps h.eps1 h.pos.le h.small (h.inc _ hl).1 (h.inc _ hl).2

theorem Fit.init (h : a.Fit) : a.Valid a.start := by
  refine ⟨Subset.rfl,fun _ _ => notMem_empty _,fun j hj => (h.bound j hj).1.le,?_,?_,?_⟩
  · intro i hi
    refine ⟨(h.bound i hi).1,(h.bound i hi).2,?_,?_⟩
    · intro L hl _
      exact add_nonneg (mul_nonneg (by linarith only [h.eps]) (h.inc L hl).1)
        (mul_nonneg (by norm_num) h.pos.le)
    · intro y
      have ht : 0 ≤ 2*a.t := by linarith only [h.pos]
      exact ⟨ht,ht⟩
  · simp [start,State.hits]
  · simp [start,State.hits]

namespace Valid
variable (v : a.Valid s)

include v

theorem prob (h : a.Fit) (hi : i ∈ s.live) :
    0 < s.credit i ∧ s.credit i < 1 ∧ 2*s.credit i ≤ a.t := by
  have hi' := v.quiet _ hi
  exact ⟨hi'.1, by linarith only [hi'.2.1,h.half], by linarith only [hi'.2.1,h.scale]⟩

theorem update_nn (h : a.Fit) (hi : i ∈ s.live) (X : Bool) (hx : x ∈ a.sites) :
    0 ≤ (a.advance s i X).credit x := by
  obtain ⟨hp,hp1,_⟩ := v.prob h hi
  change 0 ≤ a.newCredit s i X x
  unfold newCredit
  split
  · exact le_rfl
  split
  · exact mul_nonneg (v.credit _ hx) (Score.factor_nonneg hp.le hp1
      (coeff_bounds _ _).2 (by split <;> norm_num) (by split <;> norm_num))
  · exact v.credit _ hx

/- The second success on a line cannot leave a live site on it. -/
omit v in
theorem kills (i : J) {L : Finset J} (hl : L ∈ a.net.lines)
    (hiL : i ∈ L) (hxL : x ∈ L) (hx : x ∈ (a.advance s i true).live) :
    s.hits L = 0 := by
  have hm := (a.surviving.mp hx)
  obtain ⟨hne,hx'⟩ := mem_erase.mp hm.1
  have he := a.net.unique hl hiL hxL hne.symm
  have hp : 0 < a.newCredit s i true x := hm.2.1
  by_contra hn
  have hc : a.c s L = 1 := if_pos (Nat.pos_of_ne_zero hn)
  simp [newCredit,hne,hx',he,update,hc,Score.factor] at hp

theorem step (h : a.Fit) (hi : i ∈ s.live) (X : Bool) :
    a.Valid (a.advance s i X) := by
  have sub (j) (hj : j ∈ (a.advance s i X).live) := mem_erase.mp (a.surviving.mp hj).1
  refine ⟨fun j hj => v.sub (sub _ hj).2,?_,fun _ hx => v.update_nn h hi X hx,
    fun _ hx => (a.surviving.mp hx).2,?_,?_⟩
  · intro j hj
    have hf := v.fresh _ (sub j hj).2
    cases X <;> simp [advance,attempt,hf,(sub j hj).1]
  · intro L hl
    by_cases him : i ∈ L
    · rw [a.hits_on (v.fresh _ hi) him]
      have hb := v.free L hl i hi him
      split <;> omega
    · rw [a.hits_off him]
      exact v.legal L hl
  · intro L hl j hj hjL
    have hf := v.free L hl j (sub _ hj).2 hjL
    by_cases him : i ∈ L
    · rw [a.hits_on (v.fresh _ hi) him]
      cases X
      · exact hf
      · rw [kills i hl him hjL hj]
        exact le_rfl
    · rw [a.hits_off him]
      exact hf

end Valid

theorem Path.valid (h : a.Fit) {l} (q : a.Path l) : a.Valid (a.run l) := by
  induction q with
  | nil => exact h.init
  | step _ hd X ih => exact ih.step h hd.1 X

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Fit.init
#print axioms NTL157.Sweep.Params.Valid.kills
#print axioms NTL157.Sweep.Params.Valid.step
#print axioms NTL157.Sweep.Params.Path.valid
