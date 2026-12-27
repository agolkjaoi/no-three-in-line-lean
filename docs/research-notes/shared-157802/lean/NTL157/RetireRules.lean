import NTL157.RetireDefs
import NTL157.Blocks

/-!
# Part E. The retirement prefix invariant

Each new trial and its earlier witness avoid all used sites and all
heavy links to them, including links to the root. The link between
the two new sites also contains the root, hence it is light as well.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J) (v : J)

structure RetGood (n : ℕ) (U V : Finset J) : Prop where
  sub : U ∪ V ⊆ a.sites
  fresh : v ∉ U ∪ V
  disj : Disjoint U V
  card : (insert v (U ∪ V)).card ≤ 2*n+1
  light : ∀ x ∈ insert v (U ∪ V), ∀ y ∈ insert v (U ∪ V),
    x ≠ y → a.A (a.net.link x y) ≤ a.t

variable {a v} {T U V : Finset J} {x y i j : J} {n : ℕ}

private theorem outside (h : ∀ L ∈ a.banned T, x ∉ L) :
    x ∉ T ∧ ∀ y ∈ T, a.A (a.net.link x y) ≤ a.t := by
  constructor
  · intro hx
    exact h {x} (mem_biUnion.mpr ⟨x,hx,mem_insert_self _ _⟩) (mem_singleton_self _)
  · intro y hy
    have hne : x ≠ y := by
      intro he
      exact h {y} (mem_biUnion.mpr ⟨y,hy,mem_insert_self _ _⟩) (mem_singleton.mpr he)
    obtain ⟨hl,hxL,hyL⟩ := a.net.joins x y hne
    apply le_of_not_gt
    intro hg
    exact h _ (mem_biUnion.mpr ⟨y,hy,mem_insert_of_mem (mem_filter.mpr ⟨hl,hyL,hg⟩)⟩) hxL

private theorem light_add
    (hin : ∀ z ∈ T, a.A (a.net.link x z) ≤ a.t)
    (ht : ∀ u ∈ T, ∀ w ∈ T, u ≠ w → a.A (a.net.link u w) ≤ a.t) :
    ∀ u ∈ insert x T, ∀ w ∈ insert x T, u ≠ w → a.A (a.net.link u w) ≤ a.t := by
  intro u hu w hw hne
  rcases mem_insert.mp hu with rfl | hu0
  · exact hin _ ((mem_insert.mp hw).resolve_left hne.symm)
  rcases mem_insert.mp hw with rfl | hw
  · obtain ⟨hl,hx,huL⟩ := a.net.joins _ _ hne.symm
    rw [a.net.unique hl huL hx hne]
    exact hin _ hu0
  exact ht u hu0 w hw hne

theorem RetGood.move (g : a.RetGood v n U V)
    (o : (i,j) ∈ a.options v (insert v (U ∪ V))) :
    i ∉ U ∧ Disjoint ({j} : Finset J) V ∧
    a.RetGood v (n+1) (insert i U) ({j} ∪ V) := by
  obtain ⟨p,h⟩ := mem_filter.mp o
  obtain ⟨hi,hj,hji,hiv,hL⟩ := mem_retPairs.mp p
  have hne : i ≠ j := fun e => hji.ne (congrArg a.rank e.symm)
  have hnv : i ≠ v := fun e => hiv.ne (congrArg a.rank e)
  obtain ⟨fi,li⟩ := outside (a := a) (T := insert v (U ∪ V)) (x := i)
    (fun L hl => (h L hl).1)
  obtain ⟨fj,lj⟩ := outside (a := a) (T := insert v (U ∪ V)) (x := j)
    (fun L hl => (h L hl).2)
  have lij : a.A (a.net.link i j) ≤ a.t := by
    obtain ⟨hl,hiL,_⟩ := a.net.joins i v hnv
    rw [a.net.unique hl hiL hL hne]
    exact li v (mem_insert_self _ _)
  have pair : insert i U ∪ ({j} ∪ V) = insert i (insert j (U ∪ V)) := by
    ext z
    simp only [mem_insert,mem_union,mem_singleton]
    tauto
  have full : insert v (insert i U ∪ ({j} ∪ V)) = insert i (insert j (insert v (U ∪ V))) := by
    rw [pair,insert_comm v i,insert_comm v j]
  simp only [mem_insert,mem_union,not_or] at fi fj
  refine ⟨fi.2.1,disjoint_singleton_left.mpr fj.2.2,?_,?_,?_,?_,?_⟩
  · rw [pair]
    exact insert_subset hi (insert_subset hj g.sub)
  · rw [pair]
    simp only [mem_insert,not_or]
    exact ⟨Ne.symm fi.1,Ne.symm fj.1,g.fresh⟩
  · rw [disjoint_insert_left, disjoint_union_right]
    exact ⟨fun hm => (mem_union.mp hm).elim (fun he => hne (mem_singleton.mp he)) fi.2.2,
      disjoint_singleton_right.mpr fj.2.1,g.disj⟩
  · rw [full]
    have count := g.card
    apply (card_insert_le _ _).trans
    have hcard := card_insert_le j (insert v (U ∪ V))
    omega
  · rw [full]
    refine light_add ?_ (light_add lj g.light)
    intro z hz
    rcases mem_insert.mp hz with rfl | hz
    · exact lij
    · exact li _ hz

variable (a v)

def retRules : Rules J (J × J) where
  first := Prod.fst
  marks := fun z => {z.2}
  choices := fun U V => a.options v (insert v (U ∪ V))
  valid := a.RetGood v
  base := by
    constructor <;> simp
  move := by
    rintro n U V good ⟨i,j⟩ ho
    exact good.move ho

theorem ret_branch (f g : J → ℝ) (U V : Finset J) :
    (a.retRules v).branch f g U V =
      ∑ z ∈ a.options v (insert v (U ∪ V)), f z.1 * g z.2 := by
  simp [Rules.branch,retRules]

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.RetGood.move
#print axioms NTL157.Sweep.Params.ret_branch
