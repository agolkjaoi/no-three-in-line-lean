import NTL157.ProxyKernel
import NTL157.ProxyTarget

/-! The final estimate may be made on the original code set.
In particular it does not use exception membership or form averages. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}

def fullWeight (x : Grid n) (j : Tag a.q) :=
  ∑ W ∈ a.box x (a.codes x) j, a.pairWeight x (j.1,j.2.1,W)

def weightedProxy (x : Grid n) (K : Proxy a.q M) : Proxy a.q M :=
  fun j z θ => a.fullWeight x j * K j z θ

def fullEstimate (x : Grid n) (K : Proxy a.q M) (z : ℤ) (θ : ZMod M) :=
  ∑ c ∈ a.codes x, a.pairWeight x c * K (a.tag x c) z θ

omit [NeZero L] [Fintype E] in
theorem pairWeight_nn (x : Grid n) (c : Code) : 0 ≤ a.pairWeight x c :=
  mul_nonneg (a.site _).nonneg (a.site _).nonneg

omit [NeZero L] [Fintype E] in
theorem fullWeight_nn (x : Grid n) (j : Tag a.q) : 0 ≤ a.fullWeight x j :=
  sum_nonneg fun _ _ => a.pairWeight_nn _ _

theorem boxWeight_le (x : Grid n) (j : Tag a.q) :
    a.boxWeight x j ≤ a.fullWeight x j := by
  refine sum_le_sum_of_subset_of_nonneg ?_ fun _ _ _ => a.pairWeight_nn _ _
  exact fun _ hw => a.mem_box.mpr ⟨(a.kept (a.mem_box.mp hw).1).1,(a.mem_box.mp hw).2⟩

omit [NeZero L] [Fintype E] in
theorem fullEstimate_eq (x : Grid n) (K : Proxy a.q M) (z : ℤ) (θ : ZMod M) :
    a.fullEstimate x K z θ =
      ∑ j ∈ a.tags x (a.codes x), a.weightedProxy x K j z θ := by
  rw [fullEstimate,a.sum_boxes]
  refine sum_congr rfl fun j _ => ?_
  rw [weightedProxy,fullWeight,sum_mul]
  refine sum_congr rfl fun W hw => ?_
  rw [(a.mem_box.mp hw).2]

theorem estimate_le (x : Grid n) (K : Proxy a.q M) (z : ℤ) (θ : ZMod M)
    (h : ∀ j, 0 ≤ K j z θ) :
    a.estimate x (a.weightedProxy x K) z θ ≤ a.fullEstimate x K z θ := by
  rw [a.fullEstimate_eq]
  unfold estimate
  apply sum_le_sum_of_subset_of_nonneg
  · exact image_mono (a.tag x) (show a.keep x ⊆ a.codes x from fun _ hc => (a.kept hc).1)
  · exact fun j _ _ => mul_nonneg (a.fullWeight_nn x j) (h j)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.pairWeight_nn
#print axioms NTL157.GridLine.Design.fullWeight_nn
#print axioms NTL157.GridLine.Design.boxWeight_le
#print axioms NTL157.GridLine.Design.fullEstimate_eq
#print axioms NTL157.GridLine.Design.estimate_le
