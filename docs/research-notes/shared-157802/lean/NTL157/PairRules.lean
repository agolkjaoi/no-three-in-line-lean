import NTL157.PairDefs
import NTL157.Blocks
import Mathlib.Data.Finset.Option
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-!
# Part E. Witness blocks at a pair of centers

A block records a trial i and one optional mark at each center. Both
marks, when present, precede i and lie on distinct lines through i.
Thus the two choices are independent in the finite sum of products.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J) (v w : J)

abbrev PairBlock (J : Type) := Σ _ : J, Option J × Option J

def pairChoices (U V : Finset J) : Finset (PairBlock J) :=
  (a.pairDomain v w \ (U ∪ V)).sigma fun i =>
    a.pick v (U ∪ V) i ×ˢ a.pick w (U ∪ V) i

structure PairGood (n : ℕ) (U V : Finset J) : Prop where
  sub : U ∪ V ⊆ a.sites
  fresh : v ∉ U ∪ V
  other : w ∉ U ∪ V
  disj : Disjoint U V
  card : (U ∪ V).card ≤ 3*n

variable {a v w} {T U V : Finset J} {i j : J} {n : ℕ} {b c : Option J}

private theorem mark_info (hb : b ∈ a.pick v T i) (hj : j ∈ b.toFinset) :
    j ∈ a.sites ∧ a.rank j < a.rank i ∧ j ∈ a.net.link i v ∧ j ∉ T := by
  unfold pick at hb
  split at hb
  · have he : b = none := mem_singleton.mp hb
    simp [he] at hj
  · rename_i hn
    obtain ⟨x,hx,rfl⟩ := mem_image.mp hb
    have he : j = x := by simpa only [Option.toFinset_some,mem_singleton] using hj
    subst j
    obtain ⟨hs,hr,hl⟩ := mem_filter.mp hx
    exact ⟨hs,hr,hl,fun h => hn (.inr ⟨x,h,hl⟩)⟩

/-- The two marks cannot coincide, since a common mark would place
both centers on the line through it and the off-line trial. -/
theorem pair_marks_disjoint (hne : v ≠ w) (hi : i ∈ a.pairDomain v w)
    (hb : b ∈ a.pick v T i) (hc : c ∈ a.pick w T i) :
    Disjoint b.toFinset c.toFinset := by
  obtain ⟨_,hiv,hiw,hoff⟩ := mem_pairDomain.mp hi
  apply disjoint_left.mpr
  intro x hx hy
  obtain ⟨_,hr,hxv,_⟩ := mark_info hb hx
  have hxw := (mark_info hc hy).2.2.1
  have hix : i ≠ x := fun e => hr.ne (congrArg a.rank e.symm)
  obtain ⟨hv,hiL,hvL⟩ := a.net.joins i v (fun e => hiv.ne (congrArg a.rank e))
  obtain ⟨hw,hiM,hwM⟩ := a.net.joins i w (fun e => hiw.ne (congrArg a.rank e))
  have same : a.net.link i v = a.net.link i w :=
    (a.net.unique hv hiL hxv hix).symm.trans (a.net.unique hw hiM hxw hix)
  rw [← same] at hwM
  apply hoff
  rw [a.net.unique hv hvL hwM hne]
  exact hiL

omit [DecidableEq J] in
private theorem mark_card (z : Option J) : z.toFinset.card ≤ 1 := by
  cases z <;> simp

theorem PairGood.move (g : a.PairGood v w n U V) (hne : v ≠ w)
    (hi : i ∈ a.pairDomain v w \ (U ∪ V))
    (hb : b ∈ a.pick v (U ∪ V) i) (hc : c ∈ a.pick w (U ∪ V) i) :
    i ∉ U ∧ Disjoint (b.toFinset ∪ c.toFinset) V ∧
    a.PairGood v w (n+1) (insert i U) ((b.toFinset ∪ c.toFinset) ∪ V) := by
  obtain ⟨hp,hf⟩ := mem_sdiff.mp hi
  obtain ⟨hs,hiv,hiw,_⟩ := mem_pairDomain.mp hp
  let B := b.toFinset ∪ c.toFinset
  have mark (x) (h : x ∈ B) : x ∈ a.sites ∧ a.rank x < a.rank i ∧ x ∉ U ∪ V := by
    rcases mem_union.mp h with h|h
    · obtain ⟨hs',hr,_,hn⟩ := mark_info hb h
      exact ⟨hs',hr,hn⟩
    · obtain ⟨hs',hr,_,hn⟩ := mark_info hc h
      exact ⟨hs',hr,hn⟩
  have fresh (x) (hr : a.rank i < a.rank x) (hx : x ∉ U ∪ V) :
      x ∉ insert i U ∪ (B ∪ V) := by
    simp only [mem_union,mem_insert,not_or] at hx ⊢
    exact ⟨⟨fun e => hr.ne (congrArg a.rank e.symm),hx.1⟩,
      (fun h => (not_lt_of_ge hr.le) (mark x h).2.1),hx.2⟩
  have new : insert i U ∪ (B ∪ V) = insert i (B ∪ (U ∪ V)) := by
    ext x
    simp only [mem_insert,mem_union]
    tauto
  refine ⟨fun h => hf (mem_union_left _ h),
    disjoint_left.mpr (fun ⦃x⦄ hx hy => (mark _ hx).2.2 (mem_union_right _ hy)),
    ?_,fresh _ hiv g.fresh,fresh _ hiw g.other,?_,?_⟩
  · rw [new]
    exact insert_subset hs (union_subset (fun x h => (mark x h).1) g.sub)
  · rw [disjoint_insert_left,disjoint_union_right]
    refine ⟨?_,disjoint_left.mpr (fun ⦃x⦄ hx hy => (mark _ hy).2.2 (mem_union_left _ hx)),g.disj⟩
    intro h
    rcases mem_union.mp h with h|h
    · exact (lt_irrefl _) (mark _ h).2.1
    · exact hf (mem_union_right _ h)
  · rw [new]
    have size : B.card ≤ 2 := by
      rw [show B = b.toFinset ∪ c.toFinset from rfl,card_union_of_disjoint
        (pair_marks_disjoint hne hp hb hc)]
      exact Nat.add_le_add (mark_card _) (mark_card _)
    apply (card_insert_le _ _).trans
    have upper := (card_union_le B (U ∪ V)).trans (Nat.add_le_add size g.card)
    omega

variable (a v w)

def pairRules (hne : v ≠ w) : Rules J (PairBlock J) where
  first := Sigma.fst
  marks := fun z => z.2.1.toFinset ∪ z.2.2.toFinset
  choices := a.pairChoices v w
  valid := a.PairGood v w
  base := by constructor <;> simp
  move := by
    rintro n U V h ⟨i,b,c⟩ hm
    obtain ⟨hi,hbc⟩ := mem_sigma.mp hm
    obtain ⟨hb,hc⟩ := mem_product.mp hbc
    exact h.move hne hi hb hc

theorem sum_pick (T : Finset J) (i : J) (g : J → ℝ) :
    (∑ z ∈ a.pick v T i, ∏ j ∈ z.toFinset, g j) = a.witnessMass v T i g := by
  unfold pick witnessMass
  split
  · simp
  · rw [sum_image (fun _ _ _ _ h => Option.some.inj h)]
    simp

theorem pair_branch (hne : v ≠ w) (f g : J → ℝ) (U V : Finset J) :
    (a.pairRules v w hne).branch f g U V = a.pairPay v w (U ∪ V) f g := by
  simp only [Rules.branch,pairRules,pairChoices,pairPay,sum_sigma]
  refine sum_congr rfl fun i hi => ?_
  rw [sum_product,← a.sum_pick v,mul_sum,sum_mul,← a.sum_pick w]
  refine sum_congr rfl fun b hb => ?_
  rw [mul_sum]
  refine sum_congr rfl fun c hc => ?_
  rw [prod_union (pair_marks_disjoint hne (mem_sdiff.mp hi).1 hb hc),mul_assoc]

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.pair_marks_disjoint
#print axioms NTL157.Sweep.Params.PairGood.move
#print axioms NTL157.Sweep.Params.sum_pick
#print axioms NTL157.Sweep.Params.pair_branch
