import NTL157.RetireDefs

/-!
# Part E. The cost of excluding witnesses

A block consists of a trial i and an earlier successful witness j.
Charge each forbidden set separately. Rows of the weight matrix cost
at most the trial credit. Columns cost at most the success indicator
times the whole trial credit on the line from the witness to the root.
The forbidden sets need not be disjoint.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J) (v : J)
    (T : Finset J) (p X : J → ℝ) {k d : ℕ}

theorem banned_card (ht : T.card ≤ 2*k) (hd : ∀ x ∈ T, (a.around a.t x).card ≤ d) :
    (a.banned T).card ≤ 2*k*(1+d) := by
  unfold banned
  apply card_biUnion_le.trans
  calc
    _ ≤ ∑ _ ∈ T, (1+d) := by
      refine sum_le_sum fun x hx => (card_insert_le ({x}:Finset J) (a.around a.t x)).trans ?_
      rw [add_comm 1]
      exact Nat.succ_le_succ (hd x hx)
    _ ≤ _ := by
      rw [sum_const,smul_eq_mul]
      exact Nat.mul_le_mul_right _ ht

private theorem excluded_rows (hp : ∀ x, 0 ≤ p x)
    (early : ∀ i ∈ a.sites, a.rank i < a.rank v → ∑ j ∈ a.retEarly v i, p i * X j ≤ p i)
    (L : Finset J) :
    (∑ z ∈ a.retPairs v, if z.1 ∈ L then p z.1 * X z.2 else 0) ≤ ∑ i ∈ L, p i := by
  rw [a.ret_sum v (fun i j => if i ∈ L then p i * X j else 0)]
  calc
    _ ≤ ∑ i ∈ a.sites.filter (fun x => a.rank x < a.rank v), if i ∈ L then p i else 0 := by
      refine sum_le_sum fun i hi => ?_
      by_cases h : i ∈ L
      · simp only [if_pos h]
        exact early i (mem_filter.mp hi).1 (mem_filter.mp hi).2
      · simp [h]
    _ ≤ _ := by
      rw [← sum_filter]
      exact sum_le_sum_of_subset_of_nonneg (fun _ h => (mem_filter.mp h).2) (fun i _ _ => hp i)

/-- Every witness j directs all its admissible later trials onto one
line through v. In the empty case j may equal v. -/
private theorem excluded_cols (he : 0 < a.ε) (hp : ∀ x, 0 ≤ p x)
    (hpL : ∀ L ∈ a.net.lines, ∑ x ∈ L, p x ≤ 2*(4/a.ε)) (hx : ∀ x, 0 ≤ X x)
    (L : Finset J) :
    (∑ z ∈ a.retPairs v, if z.2 ∈ L then p z.1 * X z.2 else 0) ≤
      2*(4/a.ε) * ∑ j ∈ L, X j := by
  have bound (j : J) : (∑ i ∈ a.sites.filter (fun i => a.rank j < a.rank i ∧
      a.rank i < a.rank v ∧ j ∈ a.net.link i v), p i) ≤ 2*(4/a.ε) := by
    by_cases hj : j = v
    · subst j
      have hem : (a.sites.filter fun i => a.rank v < a.rank i ∧
          a.rank i < a.rank v ∧ v ∈ a.net.link i v) = ∅ := by
        apply eq_empty_iff_forall_notMem.mpr
        intro i hi
        have h := (mem_filter.mp hi).2
        exact (not_lt_of_ge h.1.le) h.2.1
      rw [hem,sum_empty]
      positivity
    apply le_trans _ (hpL _ (a.net.joins j v hj).1)
    refine sum_le_sum_of_subset_of_nonneg ?_ (fun i _ _ => hp i)
    intro i hi
    obtain ⟨_,_,hiv,hjL⟩ := mem_filter.mp hi
    have hne : i ≠ v := fun h => hiv.ne (congrArg a.rank h)
    obtain ⟨hl,hiL,hvL⟩ := a.net.joins i v hne
    rwa [a.net.unique hl hjL hvL hj]
  rw [retPairs,sum_filter,sum_product,sum_comm]
  calc
    _ ≤ ∑ j ∈ a.sites, if j ∈ L then 2*(4/a.ε) * X j else 0 := by
      refine sum_le_sum fun j _ => ?_
      by_cases h : j ∈ L
      · simp only [if_pos h]
        rw [← sum_filter,← sum_mul]
        exact mul_le_mul_of_nonneg_right (bound j) (hx j)
      · simp [h]
    _ ≤ _ := by
      rw [← sum_filter,← mul_sum]
      exact mul_le_mul_of_nonneg_left
        (sum_le_sum_of_subset_of_nonneg (fun _ h => (mem_filter.mp h).2)
          (fun i _ _ => hx i)) (by positivity)


/-- A row costs at most p and a column costs at most 2K X.
Each forbidden line or singleton therefore costs at most 6K. -/
theorem exclusion_bound (he : 0 < a.ε) (hp : ∀ x, 0 ≤ p x)
    (hp1 : ∀ x, p x ≤ 2*(4/a.ε))
    (hpL : ∀ L ∈ a.net.lines, ∑ x ∈ L, p x ≤ 2*(4/a.ε))
    (hx : ∀ x, 0 ≤ X x) (hx1 : ∀ x, X x ≤ 1)
    (hxL : ∀ L ∈ a.net.lines, ∑ x ∈ L, X x ≤ 2)
    (early : ∀ i ∈ a.sites, a.rank i < a.rank v → ∑ j ∈ a.retEarly v i, p i * X j ≤ p i)
    (ht : T.card ≤ 2*k) (hd : ∀ x ∈ T, (a.around a.t x).card ≤ d) :
    (∑ z ∈ a.retPairs v, p z.1 * X z.2) ≤
      (∑ z ∈ a.options v T, p z.1 * X z.2) + 12*(4/a.ε)*k*(1+(d:ℝ)) := by
  let M := a.banned T
  let w (z : J × J) := p z.1 * X z.2
  let cost (L : Finset J) (z : J × J) :=
    (if z.1 ∈ L then w z else 0) + (if z.2 ∈ L then w z else 0)
  have hw (z) : 0 ≤ w z := mul_nonneg (hp _) (hx _)
  have hn (L z) : 0 ≤ cost L z := by
    unfold cost
    split_ifs <;> exact add_nonneg (by first | exact hw _ | exact le_rfl)
      (by first | exact hw _ | exact le_rfl)
  have charge (z : J × J) :
      w z ≤ (if ∀ L ∈ M, z.1 ∉ L ∧ z.2 ∉ L then w z else 0) + ∑ L ∈ M, cost L z := by
    split
    · exact le_add_of_nonneg_right (sum_nonneg fun L _ => hn L z)
    · rename_i h
      rw [zero_add]
      obtain ⟨L,hL⟩ := not_forall.mp h
      obtain ⟨hl,bad⟩ := not_forall.mp hL
      apply le_trans _ (single_le_sum (s := M) (f := fun L => cost L z) (fun L _ => hn L z) hl)
      unfold cost
      by_cases hi : z.1 ∈ L
      · rw [if_pos hi]
        exact le_add_of_nonneg_right (by split <;> first | exact hw _ | exact le_rfl)
      · have hj : z.2 ∈ L := Classical.byContradiction fun h => bad ⟨hi,h⟩
        simp [hi,hj]
  have one (L) (hl : L ∈ M) : (∑ z ∈ a.retPairs v, cost L z) ≤ 6*(4/a.ε) := by
    have limits : (∑ i ∈ L, p i) ≤ 2*(4/a.ε) ∧ (∑ j ∈ L, X j) ≤ 2 := by
      obtain ⟨x,_,hL⟩ := mem_biUnion.mp hl
      rcases mem_insert.mp hL with rfl|hL
      · rw [sum_singleton,sum_singleton]
        exact ⟨hp1 x,(hx1 x).trans (by norm_num)⟩
      · exact ⟨hpL L (mem_filter.mp hL).1,hxL L (mem_filter.mp hL).1⟩
    unfold cost w
    rw [sum_add_distrib]
    apply (add_le_add ((a.excluded_rows v p X hp early L).trans limits.1)
      ((a.excluded_cols v p X he hp hpL hx L).trans
        (mul_le_mul_of_nonneg_left limits.2 (by positivity)))).trans
    exact le_of_eq (by ring)
  refine (sum_le_sum (s := a.retPairs v) (fun z _ => charge z)).trans ?_
  rw [sum_add_distrib,← sum_filter,sum_comm (s := a.retPairs v) (t := M)]
  refine add_le_add le_rfl ((sum_le_sum one).trans ?_)
  rw [sum_const,nsmul_eq_mul]
  have hb : (M.card:ℝ) ≤ 2*k*(1+(d:ℝ)) := by exact_mod_cast a.banned_card T ht hd
  exact (mul_le_mul_of_nonneg_right hb (by positivity : 0 ≤ 6*(4/a.ε))).trans_eq (by ring)

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.banned_card
#print axioms NTL157.Sweep.Params.exclusion_bound
