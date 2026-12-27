import NTL157.LabelWeight
import NTL157.LabelReady
import NTL157.ProxyActive

/-! The phase kernels and the short batch now determine all the prices.
The only essential arithmetic inputs are the scale, label and draw data. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable (d : l.Phase F) {j : Tag a.q}

def Covered (x : Grid n) (b : Short.Batch) (j : Tag a.q) : Prop :=
  ∃ i, l.ShortRange x j.2.2.1 j.2.2.2 j.1 (b.triple i) ∨
    l.CommonRange x j.2.2.1 j.2.2.2 j.1 (b.triple i)

def Skip (x : Grid n) (b : Short.Batch) (j : Tag a.q) : Prop :=
  l.Covered x b j ∨ (l.c j.2.2.1 = l.c j.2.2.2 ∧ ¬ l.On x j)

def kernel (x : Grid n) (b : Short.Batch) : Proxy a.q M :=
  fun j z θ => if l.Skip x b j then 0 else l.mainKernel x j z θ

def prices (x : Grid n) (b : Short.Batch) := a.weightedProxy x (l.kernel x b)

omit [NeZero P] in
theorem kernel_nn (x : Grid n) (b : Short.Batch) (j : Tag a.q) (z : ℤ) (θ : ZMod M) :
    0 ≤ l.kernel x b j z θ := by
  unfold kernel
  split
  · exact le_rfl
  · unfold mainKernel Kernel.D
    positivity

omit [NeZero P] in
theorem price_zero {b : Short.Batch} (h : l.Skip x b j) (z : ℤ) (θ : ZMod M) :
    l.prices x b j z θ = 0 := by rw [prices, weightedProxy, kernel,if_pos h,mul_zero]

variable [Fintype E] {b : Short.Batch}

theorem price_le (h : ¬l.Skip x b j) (z : ℤ) (θ : ZMod M) :
    a.boxWeight x j * l.mainKernel x j z θ ≤ l.prices x b j z θ := by
  rw [prices,weightedProxy,kernel,if_neg h]
  exact mul_le_mul_of_nonneg_right (a.boxWeight_le x j)
    (by unfold mainKernel Kernel.D; positivity)

theorem covered_test (h : l.Ready d role) (hc : l.Covered x b j) :
    a.LocalTest d.split b x (l.prices x b) j := by
  have hz := l.price_zero (x := x) (b := b) (j := j) (Or.inl hc)
  obtain ⟨i,ht|ht⟩ := hc
  · exact l.local_zero d i ht hz
  · exact l.local_common_zero h.toParameters h.big h.mesh
      (l.formAt_of_everywhere d (h.formsAll _)) (h.wide _) d i ht hz

theorem different_test [Fintype F] [Nonempty E] (h : l.Ready d role)
    (hc : ¬l.Skip x b j) (hd : l.c j.2.2.1 ≠ l.c j.2.2.2) :
    a.LocalTest d.split b x (l.prices x b) j :=
  l.cross_test d h.toParameters h.big h.mesh h.labels h.eight hd
    ((h.periods _ _).not.mp hd) b (l.price_le hc)

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.kernel_nn
#print axioms NTL157.GridLine.Design.Labels.price_zero
#print axioms NTL157.GridLine.Design.Labels.price_le
#print axioms NTL157.GridLine.Design.Labels.covered_test
#print axioms NTL157.GridLine.Design.Labels.different_test
