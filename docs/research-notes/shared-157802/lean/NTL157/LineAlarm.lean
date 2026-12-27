import NTL157.LineLeaf

/-! Build one complete penalty tree for each incident line.
Only the initial geometry and numerical scales are used. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset LineTree
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

structure RootLine (v : J) (L : Finset J) (k : ℕ) : Prop where
  fit : a.Fit
  zero : ∀ x, x ∉ a.sites → a.m x = 0
  site : v ∈ a.sites
  line : L ∈ a.net.lines
  through : v ∈ L
  depth : 0 < k
  scale : 3*(k:ℝ)*a.b ≤ a.t

def smallJ (k : ℕ) := 96*(4/a.ε)*a.t*(k:ℝ)^2

namespace RootLine
variable {a} {v : J} {L : Finset J} {k : ℕ} (r : a.RootLine v L k)

def data : LineTree.Data (List (J × Bool)) J where
  line := L
  root := v
  k := k
  a := (1+a.ε/8)*a.A L + a.t
  M := a.A L
  scale := Real.exp (a.smallJ k)
  positive := add_pos_of_nonneg_of_pos
    (mul_nonneg (by linarith only [r.fit.eps]) (r.fit.inc _ r.line).1) r.fit.pos
  budget := (r.fit.inc _ r.line).1
  scale_nn := (Real.exp_pos _).le
  φ := a.lineLeaf L v

variable {l : List (J × Bool)}

theorem nonneg (q : a.Path l) : r.data.tree.Nonnegative l :=
  r.data.nonneg fun _ hx _ => φ_nn
    (fun _ hj => q.line_nn r.fit r.line r.site (line_sub r.through hx hj))

theorem step (q : a.Path l) {i : J} (hd : a.due (a.run l) i) :
    r.data.tree.Step l ((i,false)::l) ((i,true)::l) ((a.run l).credit i) :=
  r.data.step fun _ hx _ => q.line_average r.fit hd r.line r.site r.through hx

theorem initial : r.data.tree.Initial [] := by
  have hm (x : J) : a.atom L [] x = a.m x := by
    by_cases hx : x ∈ a.sites
    · exact a.atom_nil L hx
    simp [atom,run,start,hx,omitted,r.zero x hx]
  have hn (x : J) (_ : x ∈ L) : 0 ≤ a.m x := by
    by_cases hx : x ∈ a.sites
    · exact (r.fit.bound _ hx).1.le
    exact (r.zero x hx).ge
  apply r.data.initial a.m hn le_rfl
  intro xs hx _
  change a.lineLeaf L v [] xs ≤ product 1 a.m xs
  have h1 : a.rootValue [] v = 1 := div_self (r.fit.bound v r.site).1.ne'
  rw [lineLeaf,φ,weighted,show a.run [] = a.start from rfl,a.cost_start,
    neg_zero,Real.exp_zero,one_mul,line_product a [] (show LineTree.valid L v xs from hx),
    h1,funext hm]

theorem covers (q : a.Path l) (he : (a.run l).live.card = 0)
    (trigger : a.bar L < (a.run l).S L) :
    r.data.tree.Covers l (a.m v) ((a.run l).credit v) := by
  have hb := (r.fit.bound v r.site).1.trans (r.fit.bound v r.site).2
  have ha : (a.run l).credit v ≤ a.m v * a.rootValue l v := by
    rw [rootValue,mul_div_cancel₀ _ (r.fit.bound v r.site).1.ne']
  have hh : (1+a.ε/8)*a.A L + 2*a.t < ∑ x ∈ L, a.omitted L l x := by
    rw [q.omitted_sum]
    exact trigger
  apply r.data.covers_line (a.omitted L l) (η := a.ε/8) (q.root_nn r.fit r.site) ha
    hb.le r.scale (q.omitted_bounds r.fit r.line hb.le) rfl hh
  intro xs hx hn
  change LineTree.valid L v xs at hx
  change xs.length = k at hn
  change product (a.rootValue l v) (a.omitted L l) xs ≤
    Real.exp (a.smallJ k) * a.lineLeaf L v l xs
  rw [← funext (atom_end L (card_eq_zero.mp he)), ← line_product a l hx]
  have sub := line_sub r.through hx
  refine φ_cover ?_ (fun _ hj => q.line_nn r.fit r.line r.site (sub hj))
  apply q.cost_line _ _ r.fit r.line sub _ r.depth
  · exact (card_insert_le _ _).trans
      (Nat.succ_le_succ (xs.toFinset_card_le.trans_eq hn))
  · intro x _ y _ hxy
    by_cases h : x = v
    · exact .inr ⟨fun hy => hxy (h.trans hy.symm),rfl⟩
    · exact .inl ⟨h,rfl⟩

end RootLine
end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.RootLine.nonneg
#print axioms NTL157.Sweep.Params.RootLine.step
#print axioms NTL157.Sweep.Params.RootLine.initial
#print axioms NTL157.Sweep.Params.RootLine.covers
