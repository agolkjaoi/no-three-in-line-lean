import NTL157.PairDefs

/-!
# Part E. Initial witness mass at one center

At a center v the designated lines are covered by the lines heavier
than a quarter and the lines through previously used sites. Replacing
an earlier witness by a unit on one line costs at most two units in
the sum over trials. All remaining contributions use the original
ordered risk of v.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

def pairLines (s : ℝ) (v : J) (T : Finset J) :=
  a.around s v ∪ T.image (fun x => a.net.link x v)

variable {a} {T S : Finset J} {s R : ℝ} {v i : J} {d k : ℕ}

theorem pairLines_card (hc : T.card ≤ 3*k) (hd : (a.around s v).card ≤ d) :
    (a.pairLines s v T).card ≤ d + 3*k := by
  unfold pairLines
  exact (card_union_le _ _).trans (Nat.add_le_add hd (card_image_le.trans hc))

theorem pairLines_sub (fv : v ∉ T) :
    a.pairLines s v T ⊆ a.net.lines := by
  intro L hL
  rcases mem_union.mp hL with h|h
  · exact (mem_filter.mp h).1
  · obtain ⟨x,hx,rfl⟩ := mem_image.mp h
    exact (a.net.joins x v (fun e => fv (e ▸ hx))).1

theorem designated_mem (fv : v ∉ T) (hi : i ≠ v)
    (hs : s ≤ 1/4) (hd : a.designated v T i) :
    a.net.link i v ∈ a.pairLines s v T := by
  obtain ⟨hl,_,hvL⟩ := a.net.joins i v hi
  rcases hd with h|⟨x,hx,hL⟩
  · exact mem_union.mpr (.inl (mem_filter.mpr ⟨hl,hvL,hs.trans_lt h⟩))
  · have hxv : x ≠ v := fun e => fv (e ▸ hx)
    exact mem_union.mpr (.inr (mem_image.mpr ⟨x,hx,a.net.unique hl hL hvL hxv⟩))

theorem witness_initial_bounds (nn : ∀ x, 0 ≤ a.m x) (v : J) (T : Finset J) (i : J) :
    0 ≤ a.witnessMass v T i a.m ∧ a.witnessMass v T i a.m ≤ 1 := by
  unfold witnessMass
  split
  · exact ⟨zero_le_one,le_rfl⟩
  rename_i hd
  have ha : a.A (a.net.link i v) ≤ 1/4 := le_of_not_gt fun e => hd (.inl e)
  have sub : a.retEarly v i ⊆ a.net.link i v := fun _ hj => (mem_filter.mp hj).2.2
  exact ⟨sum_nonneg fun j _ => nn j,
    (sum_le_sum_of_subset_of_nonneg sub (fun j _ _ => nn j)).trans (ha.trans (by norm_num))⟩

theorem witness_large_mem (nn : ∀ x, 0 ≤ a.m x) (fv : v ∉ T) (hi : i ≠ v)
    (hs : s ≤ 1/4) (hg : s < a.witnessMass v T i a.m) :
    a.net.link i v ∈ a.pairLines s v T := by
  by_cases hd : a.designated v T i
  · exact designated_mem fv hi hs hd
  rw [witnessMass,if_neg hd] at hg
  have sub : a.retEarly v i ⊆ a.net.link i v := fun _ hj => (mem_filter.mp hj).2.2
  obtain ⟨hl,_,hvL⟩ := a.net.joins i v hi
  exact mem_union.mpr (.inl (mem_filter.mpr ⟨hl,hvL,
    hg.trans_le (sum_le_sum_of_subset_of_nonneg sub (fun j _ _ => nn j))⟩))

/-- This estimate applies to any subset of earlier trial sites. -/
theorem pair_side (h : a.Fit) (nn : ∀ x, 0 ≤ a.m x) (fv : v ∉ T)
    (hc : T.card ≤ 3*k) (hd : (a.around (1/4) v).card ≤ d) (hr : a.retRisk v ≤ R)
    (sub : S ⊆ a.sites.filter fun i => a.rank i < a.rank v) :
    (∑ i ∈ S, a.m i * a.witnessMass v T i a.m) ≤ R + 2*((d:ℝ)+3*k) := by
  let F := a.pairLines (1/4) v T
  let r (i : J) := ∑ j ∈ a.retEarly v i, a.m i * a.m j
  let c (i : J) (L : Finset J) := if i ∈ L then a.m i else 0
  have nr (i) : 0 ≤ r i := sum_nonneg fun j _ => mul_nonneg (nn i) (nn j)
  have nc (i L) : 0 ≤ c i L := by
    unfold c
    split
    · exact nn i
    · exact le_rfl
  have point (i) (hi : i ∈ S) : a.m i * a.witnessMass v T i a.m ≤
      r i + ∑ L ∈ F, c i L := by
    rw [witnessMass]
    split
    · rename_i des
      have hiv : i ≠ v := fun e => (mem_filter.mp (sub hi)).2.ne (congrArg a.rank e)
      have hf : a.net.link i v ∈ F := designated_mem fv hiv le_rfl des
      rw [mul_one]
      apply le_add_of_nonneg_of_le (nr i)
      apply le_trans _ (single_le_sum (s := F) (f := c i) (fun L _ => nc i L) hf)
      exact le_of_eq (if_pos (a.net.joins i v hiv).2.1).symm
    · rw [mul_sum]
      exact le_add_of_nonneg_right (sum_nonneg fun L _ => nc i L)
  have side : (∑ i ∈ S, r i) ≤ R := by
    rw [retRisk,a.ret_sum v (fun i j => a.m i * a.m j)] at hr
    exact (sum_le_sum_of_subset_of_nonneg sub (fun i _ _ => nr i)).trans hr
  have line (L) (hL : L ∈ F) : ∑ i ∈ S, c i L ≤ 2 := by
    unfold c
    rw [← sum_filter]
    have hx : S.filter (fun i => i ∈ L) ⊆ L := fun _ hi => (mem_filter.mp hi).2
    exact (sum_le_sum_of_subset_of_nonneg hx (fun i _ _ => nn i)).trans
      ((h.inc L (pairLines_sub fv hL)).2.trans (sub_le_self _ h.eps.le))
  apply (sum_le_sum point).trans
  rw [sum_add_distrib,sum_comm (s := S) (t := F)]
  apply add_le_add side ((sum_le_sum line).trans ?_)
  rw [sum_const,nsmul_eq_mul,mul_comm]
  have hb : (F.card:ℝ) ≤ (d:ℝ)+3*k := by exact_mod_cast pairLines_card hc hd
  exact mul_le_mul_of_nonneg_left hb (by norm_num)

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.pairLines_card
#print axioms NTL157.Sweep.Params.pairLines_sub
#print axioms NTL157.Sweep.Params.designated_mem
#print axioms NTL157.Sweep.Params.witness_initial_bounds
#print axioms NTL157.Sweep.Params.witness_large_mem
#print axioms NTL157.Sweep.Params.pair_side
