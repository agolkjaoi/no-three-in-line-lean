import NTL157.GridTransfer
import NTL157.GridLegal

/-!
Identify the risk sum with the signed-area test against earlier sites.
Every ordered pair of distinct earlier sites contributing to this test
has exactly one direction. The factor two accounts for both orders.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)

def earlier (x : Grid n) := a.sites.filter fun y => a.rank y < a.rank x

def areaRisk (x : Grid n) (f : Grid n → ℝ) :=
  (∑ y ∈ a.earlier x, ∑ z ∈ a.earlier x,
    if y ≠ z ∧ orientedArea x y z = 0 then f y*f z else 0) / 2

theorem earlier_ne {x y : Grid n} (hy : y ∈ a.earlier x) : x ≠ y :=
  fun h => ne_of_lt (mem_filter.mp hy).2 (congrArg a.rank h.symm)

theorem slice (x : Grid n) (d : Dir) :
    a.prev x d = (a.earlier x).filter (fun y => y ∈ line x d) := by
  ext y
  rw [mem_prev, mem_filter, earlier, mem_filter, and_comm]

/-- Regroup any weighted sum over earlier points. -/
theorem partition (x : Grid n) (g : Dir → Grid n → ℝ) :
    (∑ d ∈ dirs 0 a.H ∪ dirs a.H n, ∑ y ∈ a.prev x d, g d y) =
    ∑ y ∈ a.earlier x, ∑ d ∈ dirs 0 a.H ∪ dirs a.H n,
      if y ∈ line x d then g d y else 0 := by
  simp_rw [a.slice, sum_filter]
  exact sum_comm

theorem area_eq (x : Grid n) (f : Grid n → ℝ) :
    (∑ d ∈ dirs 0 a.H ∪ dirs a.H n, Pairs.risk (a.prev x d) f) = a.areaRisk x f := by
  unfold Pairs.risk areaRisk
  rw [← TwoErrors.divide]
  congr 1
  refine (a.partition x _).trans ?_
  refine sum_congr rfl fun y hy => ?_
  have hxy := a.earlier_ne hy
  obtain ⟨d,⟨hd,hyd⟩,hu⟩ := pair_unique a.H hxy
  rw [sum_eq_single_of_mem d hd (fun e he hne =>
    if_neg (fun h => hne (hu e ⟨he,h⟩))), if_pos hyd, a.slice, sum_filter]
  have hg := (mem_union.mp hd).elim
    (fun h => (mem_dirs.mp h).1) (fun h => (mem_dirs.mp h).1)
  refine sum_congr rfl fun z _ => ?_
  have iff : z ∈ line x d ↔ orientedArea x y z = 0 :=
    ⟨area_of_mem hyd, fun h => mem_line.mpr (step_of_area hg
      (Int.natAbs_pos.mp (index_ne hyd hxy.symm)) (spec hyd) h)⟩
  by_cases h : y = z
  · simp [h]
  · simp [h, iff]

theorem Field.area {f : Grid n → ℝ} (hf : a.Field f) (x : Grid n) (hx : 0 < f x) :
    a.areaRisk x f ≤ a.A x + a.B x + 3*a.T x := by
  rw [← a.area_eq]
  exact hf.risk x hx

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.slice
#print axioms NTL157.GridLine.Design.partition
#print axioms NTL157.GridLine.Design.area_eq
#print axioms NTL157.GridLine.Design.Field.area
