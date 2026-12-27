import NTL157.RetireDefs
import NTL157.SweepGrid

/-!
# Initial mass of the retirement pairs on the grid

The selected field assigns zero to each site removed from the queue.
Consequently the sum over eligible ordered witnesses is exactly the
signed-area risk of the full field, even at a pivot outside the queue.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine
open Finset NoThreeLine Sweep
open scoped Classical

variable {n : ℕ}

theorem link_iff_area (H : ℕ) {v i : Grid n} (hvi : v ≠ i) (j : Grid n) :
    j ∈ (gridNet n H).link i v ↔ orientedArea v i j = 0 := by
  obtain ⟨d,hd,hi⟩ := all_pairs H hvi
  have hg := (mem_union.mp hd).elim
    (fun h => (mem_dirs.mp h).1) (fun h => (mem_dirs.mp h).1)
  rw [(gridNet n H).unique (Sweep.member v hd) hi (self v d) hvi.symm]
  exact ⟨area_of_mem hi, fun h => mem_line.mpr (step_of_area hg
    (Int.natAbs_pos.mp (index_ne hi hvi.symm)) (spec hi) h)⟩

namespace Design
variable {L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E) {f : Grid n → ℝ}

theorem sweep_retRisk_eq (hf : a.Exact f) (v : Grid n) (ε b t : ℝ) :
    let p := a.sweepParams f ε b t
    (∑ z ∈ p.retPairs v, p.m z.1 * p.m z.2) = a.orderedRisk v f := by
  let p := a.sweepParams f ε b t
  have sub : p.retPairs v ⊆ a.earlier v ×ˢ a.earlier v := by
    rintro ⟨i,j⟩ hz
    obtain ⟨hi,hj,hji,hiv,_⟩ := Params.mem_retPairs.mp hz
    exact mem_product.mpr ⟨mem_filter.mpr ⟨(mem_filter.mp hi).1,hiv⟩,
      mem_filter.mpr ⟨(mem_filter.mp hj).1,hji.trans hiv⟩⟩
  let w (z : Grid n × Grid n) := a.price v z.1 z.2 f
  calc
    _ = ∑ z ∈ p.retPairs v, w z := by
      refine sum_congr rfl ?_
      rintro ⟨i,j⟩ hz
      obtain ⟨_,_,hji,hiv,hj⟩ := Params.mem_retPairs.mp hz
      have hvi : v ≠ i := fun he => ne_of_lt hiv (congrArg p.rank he.symm)
      exact (if_pos ⟨hji,(link_iff_area a.H hvi j).mp hj⟩).symm
    _ = ∑ z ∈ a.earlier v ×ˢ a.earlier v, w z := by
      apply sum_subset sub
      rintro ⟨i,j⟩ hz hn
      obtain ⟨hi,_⟩ := mem_product.mp hz
      change a.price v i j f = 0
      unfold price
      split
      · rename_i hh
        by_cases ei : f i = 0
        · exact mul_eq_zero_of_left ei _
        by_cases ej : f j = 0
        · exact mul_eq_zero_of_right _ ej
        apply False.elim
        apply hn
        exact Params.mem_retPairs.mpr
          ⟨(a.sweep_mem hf i).mpr (lt_of_le_of_ne (hf.small i).1 (Ne.symm ei)),
           (a.sweep_mem hf j).mpr (lt_of_le_of_ne (hf.small j).1 (Ne.symm ej)),
           hh.1, (mem_filter.mp hi).2, (link_iff_area a.H (a.earlier_ne hi) j).mpr hh.2⟩
      · rfl
    _ = _ := by rw [sum_product]; rfl

theorem sweep_retRisk (hf : a.Exact f) (v : Grid n) (ε b t : ℝ) :
    let p := a.sweepParams f ε b t
    (∑ z ∈ p.retPairs v, p.m z.1 * p.m z.2) ≤ a.orderedRisk v f :=
  (a.sweep_retRisk_eq hf v ε b t).le

theorem sweep_retRisk_le (hf : a.Exact f) (v : Grid n) (ε b t : ℝ)
    (hv : 0 < f v) :
    let p := a.sweepParams f ε b t
    (∑ z ∈ p.retPairs v, p.m z.1 * p.m z.2) ≤ a.A v + a.B v + 3*a.T v :=
  (a.sweep_retRisk hf v ε b t).trans (Exact.risk_ordered a hf v hv)

end Design
end NTL157.GridLine

#print axioms NTL157.GridLine.link_iff_area
#print axioms NTL157.GridLine.Design.sweep_retRisk_eq
#print axioms NTL157.GridLine.Design.sweep_retRisk
#print axioms NTL157.GridLine.Design.sweep_retRisk_le
