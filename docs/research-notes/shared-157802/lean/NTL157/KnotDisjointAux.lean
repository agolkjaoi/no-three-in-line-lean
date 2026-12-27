import NTL157.AngleLength

/-! Two finite comparisons used to add chord lengths. First, take
suprema one summand at a time. Then peel off the interval whose right
endpoint is greatest. Neither comparison requires closed sections. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Angle Finset
open scoped Classical

variable {ι : Type}

theorem lengths_sum_le (z : ℝ × ℝ) (c : Chart) (t : ℝ)
    (P : ι → Set (ℝ × ℝ)) (S : Finset ι) {B : ℝ}
    (h : ∀ d : ι → ℝ, (∀ i ∈ S, d i ∈ lengths z c (P i) t) → ∑ i ∈ S, d i ≤ B) :
    ∑ i ∈ S, spanLength z c (P i) t ≤ B := by
  induction S using Finset.induction_on generalizing B with
  | empty => simpa only [sum_empty] using h (fun _ => 0) (by simp)
  | @insert i S hi ih =>
    rw [sum_insert hi, ← le_sub_iff_add_le]
    apply csSup_le ⟨0, Set.mem_insert _ _⟩
    intro r hr
    rw [le_sub_iff_add_le, add_comm, ← le_sub_iff_add_le]
    apply ih
    intro d hd
    let e (j : ι) := if j = i then r else d j
    have he (j) (hj : j ∈ S) : e j = d j := if_neg (by rintro rfl; exact hi hj)
    have he' : ∀ j ∈ insert i S, e j ∈ lengths z c (P j) t := by
      intro j hj
      rcases mem_insert.mp hj with rfl|hj
      · simpa only [e,if_true,lengths] using hr
      · rw [he j hj]
        exact hd j hj
    have hh := h e he'
    rw [sum_insert hi, show e i = r from if_pos rfl, sum_congr rfl he] at hh
    rwa [le_sub_iff_add_le,add_comm]

theorem interval_sum_witness (a b : ι → ℝ) (S : Finset ι) (hne : S.Nonempty)
    (sep : ∀ i ∈ S, ∀ j ∈ S, i ≠ j → b i ≤ b j → b i ≤ a j) :
    ∃ i ∈ S, ∃ j ∈ S, ∑ k ∈ S, (b k - a k) ≤ b j - a i := by
  induction S using Finset.strongInductionOn with
  | _ S ih =>
    obtain ⟨j,hj,hmax⟩ := exists_max_image S b hne
    rw [← add_sum_erase S _ hj]
    rcases (S.erase j).eq_empty_or_nonempty with he|hn
    · exact ⟨j,hj,j,hj,by rw [he,sum_empty,add_zero]⟩
    have sub := erase_subset j S
    obtain ⟨i,hi,k,hk,hh⟩ := ih (S.erase j) (erase_ssubset hj) hn
      (fun i hi k hk => sep i (sub hi) k (sub hk))
    have hp := sep k (sub hk) j hj (mem_erase.mp hk).1 (hmax k (sub hk))
    exact ⟨i,sub hi,j,hj,by linarith only [hh,hp]⟩

theorem ray_between (z : ℝ × ℝ) (c : Chart) (t : ℝ) {U : Set (ℝ × ℝ)} (hc : Convex ℝ U)
    {a b d : ℝ} (hab : a ≤ b) (hbd : b ≤ d)
    (ha : rayAt z c t a ∈ U) (hd : rayAt z c t d ∈ U) : rayAt z c t b ∈ U := by
  obtain ⟨u,v,hu,hv,he,hb⟩ := Icc_subset_segment (show b ∈ Set.Icc a d from ⟨hab,hbd⟩)
  have hm := hc ha hd hu hv he
  have hv' : v = 1-u := by linarith only [he]
  subst v
  rw [smul_eq_mul,smul_eq_mul] at hb
  rw [← hb]
  have eq : u • rayAt z c t a + (1-u) • rayAt z c t d = rayAt z c t (u*a+(1-u)*d) := by
    apply Prod.ext <;> simp [rayAt] <;> split_ifs <;> ring
  exact eq ▸ hm

end NTL157.Knot

#print axioms NTL157.Knot.lengths_sum_le
#print axioms NTL157.Knot.interval_sum_witness
#print axioms NTL157.Knot.ray_between
