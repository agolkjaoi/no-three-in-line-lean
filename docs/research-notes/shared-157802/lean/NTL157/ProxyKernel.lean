import NTL157.ProxyGroup

/-! The weight in a group with a common kernel is its actual total
mass. The contraction below removes the mesh error before grouping. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}
variable {F : Type} (e : E ≃ ZMod M × F) (d : Short.Batch)

def pairWeight (x : Grid n) (c : Code) :=
  (a.site (first x c)).b * (a.site (last x c)).b

def boxWeight (x : Grid n) (j : Tag a.q) :=
  ∑ W ∈ a.box x (a.keep x) j, a.pairWeight x (j.1,j.2.1,W)

omit [Fintype E] in
theorem trim_kernel (h : a.Parameters r) {u : ZMod L} {t : E} {K : ℝ} (hk : 0 ≤ K)
    (hm : a.codeMean x u t c ≤ a.pairWeight x c * (K + 4/(n:ℝ)^8)) :
    max 0 (a.codeMean x u t c - Exceptional.unit n * (4/(n:ℝ)^8)) ≤ a.pairWeight x c * K := by
  have hw : 0 ≤ a.pairWeight x c := mul_nonneg (a.site _).nonneg (a.site _).nonneg
  have hd : a.pairWeight x c ≤ Exceptional.unit n := a.unit_bound h _ _
  refine max_le (mul_nonneg hw hk) (sub_le_iff_le_add.mpr ?_)
  rw [mul_add] at hm
  exact hm.trans (add_le_add le_rfl (mul_le_mul_of_nonneg_right hd (by positivity)))

theorem portion_kernel (h : a.Parameters r) {j : Tag a.q} {u : ZMod L} {t : E}
    {K : ℝ} (hk : 0 ≤ K)
    (hm : ∀ c ∈ a.keep x, a.tag x c = j →
      a.codeMean x u t c ≤ a.pairWeight x c * (K + 4/(n:ℝ)^8)) :
    a.portion x j u t ≤ a.boxWeight x j * K := by
  rw [boxWeight,sum_mul]
  refine sum_le_sum fun W hw => ?_
  obtain ⟨hc,he⟩ := a.mem_box.mp hw
  exact a.trim_kernel h hk (hm _ hc he)

theorem group_kernel (h : a.Parameters r) {j : Tag a.q} {P : Proxy a.q M}
    (K : ℤ → ZMod M → ℝ) (hk : ∀ z θ, 0 ≤ K z θ)
    (hm : ∀ u ∈ (a.site x).window, ∀ t c, c ∈ a.keep x → a.tag x c = j →
      a.codeMean x u t c ≤ a.pairWeight x c * (K ((a.site x).signed u) (e t).1 + 4/(n:ℝ)^8))
    (hp : ∀ z θ, a.boxWeight x j * K z θ ≤ P j z θ) :
    a.LocalTest e d x P j := by
  refine a.direct e d fun u hu t _ =>
    (a.portion_kernel h (hk _ _) (hm u hu t)).trans (hp _ _)

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.trim_kernel
#print axioms NTL157.GridLine.Design.portion_kernel
#print axioms NTL157.GridLine.Design.group_kernel
