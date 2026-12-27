import NTL157.RunSlice

/-! D5. Intersect the cells of the earlier part of the board with each
signed ray. One possibly empty interval per cell suffices when the
intersections are order convex. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n M P u : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {x : Grid n}

structure Cells (a : Design n (2001*M*P) M E) (x : Grid n) (u : ℕ) where
  set : Fin u → Finset (Grid n)
  role : Fin u → Fin a.q
  mass : Fin u → ℝ

namespace Cells
variable (C : a.Cells x u)

/-- The step equality excludes the default point returned by an
out-of-bounds read. -/
def hit (W : Dir) (s : Bool) (j : Fin u) (k : ℕ) :=
  step W x (readPoint x W (signed s k)) (signed s k) ∧
    readPoint x W (signed s k) ∈ C.set j

structure Exact : Prop where
  partition : ∀ y, (∃ j, y ∈ C.set j) ↔ y ∈ a.sites ∧ a.rank y < a.rank x
  disjoint : Pairwise (fun i j => Disjoint (C.set i) (C.set j))
  roles : ∀ j, ∀ y ∈ C.set j, a.layout.role y = C.role j
  masses : ∀ j, ∀ y ∈ C.set j, (a.site y).b = C.mass j
  convex : ∀ W ∈ a.rays x, ∀ s j l k m, 0 < l → l ≤ k → k ≤ m →
    C.hit W s j l → C.hit W s j m → C.hit W s j k

def slots (W : Dir) (s : Bool) (j : Fin u) : Finset ℕ :=
  (Icc 1 n).filter (C.hit W s j)

/-- Store [1,0] when there are no positive offsets in the cell. -/
def runs : a.Runs x u where
  band W s j :=
    let S := C.slots W s j
    ⟨if h : S.Nonempty then S.min' h else 1,
     if h : S.Nonempty then S.max' h else 0, C.role j, C.mass j⟩

variable {W : Dir} {s : Bool} {j : Fin u} {k : ℕ}

/-- Every positive signed step that hits the grid is in range. -/
theorem mem_slots (hw : W ∈ a.rays x) (hk : 0 < k) :
    k ∈ C.slots W s j ↔ C.hit W s j k := by
  refine ⟨fun h => (mem_filter.mp h).2, fun h => mem_filter.mpr ⟨mem_Icc.mpr ⟨hk,?_⟩,h⟩⟩
  have hpos : 0 < ht W := by
    have hw' := (a.ray_bounds hw).1
    by_contra! hz
    unfold ht at hz
    exact hw' (Prod.ext (by change W.1 = 0; omega) (by change W.2 = 0; omega))
  have hl := length h.1
  rw [show (signed s k).natAbs = k by cases s <;> simp [signed]] at hl
  exact (Nat.le_mul_of_pos_right k hpos).trans hl.le

variable {C}

/-- Extremal offsets determine the complete run, including the empty
and singleton cases. -/
theorem Exact.has_iff (h : C.Exact) (hw : W ∈ a.rays x) (hk : 0 < k) :
    (C.runs.band W s j).has k ↔ C.hit W s j k := by
  let S := C.slots W s j
  change ((if he : S.Nonempty then S.min' he else 1) ≤ k ∧
    k ≤ (if he : S.Nonempty then S.max' he else 0)) ↔ _
  by_cases he : S.Nonempty
  · rw [dif_pos he,dif_pos he]
    constructor
    · rintro ⟨hl,hu⟩
      obtain ⟨h₀,h₁⟩ := mem_filter.mp (show S.min' he ∈ C.slots W s j from S.min'_mem he)
      have h₂ := (mem_filter.mp (show S.max' he ∈ C.slots W s j from S.max'_mem he)).2
      exact h.convex W hw s j _ _ _ (mem_Icc.mp h₀).1 hl hu h₁ h₂
    · intro hh
      have hm := (C.mem_slots hw hk).mpr hh
      exact ⟨S.min'_le _ hm,S.le_max' _ hm⟩
  · rw [dif_neg he,dif_neg he]
    exact ⟨fun h' => (hk.not_ge h'.2).elim,
      fun h' => (he ⟨k,(C.mem_slots hw hk).mpr h'⟩).elim⟩

/-- A partition into ray-convex constant cells supplies the read,
coverage and uniqueness guarantees for the run construction. -/
theorem Exact.runs_exact (h : C.Exact) : C.runs.Exact := by
  constructor
  · intro W hw s j k hk hb
    obtain ⟨hstep,hm⟩ := (h.has_iff hw hk).mp hb
    exact ⟨⟨hstep,(h.partition _).mp ⟨j,hm⟩⟩,h.roles j _ hm,h.masses j _ hm⟩
  · intro W hw s k hk hy
    obtain ⟨j,hj⟩ := (h.partition _).mpr hy.2
    exact ⟨j,(h.has_iff hw hk).mpr ⟨hy.1,hj⟩⟩
  · intro W hw s k hk i j hi hj
    by_contra he
    exact disjoint_left.mp (h.disjoint he) ((h.has_iff hw hk).mp hi).2
      ((h.has_iff hw hk).mp hj).2

end Cells
end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.Cells.mem_slots
#print axioms NTL157.GridLine.Design.Cells.Exact.has_iff
#print axioms NTL157.GridLine.Design.Cells.Exact.runs_exact
