import NTL157.SweepAccounts

/-!
# Part E. Two types of witness

An unmarked site contributes its pre-trial credit, independently of the
outcome. A marked site contributes the indicator of success. A site
removed before trial contributes zero to both totals.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def trial : List (J × Bool) → J → ℝ
  | [], _ => 0
  | (i,_)::l, x => if x = i then (a.run l).credit i else trial l x

def hit (l : List (J × Bool)) (x : J) : ℝ := if x ∈ (a.run l).out then 1 else 0

theorem trial_step (l : List (J × Bool)) (i x : J) (X : Bool) :
    a.trial ((i,X)::l) x = if x = i then (a.run l).credit i else a.trial l x := by
  rw [trial]

theorem hit_nn (l : List (J × Bool)) (x : J) : 0 ≤ a.hit l x := by
  unfold hit
  split <;> norm_num

theorem hit_le_one (l : List (J × Bool)) (x : J) : a.hit l x ≤ 1 := by
  unfold hit
  split <;> norm_num

theorem hit_line (l : List (J × Bool)) (L : Finset J) :
    ∑ x ∈ L, a.hit l x = ((a.run l).hits L : ℝ) := by
  unfold hit State.hits
  rw [← sum_filter, sum_const, nsmul_eq_mul, mul_one, inter_comm]
  congr 2

variable {a} {l : List (J × Bool)} {x i : J}

theorem trial_live (hx : x ∈ (a.run l).live) : a.trial l x = 0 := by
  induction l with
  | nil => rfl
  | cons t l ih =>
    obtain ⟨i,X⟩ := t
    rw [run] at hx
    obtain ⟨hne,hx'⟩ := mem_erase.mp (a.surviving.mp hx).1
    rw [trial,if_neg hne,ih hx']

theorem hit_other (hne : x ≠ i) (X : Bool) :
    a.hit ((i,X)::l) x = a.hit l x := by
  cases X <;> simp [hit,run,advance,attempt,hne]

namespace Path

theorem trial_line (q : a.Path l) (L : Finset J) :
    ∑ x ∈ L, a.trial l x = (a.run l).P L := by
  induction q with
  | nil => simp [trial,run,start]
  | @step l i q hd X ih =>
    have eq (x : J) : a.trial ((i,X)::l) x = a.trial l x +
        if x = i then (a.run l).credit i else 0 := by
      rw [trial]
      split
      · subst x
        rw [trial_live hd.1,zero_add]
      · exact (add_zero _).symm
    simp_rw [eq]
    rw [sum_add_distrib,ih]
    by_cases hb : i ∈ L <;> simp [run,advance,attempt,hb]

theorem trial_nn (q : a.Path l) (h : a.Fit) (x : J) : 0 ≤ a.trial l x := by
  induction q with
  | nil => exact le_rfl
  | step q hd X ih =>
    rw [trial]
    split
    · exact ((q.valid h).prob h hd.1).1.le
    · exact ih

theorem trial_lt (q : a.Path l) (h : a.Fit) (hx : x ∈ a.sites) :
    a.trial l x < a.b := by
  induction q with
  | nil => exact (h.bound _ hx).1.trans (h.bound _ hx).2
  | step q hd X ih =>
    rw [trial]
    split
    · exact ((q.valid h).quiet _ hd.1).2.1
    · exact ih

theorem trial_mono (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i) (X : Bool) (x : J) :
    a.trial l x ≤ a.trial ((i,X)::l) x := by
  rw [trial_step]
  split
  · subst x
    rw [trial_live hd.1]
    exact ((q.valid h).prob h hd.1).1.le
  · exact le_rfl

theorem hit_step (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i) (X : Bool) (x : J) :
    a.hit ((i,X)::l) x = if x = i then (if X then 1 else 0) else a.hit l x := by
  by_cases e : x = i
  · subst x
    have hi := (q.valid h).fresh _ hd.1
    cases X <;> simp [hit,run,advance,attempt,hi]
  · rw [if_neg e, hit_other e]

theorem hit_mono (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i) (X : Bool) (x : J) :
    a.hit l x ≤ a.hit ((i,X)::l) x := by
  rw [q.hit_step h hd]
  by_cases e : x = i
  · subst x
    have hi := (q.valid h).fresh _ hd.1
    cases X <;> simp [hit,hi]
  · rw [if_neg e]

end Path
end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.trial_live
#print axioms NTL157.Sweep.Params.hit_nn
#print axioms NTL157.Sweep.Params.hit_le_one
#print axioms NTL157.Sweep.Params.hit_line
#print axioms NTL157.Sweep.Params.Path.trial_line
#print axioms NTL157.Sweep.Params.Path.trial_nn
#print axioms NTL157.Sweep.Params.Path.trial_lt
#print axioms NTL157.Sweep.Params.Path.trial_mono
#print axioms NTL157.Sweep.Params.Path.hit_step
#print axioms NTL157.Sweep.Params.Path.hit_mono
