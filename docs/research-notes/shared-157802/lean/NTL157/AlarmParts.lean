import NTL157.SweepBoard

/-! Add independent families of penalty records and their rates.
The events can overlap. Covering any one event per skipped root suffices. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep
open Finset
open scoped Classical

variable {J R T : Type} [DecidableEq J]
abbrev Records (J R : Type) := Penalties (Params.History J) J R

def merge (P : Records J R) (Q : Records J T) : Records J (R ⊕ T) where
  records := P.records.disjSum Q.records
  v := Sum.elim P.v Q.v
  tree := Sum.elim P.tree Q.tree

namespace Params

structure Part (a : Params J) (P : Records J R)
    (rate : J → ℝ) (event : State J → J → Prop) : Prop where
  roots : ∀ i ∈ P.records, P.v i ∈ a.sites
  lists : ∀ i ∈ P.records, (P.tree i).Initial []
  budget : ∀ x ∈ a.sites, (∑ i ∈ P.records,
    if P.v i = x then (P.tree i).rate else 0) ≤ rate x
  step : ∀ l, a.Path l → ∀ i, a.due (a.run l) i →
    P.Step l ((i,false)::l) ((i,true)::l) ((a.run l).credit i)
  nonneg : ∀ l, a.Path l → (a.run l).live.card = 0 →
    ∀ r ∈ P.records, (P.tree r).Nonnegative l
  cover : ∀ l, a.Path l → (a.run l).live.card = 0 →
    ∀ x ∈ a.sites, 0 < (a.run l).credit x → event (a.run l) x →
      ∃ r ∈ P.records, P.v r = x ∧ (P.tree r).Covers l (a.m x) ((a.run l).credit x)

variable {a : Params J} {P : Records J R} {Q : Records J T}
    {rate r' : J → ℝ} {E E' : State J → J → Prop}

theorem Part.add (p : a.Part P rate E) (q : a.Part Q r' E') :
    a.Part (merge P Q) (fun x => rate x + r' x) (fun s x => E s x ∨ E' s x) := by
  constructor
  · rintro (i|j) h
    · exact p.roots _ (inl_mem_disjSum.mp h)
    · exact q.roots _ (inr_mem_disjSum.mp h)
  · rintro (i|j) h
    · exact p.lists _ (inl_mem_disjSum.mp h)
    · exact q.lists _ (inr_mem_disjSum.mp h)
  · intro x hx
    simp only [merge,sum_disjSum,Sum.elim_inl,Sum.elim_inr]
    exact add_le_add (p.budget x hx) (q.budget x hx)
  · intro l hl i hd
    rintro (j|j) h
    · exact p.step l hl i hd _ (inl_mem_disjSum.mp h)
    · exact q.step l hl i hd _ (inr_mem_disjSum.mp h)
  · intro l hl he
    rintro (j|j) h
    · exact p.nonneg l hl he _ (inl_mem_disjSum.mp h)
    · exact q.nonneg l hl he _ (inr_mem_disjSum.mp h)
  · intro l hl he x hx hp h
    rcases h with h|h
    · obtain ⟨r,hr,hv,hc⟩ := p.cover l hl he x hx hp h
      exact ⟨.inl r,inl_mem_disjSum.mpr hr,hv,hc⟩
    · obtain ⟨r,hr,hv,hc⟩ := q.cover l hl he x hx hp h
      exact ⟨.inr r,inr_mem_disjSum.mpr hr,hv,hc⟩

theorem Part.finish (p : a.Part P rate E) {loss : ℝ}
    (cost : ∀ x ∈ a.sites, rate x ≤ loss) (ev : ∀ s x, a.fired s x → E s x) :
    a.Certificate loss P := by
  refine ⟨⟨p.roots,p.lists,?_⟩,p.step,p.nonneg,
    fun l q he x hx hp h => p.cover l q he x hx hp (ev _ _ h)⟩
  intro x hx
  rw [sum_filter]
  apply le_trans _ (cost x hx)
  apply le_trans _ (p.budget x hx)
  exact sum_le_sum fun i _ => by by_cases hh : P.v i = x <;> simp [hh]

def lineEvent (a : Params J) (s : State J) (x : J) :=
  ∃ L ∈ a.net.lines, x ∈ L ∧ a.bar L < s.S L

def otherEvent (a : Params J) (s : State J) (x : J) :=
  a.b ≤ s.credit x ∨ ∃ y, 2*a.t < s.Q x y ∨ 2*a.t < s.Q y x

theorem Part.finish_two (p : a.Part P rate a.lineEvent)
    (q : a.Part Q r' a.otherEvent) {loss : ℝ}
    (cost : ∀ x ∈ a.sites, rate x + r' x ≤ loss) :
    a.Certificate loss (merge P Q) := by
  apply (p.add q).finish cost
  intro s x h
  unfold fired at h
  unfold lineEvent otherEvent
  rcases h with hb|hl|hq
  · exact .inr (.inl hb)
  · exact .inl hl
  · exact .inr (.inr hq)

end Params
end NTL157.Sweep

#print axioms NTL157.Sweep.Params.Part.add
#print axioms NTL157.Sweep.Params.Part.finish
#print axioms NTL157.Sweep.Params.Part.finish_two
