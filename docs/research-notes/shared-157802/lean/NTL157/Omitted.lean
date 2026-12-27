import NTL157.SweepAccounts

/-!
# Part E. A witness omitting its own line

Each site contributes its pre-trial credit divided by the current
line product if tried, and zero if frozen without trial. A live witness
uses the current ratio until it is tried or disabled. A surviving site
on the trial line receives the same multiplier in both numerator and
denominator. Positivity of its updated line product allows cancellation.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

/-- The value is recorded once on the site's own trial. -/
def omitted (L : Finset J) : List (J × Bool) → J → ℝ
  | [], _ => 0
  | (i,_)::l, x => if x = i then (a.run l).credit i / (a.run l).F L else omitted L l x

def atom (L : Finset J) (l : List (J × Bool)) (x : J) :=
  if x ∈ (a.run l).live then (a.run l).credit x / (a.run l).F L else a.omitted L l x

variable {a} {l : List (J × Bool)} {L : Finset J} {x i : J}

theorem omitted_live (L : Finset J) (hx : x ∈ (a.run l).live) :
    a.omitted L l x = 0 := by
  induction l with
  | nil => rfl
  | cons t l ih =>
    obtain ⟨i,X⟩ := t
    rw [run] at hx
    obtain ⟨hne,hx'⟩ := mem_erase.mp (a.surviving.mp hx).1
    rw [omitted,if_neg hne,ih hx']

theorem atom_nil (a : Params J) (L : Finset J) (hx : x ∈ a.sites) :
    a.atom L [] x = a.m x := by
  simp [atom,run,start,hx]

theorem atom_end (L : Finset J) (he : (a.run l).live = ∅) (x : J) :
    a.atom L l x = a.omitted L l x := by simp [atom,he]

namespace Path

/-- Summation commutes with the update because live sites have never
contributed. No line capacity or positivity is needed for this identity. -/
theorem omitted_sum (q : a.Path l) (L : Finset J) :
    ∑ x ∈ L, a.omitted L l x = (a.run l).S L := by
  induction q with
  | nil => simp [omitted,run,start]
  | @step l i _ hd X ih =>
    have eq (x : J) : a.omitted L ((i,X)::l) x = a.omitted L l x +
        if x = i then (a.run l).credit i / (a.run l).F L else 0 := by
      by_cases hi : x = i
      · subst x
        rw [omitted,if_pos rfl,if_pos rfl,omitted_live L hd.1,zero_add]
      · rw [omitted,if_neg hi,if_neg hi,add_zero]
    simp_rw [eq]
    rw [sum_add_distrib,ih]
    by_cases h : i ∈ L <;> simp [run,advance,attempt,h]

theorem line_positive (q : a.Path l) (h : a.Fit) (hl : L ∈ a.net.lines)
    (hx : x ∈ L) (live : x ∈ (a.run l).live) : 0 < (a.run l).F L := by
  have hh := (q.valid h).free L hl x live hx
  have lb := (((q.accounts h).line L hl).bounds (h.line hl) hh).1
  linarith only [lb]

theorem omitted_cases (q : a.Path l) (h : a.Fit) (hl : L ∈ a.net.lines) (hx : x ∈ L) :
    0 ≤ a.omitted L l x ∧ (a.omitted L l x = 0 ∨ a.omitted L l x < 2*a.b) := by
  induction q with
  | nil => exact ⟨le_rfl,Or.inl rfl⟩
  | @step l i q hd X ih =>
    rw [omitted]
    split
    · rename_i he
      subst x
      have v := q.valid h
      have hh := v.free L hl i hd.1 hx
      have hp := v.quiet i hd.1
      have he' := ((q.accounts h).line L hl).increment (h.line hl) hh hp.1.le
      exact ⟨he'.1,Or.inr (he'.2.1.trans_lt (by linarith only [hp.2.1]))⟩
    · exact ih

theorem omitted_bounds (q : a.Path l) (h : a.Fit) (hl : L ∈ a.net.lines) (hb : 0 ≤ a.b) :
    ∀ x ∈ L, 0 ≤ a.omitted L l x ∧ a.omitted L l x ≤ 2*a.b := by
  intro x hx
  obtain ⟨hn,hx'⟩ := q.omitted_cases h hl hx
  refine ⟨hn,?_⟩
  rcases hx' with he|he
  · linarith only [he,hb]
  · exact he.le

theorem atom_nonneg (q : a.Path l) (h : a.Fit) (hl : L ∈ a.net.lines) (hx : x ∈ L) :
    0 ≤ a.atom L l x := by
  unfold atom
  split
  · rename_i live
    exact div_nonneg ((q.valid h).quiet x live).1.le (q.line_positive h hl hx live).le
  · exact (q.omitted_cases h hl hx).1

/-- On a surviving witness, the new ratio omits its own line exactly. -/
theorem atom_survives (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i)
    (hl : L ∈ a.net.lines) (hx : x ∈ L) (X : Bool)
    (live : x ∈ (a.advance (a.run l) i X).live) :
    a.atom L ((i,X)::l) x = a.atom L l x *
      (if x ∈ (a.run l).live.erase i ∧ 0 < a.c (a.run l) (a.net.link i x) ∧
        a.net.link i x ≠ L then a.update (a.run l) i X (a.net.link i x) else 1) := by
  have hkeep := (a.surviving.mp live).1
  obtain ⟨hne,hx'⟩ := mem_erase.mp hkeep
  have cr : (a.advance (a.run l) i X).credit x =
      (a.run l).credit x * a.update (a.run l) i X (a.net.link i x) := by
    change a.newCredit _ i X x = _
    rw [newCredit,if_neg hne,if_pos hx']
  unfold atom
  rw [run, if_pos live, if_pos hx', cr]
  by_cases hi : i ∈ L
  · have he := a.net.unique hl hi hx hne.symm
    have hf : (a.advance (a.run l) i X).F L =
        (a.run l).F L * a.update (a.run l) i X L := if_pos hi
    have hn : a.update (a.run l) i X L ≠ 0 := by
      have ht : 0 < (a.advance (a.run l) i X).F L :=
        (q.step hd X).line_positive h hl hx (show x ∈ (a.run ((i,X)::l)).live from live)
      intro hz
      rw [hf,hz,mul_zero] at ht
      exact (lt_irrefl _ ht)
    rw [if_neg (fun hp => hp.2.2 he),mul_one,hf,he,mul_div_mul_right _ _ hn]
  · have he : a.net.link i x ≠ L := by
      intro eq
      exact hi (eq ▸ (a.net.joins i x hne.symm).2.1)
    have hf : (a.advance (a.run l) i X).F L = (a.run l).F L := if_neg hi
    rw [hf]
    by_cases hc : 0 < a.c (a.run l) (a.net.link i x)
    · rw [if_pos ⟨hkeep,hc,he⟩]
      ring
    · have h0 : a.c (a.run l) (a.net.link i x) = 0 :=
        le_antisymm (le_of_not_gt hc) (coeff_bounds _ _).1
      rw [if_neg (fun hp => hc hp.2.1)]
      simp [update,h0,Score.factor]

/-- At the trial site the atom is recorded unchanged. A freeze at a
different site sets that site's live witness to zero. -/
theorem atom_step (q : a.Path l) (h : a.Fit) (hd : a.due (a.run l) i)
    (hl : L ∈ a.net.lines) (hx : x ∈ L) (X : Bool) :
    a.atom L ((i,X)::l) x ≤ a.atom L l x *
      (if x ∈ (a.run l).live.erase i ∧ 0 < a.c (a.run l) (a.net.link i x) ∧
        a.net.link i x ≠ L then a.update (a.run l) i X (a.net.link i x) else 1) := by
  by_cases live : x ∈ (a.advance (a.run l) i X).live
  · exact (q.atom_survives h hd hl hx X live).le
  rw [atom,run,if_neg live,omitted]
  by_cases he : x = i
  · subst x
    simp [atom,hd.1]
  rw [if_neg he]
  by_cases old : x ∈ (a.run l).live
  · rw [omitted_live L old]
    refine mul_nonneg (q.atom_nonneg h hl hx) ?_
    split
    · obtain ⟨hp,hp1,_⟩ := (q.valid h).prob h hd.1
      exact Score.factor_nonneg hp.le hp1 (coeff_bounds _ _).2
        (by split <;> norm_num) (by split <;> norm_num)
    · exact zero_le_one
  · simp [atom,old]

end Path
end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.omitted_live
#print axioms NTL157.Sweep.Params.atom_nil
#print axioms NTL157.Sweep.Params.atom_end
#print axioms NTL157.Sweep.Params.Path.omitted_sum
#print axioms NTL157.Sweep.Params.Path.omitted_bounds
#print axioms NTL157.Sweep.Params.Path.atom_nonneg

#print axioms NTL157.Sweep.Params.Path.atom_survives
#print axioms NTL157.Sweep.Params.Path.atom_step
