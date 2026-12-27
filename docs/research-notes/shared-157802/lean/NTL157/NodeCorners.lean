import NTL157.NodeBase

/-! Collect the signed corner contributions of any family of whole pixels.
The keys include the outer boundary at coordinate 160. Adjacent pixels can
cancel at a shared key before either sign of the remaining load is used. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

abbrev Corner := ℕ × ℕ

def corners (i : Grid 160) (f : Corner → ℝ) : ℝ :=
  f (i.1.val+1,i.2.val) + f (i.1.val,i.2.val+1) - f (i.1.val,i.2.val) - f (i.1.val+1,i.2.val+1)

def keys (S : Finset (Grid 160)) : Finset Corner :=
  S.biUnion fun i => {(i.1.val+1,i.2.val), (i.1.val,i.2.val+1),
    (i.1.val,i.2.val), (i.1.val+1,i.2.val+1)}

def load (S : Finset (Grid 160)) (g : Grid 160 → ℝ) (j : Corner) : ℝ :=
  ∑ i ∈ S, g i * corners i (fun k => if k = j then 1 else 0)

theorem by_corner (S : Finset (Grid 160)) (g : Grid 160 → ℝ) (f : Corner → ℝ) :
    (∑ i ∈ S, g i * corners i f) = ∑ j ∈ keys S, load S g j * f j := by
  have point (r : Corner) (hr : r ∈ keys S) :
      (∑ j ∈ keys S, (if r = j then (1:ℝ) else 0) * f j) = f r := by
    simp [ite_mul, hr]
  symm
  simp only [load,sum_mul]
  rw [sum_comm]
  refine sum_congr rfl fun i hi => ?_
  have ha : (i.1.val+1,i.2.val) ∈ keys S := mem_biUnion.mpr ⟨i,hi,by simp⟩
  have hb : (i.1.val,i.2.val+1) ∈ keys S := mem_biUnion.mpr ⟨i,hi,by simp⟩
  have hc : (i.1.val,i.2.val) ∈ keys S := mem_biUnion.mpr ⟨i,hi,by simp⟩
  have hd : (i.1.val+1,i.2.val+1) ∈ keys S := mem_biUnion.mpr ⟨i,hi,by simp⟩
  simp only [mul_assoc,← mul_sum]
  simp only [corners,sub_mul,add_mul,sum_sub_distrib,sum_add_distrib,
    point _ ha,point _ hb,point _ hc,point _ hd]

theorem by_corner_nonzero (S : Finset (Grid 160)) (g : Grid 160 → ℝ) (f : Corner → ℝ) :
    (∑ i ∈ S, g i * corners i f) =
      ∑ j ∈ (keys S).filter (fun j => load S g j ≠ 0), load S g j * f j := by
  rw [by_corner]
  symm
  apply sum_subset (filter_subset _ _)
  intro j hj h
  have hz : load S g j = 0 := by
    by_contra hn
    exact h (mem_filter.mpr ⟨hj,hn⟩)
  rw [hz,zero_mul]

end NTL157.Node

#print axioms NTL157.Node.by_corner
#print axioms NTL157.Node.by_corner_nonzero
