import NTL157.Blocks
import NTL157.MarkedLeaf

/-! Local prefix sums give the initial and terminal payments. The complete
leaves use the same two kinds of factors for every witness rule. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

open Score
structure BlockPlan (a : Params J) (v : J) (B : Type) where
  fit : a.Fit
  site : v ∈ a.sites
  rule : Rules J B
  k : ℕ
  level : ℝ
  M : ℝ
  budget : ℝ
  pos : 0 < level
  size : 0 ≤ M
  proper : ∀ d U V, rule.valid d U V →
    U ∪ V ⊆ a.sites ∧ v ∉ U ∪ V ∧ Disjoint U V
  start : ∀ d U V, rule.valid d U V → d < k → rule.branch a.m a.m U V ≤ M
  paid : ∀ l, a.Path l → ∀ U V, rule.valid k U V →
    a.cost (a.run l) (insert v (U ∪ V)) (fun _ _ => False) ≤ budget

namespace BlockPlan
variable {a} {v : J} {B : Type} (b : a.BlockPlan v B)
    {l : List (J × Bool)} {i : J}

def tree : Alarm (List (J × Bool)) where
  Prefix := BlockNode J B
  children := b.rule.children
  root := Rules.root J B
  k := b.k
  φ := fun l x => a.blockLeaf v l x.U x.V
  a := b.level
  M := b.M
  scale := Real.exp b.budget
  positive := b.pos
  budget := b.size
  scale_nn := (Real.exp_pos _).le

theorem initial : b.tree.Initial [] := by
  refine ⟨Rules.weight 1 a.m a.m, by simp [tree,Rules.weight,Rules.root],
    b.rule.traverse ?_ ?_⟩
  · intro d x hx hd
    change (∑ y ∈ b.rule.children x, Rules.weight 1 a.m a.m y) ≤
      b.M * Rules.weight 1 a.m a.m x
    rw [b.rule.branch_eq _ _ _ hx]
    have hs := (b.proper d _ _ hx).1
    apply mul_le_mul_of_nonneg_right (b.start d _ _ hx hd)
    exact mul_nonneg (mul_nonneg zero_le_one
      (prod_nonneg (fun i hi => (b.fit.bound _ (hs (mem_union_left _ hi))).1.le)))
      (prod_nonneg (fun i hi => (b.fit.bound _ (hs (mem_union_right _ hi))).1.le))
  · intro x hx
    obtain ⟨hs,he,hd⟩ := b.proper _ _ _ hx
    exact (block_initial b.fit b.site hs he hd).le

theorem step (q : a.Path l) (hi : a.due (a.run l) i) :
    b.tree.Step l ((i,false)::l) ((i,true)::l) ((a.run l).credit i) := by
  refine b.rule.traverse (fun _ _ _ _ => trivial) ?_
  intro x hx
  exact q.block_average b.fit hi b.site (b.proper _ _ _ hx).1

theorem nonneg (q : a.Path l) : b.tree.Nonnegative l := by
  refine b.rule.traverse (fun _ _ _ _ => trivial) ?_
  intro x hx
  exact q.block_nn b.fit b.site (b.proper _ _ _ hx).1

theorem covers (q : a.Path l) (he : (a.run l).live.card = 0)
    (trigger : ∀ d U V, b.rule.valid d U V → d < b.k →
      b.level ≤ b.rule.branch (a.trial l) (a.hit l) U V) :
    b.tree.Covers l (a.m v) ((a.run l).credit v) := by
  refine ⟨Rules.weight (a.rootValue l v) (a.trial l) (a.hit l),?_,b.rule.traverse ?_ ?_⟩
  · simp [tree,Rules.weight,Rules.root,rootValue,mul_div_cancel₀ _ (b.fit.bound _ b.site).1.ne']
  · intro d x hx hd
    change b.level * Rules.weight _ _ _ x ≤ (∑ y ∈ b.rule.children x,
      Rules.weight (a.rootValue l v) (a.trial l) (a.hit l) y)
    rw [b.rule.branch_eq _ _ _ hx]
    apply mul_le_mul_of_nonneg_right (trigger _ _ _ hx hd)
    exact mul_nonneg (mul_nonneg (q.root_nn b.fit b.site)
      (prod_nonneg (fun i _ => q.trial_nn b.fit i)))
      (prod_nonneg (fun i _ => a.hit_nn l i))
  · intro x hx
    obtain ⟨hs,hx',hd⟩ := b.proper _ _ _ hx
    exact q.block_cover b.fit he b.site hs hx' hd (b.paid _ q _ _ hx)

end BlockPlan

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.BlockPlan.initial
#print axioms NTL157.Sweep.Params.BlockPlan.step
#print axioms NTL157.Sweep.Params.BlockPlan.nonneg
#print axioms NTL157.Sweep.Params.BlockPlan.covers
