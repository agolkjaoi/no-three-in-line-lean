import NTL157.KnotDisjointAux

/-! The sum of disjoint convex radial spans is controlled by the span
of any boxed set containing their union. The outer set need not be
convex and a piece with empty intersection contributes zero. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Angle Finset
open scoped Classical

theorem sum_span {ι : Type} [Fintype ι] (z : ℝ × ℝ) (c : Chart) (t : ℝ)
    (P : ι → Set (ℝ × ℝ)) (U : Set (ℝ × ℝ)) (hb : boxed U)
    (hc : ∀ i, Convex ℝ (P i)) (hs : ∀ i, P i ⊆ U)
    (hd : ∀ i j, i ≠ j → ∀ p, p ∈ P i → p ∈ P j → False) :
    (∑ i, spanLength z c (P i) t) ≤ spanLength z c U t := by
  apply lengths_sum_le
  intro d h
  let S := univ.filter fun i => 0 < d i
  have hh : (∑ i, d i) ≤ ∑ i ∈ S, d i := by
    unfold S
    rw [sum_filter]
    exact sum_le_sum fun i _ => by split <;> first | exact le_rfl | exact le_of_not_gt ‹_›
  apply hh.trans
  rcases S.eq_empty_or_nonempty with he|hne
  · rw [he,sum_empty]
    exact spanLength_nn z c t hb
  have pick (i : ι) : ∃ a b : ℝ, i ∈ S →
      rayAt z c t a ∈ P i ∧ rayAt z c t b ∈ P i ∧ d i = b-a := by
    by_cases hi : i ∈ S
    · rcases Set.mem_insert_iff.mp (h i (mem_univ i)) with hz|⟨a,b,ha,hb',he⟩
      · exact ((mem_filter.mp hi).2.ne' hz).elim
      · exact ⟨a,b,fun _ => ⟨ha,hb',he⟩⟩
    · exact ⟨0,0,fun h' => (hi h').elim⟩
  choose a b hp using pick
  have sep : ∀ i ∈ S, ∀ j ∈ S, i ≠ j → b i ≤ b j → b i ≤ a j := by
    intro i hi j hj hij hle
    apply le_of_not_gt
    intro hlt
    exact hd i j hij _ (hp i hi).2.1
      (ray_between z c t (hc j) hlt.le hle (hp j hj).1 (hp j hj).2.1)
  obtain ⟨i,hi,j,hj,hij⟩ := interval_sum_witness a b S hne sep
  rw [sum_congr rfl (fun i hi => (hp i hi).2.2)]
  exact hij.trans (spanLength_ge z c t hb _ _ (hs i (hp i hi).1) (hs j (hp j hj).2.1))

end NTL157.Knot

#print axioms NTL157.Knot.sum_span
