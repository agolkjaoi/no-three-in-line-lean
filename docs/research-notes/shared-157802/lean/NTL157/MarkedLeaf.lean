import NTL157.Marked
import NTL157.LineLeaf

/-!
# Part E. A complete list with marked and unmarked sites

At a leaf the root, the unmarked sites and the marked sites carry
different factors. A site in the last two classes starts with its own
credit, and the classes differ only when the site itself is tried.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset Score
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

def blockWeight (v : J) (l : List (J × Bool)) (V : Finset J) (x : J) : ℝ :=
  if x = v then a.rootValue l v
  else if x ∈ (a.run l).live then (a.run l).credit x
  else if x ∈ V then a.hit l x else a.trial l x

def blockLeaf (v : J) (l : List (J × Bool)) (U V : Finset J) : ℝ :=
  a.φ (a.run l) (insert v (U ∪ V)) (fun _ _ => False) (a.blockWeight v l V)

variable {a} {v i x : J} {U V : Finset J} {l : List (J × Bool)}

private theorem block_prod (w : J → ℝ) (he : v ∉ U ∪ V) (hd : Disjoint U V) :
    (∏ x ∈ insert v (U ∪ V), w x) = w v * (∏ x ∈ U, w x) * (∏ x ∈ V, w x) := by
  rw [prod_insert he,prod_union hd,mul_assoc]

theorem block_initial (h : a.Fit) (hv : v ∈ a.sites) (hs : U ∪ V ⊆ a.sites)
    (he : v ∉ U ∪ V) (hd : Disjoint U V) :
    a.blockLeaf v [] U V = 1 * (∏ x ∈ U, a.m x) * (∏ x ∈ V, a.m x) := by
  have ho (x) (hx : x ∈ U ∪ V) : a.blockWeight v [] V x = a.m x := by
    have hne : x ≠ v := by rintro rfl; exact he hx
    rw [blockWeight,if_neg hne,if_pos (show x ∈ (a.run []).live from hs hx)]
    rfl
  have hv' : a.blockWeight v [] V v = 1 := by
    rw [blockWeight,if_pos rfl]
    exact div_self (h.bound _ hv).1.ne'
  have hu : (∏ x ∈ U, a.blockWeight v [] V x) = ∏ x ∈ U, a.m x :=
    prod_congr rfl fun x hx => ho x (mem_union.mpr (.inl hx))
  have hw : (∏ x ∈ V, a.blockWeight v [] V x) = ∏ x ∈ V, a.m x :=
    prod_congr rfl fun x hx => ho x (mem_union.mpr (.inr hx))
  rw [blockLeaf,φ,weighted,show a.run [] = a.start from rfl,cost_start,neg_zero,
    Real.exp_zero,one_mul,block_prod _ he hd,hv',hu,hw]

namespace Path

private theorem weight_nn (q : a.Path l) (h : a.Fit) (hv : v ∈ a.sites)
    (hs : U ∪ V ⊆ a.sites) (hx : x ∈ insert v (U ∪ V)) :
    0 ≤ a.blockWeight v l V x := by
  rw [blockWeight]
  split
  · exact q.root_nn h hv
  · rename_i hne
    have hm := hs (mem_of_mem_insert_of_ne hx hne)
    split
    · exact (q.valid h).credit _ hm
    · split
      · exact a.hit_nn _ _
      · exact q.trial_nn h _

theorem block_nn (q : a.Path l) (h : a.Fit) (hv : v ∈ a.sites)
    (hs : U ∪ V ⊆ a.sites) :
    0 ≤ a.blockLeaf v l U V := φ_nn fun _ hx => q.weight_nn h hv hs hx

private theorem credit_mult (a : Params J) (s : State J) (hne : x ≠ i)
    (hl : x ∈ s.live) (X : Bool) :
    (a.advance s i X).credit x = s.credit x * a.mult s (fun _ _ => False) i X x := by
  change a.newCredit s i X x = _
  rw [newCredit,if_neg hne,if_pos hl]
  by_cases hp : 0 < a.c s (a.net.link i x)
  · rw [mult,if_pos ⟨mem_erase.mpr ⟨hne,hl⟩,hp,not_false⟩]
  · have hz : a.c s (a.net.link i x) = 0 :=
      le_antisymm (le_of_not_gt hp) (coeff_bounds _ _).1
    simp [mult,hz,update,Score.factor]

private theorem block_other (q : a.Path l) (h : a.Fit) (hi : a.due (a.run l) i)
    (x : J) (hne : x ≠ i) (X : Bool) :
    a.blockWeight v ((i,X)::l) V x ≤ a.blockWeight v l V x *
      a.mult (a.run l) (fun _ _ => False) i X x := by
  by_cases e : x = v
  · subst x
    rw [blockWeight,if_pos rfl,blockWeight,if_pos rfl]
    exact root_update hne not_false X
  rw [blockWeight,if_neg e,blockWeight,if_neg e,hit_other hne,trial_step,if_neg hne]
  by_cases hl : x ∈ (a.run l).live
  · rw [if_pos hl,← credit_mult _ _ hne hl]
    split
    · exact le_rfl
    · have ho := (q.valid h).fresh _ hl
      have hh : a.hit l x = 0 := if_neg ho
      rw [hh,trial_live hl,ite_self]
      exact (q.valid h).update_nn h hi.1 X ((q.valid h).sub hl)
  · have hn : x ∉ (a.run ((i,X)::l)).live := fun hx =>
      hl (mem_erase.mp (a.surviving.mp hx).1).2
    simp [hn,hl,mult]

theorem block_average (q : a.Path l) (h : a.Fit) (hi : a.due (a.run l) i)
    (hv : v ∈ a.sites) (hs : U ∪ V ⊆ a.sites) :
    average ((a.run l).credit i) (a.blockLeaf v ((i,false)::l) U V)
      (a.blockLeaf v ((i,true)::l) U V) ≤ a.blockLeaf v l U V := by
  refine φ_step (g := fun X => a.blockWeight v ((i,X)::l) V) h (q.valid h) hi.1
    (fun _ hx => q.weight_nn h hv hs hx)
    (fun X _ hx => (q.step hi X).weight_nn h hv hs hx)
    (fun X x _ hn => q.block_other h hi x hn X) ?_
  intro _
  have hn (X : Bool) : i ∉ (a.run ((i,X)::l)).live := by
    simp [run,advance,attempt]
  by_cases e : i = v
  · subst i
    left
    intro X
    rw [blockWeight,if_pos rfl,blockWeight,if_pos rfl]
    have hz : a.rootValue ((v,X)::l) v = 0 := by
      simp [rootValue,run,advance,attempt,newCredit]
    rw [hz]
    exact q.root_nn h hv
  by_cases hm : i ∈ V
  · right
    simp [blockWeight,e,hi.1,hn,hm,q.hit_step h hi]
  · left
    intro X
    simp [blockWeight,e,hi.1,hn,hm,trial_step]

theorem block_cover (q : a.Path l) (h : a.Fit) (hend : (a.run l).live.card = 0)
    (hv : v ∈ a.sites) (hs : U ∪ V ⊆ a.sites) (he : v ∉ U ∪ V) (hd : Disjoint U V)
    {B : ℝ} (hc : a.cost (a.run l) (insert v (U ∪ V)) (fun _ _ => False) ≤ B) :
    a.rootValue l v * (∏ x ∈ U, a.trial l x) * (∏ x ∈ V, a.hit l x) ≤
      Real.exp B * a.blockLeaf v l U V := by
  have ht := φ_cover hc (fun x hx => q.weight_nn h hv hs hx)
  have hu : (∏ x ∈ U, a.blockWeight v l V x) = ∏ x ∈ U, a.trial l x := by
    refine prod_congr rfl fun x hx => ?_
    have hn : x ≠ v := by rintro rfl; exact he (mem_union.mpr (.inl hx))
    have hm : x ∉ V := disjoint_left.mp hd hx
    simp [blockWeight,hn,card_eq_zero.mp hend,hm]
  have hw : (∏ x ∈ V, a.blockWeight v l V x) = ∏ x ∈ V, a.hit l x := by
    refine prod_congr rfl fun x hx => ?_
    have hn : x ≠ v := by rintro rfl; exact he (mem_union.mpr (.inr hx))
    simp [blockWeight,hn,card_eq_zero.mp hend,hx]
  have hv' : a.blockWeight v l V v = a.rootValue l v := if_pos rfl
  rw [block_prod _ he hd,hv',hu,hw] at ht
  exact ht

end Path
end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.block_initial
#print axioms NTL157.Sweep.Params.Path.block_nn
#print axioms NTL157.Sweep.Params.Path.block_average
#print axioms NTL157.Sweep.Params.Path.block_cover
