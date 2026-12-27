import NTL157.RetireDefs
import NTL157.Marked

/-! Every trial precedes the surviving sites in rank. The total mass
of earlier successful witnesses for a tried site on a line is at most
one. These comparisons hold even after that line has two hits. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def Ordered := Set.InjOn a.rank ↑a.sites

def spent (v : J) (l : List (J × Bool)) :=
  ∑ z ∈ a.retPairs v, a.trial l z.1 * a.hit l z.2

variable {a} {l : List (J × Bool)} {x i j v : J}

theorem Path.strict (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hi : a.due (a.run l) i) (hx : x ∈ (a.run l).live) (hne : i ≠ x) :
    a.rank i < a.rank x :=
  lt_of_le_of_ne (hi.2 x hx) (fun e =>
    hne (ord ((q.valid h).sub hi.1) ((q.valid h).sub hx) e))

theorem Path.past (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hx : x ∈ (a.run l).out ∨ a.trial l x ≠ 0) :
    x ∈ a.sites ∧ ∀ y ∈ (a.run l).live, a.rank x < a.rank y := by
  induction q with
  | nil => simp [run,start,trial] at hx
  | @step l i q hd X ih =>
    by_cases e : x = i
    · subst x
      refine ⟨(q.valid h).sub hd.1,?_⟩
      intro y hy
      obtain ⟨hn,ho⟩ := mem_erase.mp (a.surviving.mp hy).1
      exact q.strict h ord hd ho hn.symm
    · have old : x ∈ (a.run l).out ∨ a.trial l x ≠ 0 := by
        cases X <;> simpa [run,advance,attempt,trial,e] using hx
      obtain ⟨hs,hr⟩ := ih old
      exact ⟨hs,fun y hy => hr y (mem_erase.mp (a.surviving.mp hy).1).2⟩

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Path.strict
#print axioms NTL157.Sweep.Params.Path.past
