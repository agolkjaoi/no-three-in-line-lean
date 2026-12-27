import NTL157.PairDefs

/-!
# Part E. A charged trial has a witness on each side

A positive coefficient on an undesignated line requires a previous
success on that line. Its mark is one and its rank strictly precedes
the trial. Designation can only remove the need for that witness.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] {a : Params J} {l : List (J × Bool)} {i : J}

theorem Path.Q_symm (q : a.Path l) (v w : J) :
    (a.run l).Q v w = (a.run l).Q w v := by
  induction q with
  | nil => rfl
  | @step l i q hd X ih =>
    have sym : a.charge (a.run l) i v w ↔ a.charge (a.run l) i w v := by
      rw [charge,charge,a.Net_swap v w,ne_comm (a := v) (b := w)]
      tauto
    simp only [run,advance,attempt,sym,ih]

theorem Path.pair_support (q : a.Path l) (h : a.Fit) {v w : J}
    (pos : 0 < (a.run l).Q v w) : v ∈ a.sites ∧ w ∈ a.sites ∧ v ≠ w := by
  induction q with
  | nil => exact (lt_irrefl (0:ℝ) pos).elim
  | @step l i q hd X ih =>
    by_cases hc : a.charge (a.run l) i v w
    · have u := q.valid h
      exact ⟨u.sub (mem_erase.mp hc.2.1).2,u.sub (mem_erase.mp hc.2.2.1).2,hc.1⟩
    exact ih (by simpa only [run,advance,attempt,if_neg hc] using pos)

theorem witness_hit_nn (a : Params J) (v : J) (T : Finset J) (i : J) (l : List (J × Bool)) :
    0 ≤ a.witnessMass v T i (a.hit l) := by
  unfold witnessMass
  split
  · exact zero_le_one
  · exact sum_nonneg fun j _ => a.hit_nn l j

theorem Path.witness_hit_mono (q : a.Path l) (h : a.Fit)
    (hd : a.due (a.run l) i) (X : Bool) (v : J) (T : Finset J) (x : J) :
    a.witnessMass v T x (a.hit l) ≤ a.witnessMass v T x (a.hit ((i,X)::l)) := by
  unfold witnessMass
  split
  · exact le_rfl
  · exact sum_le_sum fun j _ => q.hit_mono h hd X j

theorem Path.witness_seen (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hd : a.due (a.run l) i) {v : J}
    (hc : 0 < a.c (a.run l) (a.net.link i v)) (T : Finset J) :
    1 ≤ a.witnessMass v T i (a.hit l) := by
  unfold witnessMass
  split
  · exact le_rfl
  rename_i hu
  have he : a.heavy (a.net.link i v) = false :=
    decide_eq_false (fun hg => hu (.inl hg))
  have hh : 0 < (a.run l).hits (a.net.link i v) := by
    by_contra hn
    simp [c,coeff,he,hn] at hc
  obtain ⟨j,hj⟩ := card_pos.mp hh
  obtain ⟨hjout,hjL⟩ := mem_inter.mp hj
  obtain ⟨hjs,hjr⟩ := q.past h ord (.inl hjout)
  have mem : j ∈ a.retEarly v i := mem_filter.mpr ⟨hjs,hjr _ hd.1,hjL⟩
  have hj1 : a.hit l j = 1 := if_pos hjout
  exact hj1.ge.trans (single_le_sum (f := a.hit l) (fun x _ => a.hit_nn l x) mem)

theorem Path.charge_domain (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hd : a.due (a.run l) i) {v w : J} (hc : a.charge (a.run l) i v w) :
    i ∈ a.pairDomain v w := by
  obtain ⟨_,hv,hw,off,_⟩ := hc
  obtain ⟨hne,hv⟩ := mem_erase.mp hv
  obtain ⟨hne',hw⟩ := mem_erase.mp hw
  exact mem_pairDomain.mpr ⟨(q.valid h).sub hd.1,q.strict h ord hd hv hne.symm,
    q.strict h ord hd hw hne'.symm,off⟩

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Path.Q_symm
#print axioms NTL157.Sweep.Params.Path.pair_support
#print axioms NTL157.Sweep.Params.witness_hit_nn
#print axioms NTL157.Sweep.Params.Path.witness_hit_mono
#print axioms NTL157.Sweep.Params.Path.witness_seen
#print axioms NTL157.Sweep.Params.Path.charge_domain
