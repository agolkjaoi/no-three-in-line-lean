import NTL157.FoldBase

/-! A parent plane can bound the child even when one of its own vertex
costs exceeds the threshold. Restrict it first, then test the new vertices. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Angle Knot Mirror Finset

def Plane (D : Shape) (v : Table.Role) (p : Wts) : Prop :=
  ∀ w : Wts, Simplex w → ∀ z, D.atW w = z → interior z →
    (∃ i, estate fixed.v i z) → fixed.role z = v →
      ∃ C : Chart → ℝ, (∀ c, Bins (roleEnergy v (fixed.J actual z c)) 0 1 (C c)) ∧
        ∑ c, C c ≤ blend w p

theorem plane_tile (D : Shape) (v : Table.Role) (p : Wts) (hp : Plane D v p)
    (ht : ∀ i, p i ≤ 2*Slack.Q0*Table.alpha v) :
    ∃ q : Fin 3 → Fin 3 → ℝ, (D.tile v q).encloses fixed actual ∧
      (D.tile v q).passes := by
  refine ⟨fun i _ => p i,?_,?_⟩
  · intro b hb hs z he hz hr hv
    obtain ⟨C,hC,hbnd⟩ := hp b ⟨hb,hs⟩ z he hz hr hv
    exact ⟨C,hC,hbnd.trans_eq (linear_as_pair hs p)⟩
  · intro i j _
    exact (add_le_add (ht i) (ht j)).trans_eq (two_mul _).symm

theorem plane_mono (D : Shape) (v : Table.Role) (p q : Wts) (hp : Plane D v p)
    (h : ∀ i, p i ≤ q i) : Plane D v q := by
  intro w hw z he hz hr hv
  obtain ⟨C,hC,hbnd⟩ := hp w hw z he hz hr hv
  exact ⟨C,hC,hbnd.trans (sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (h i) (hw.1 i))⟩

/-- Coordinates of a child point relative to its parent. -/
def liftW (w : Wts) (B : Fin 3 → Wts) : Wts := fun j => ∑ i, w i*B i j

theorem lift_simplex (w : Wts) (hw : Simplex w) (B : Fin 3 → Wts)
    (hb : ∀ i, Simplex (B i)) : Simplex (liftW w B) := by
  refine ⟨fun j => sum_nonneg fun i _ => mul_nonneg (hw.1 i) ((hb i).1 j),?_⟩
  unfold liftW
  rw [sum_comm]
  simp only [← mul_sum,fun i => (hb i).2,mul_one,hw.2]

theorem lift_blend (w : Wts) (B : Fin 3 → Wts) (x : Wts) :
    blend (liftW w B) x = blend w (fun i => blend (B i) x) := by
  unfold liftW blend
  simp only [sum_mul,mul_sum,mul_assoc]
  rw [sum_comm]

theorem lift_point (D A : Shape) (w : Wts) (B : Fin 3 → Wts)
    (he : ∀ i, D.atW (B i) = A.vertex i) : D.atW (liftW w B) = A.atW w := by
  have hx (i) : blend (B i) D.x = A.x i := congrArg Prod.fst (he i)
  have hy (i) : blend (B i) D.y = A.y i := congrArg Prod.snd (he i)
  simp only [Shape.atW,lift_blend,hx,hy]

theorem plane_restrict (D A : Shape) (v : Table.Role) (p : Wts) (hp : Plane D v p)
    (B : Fin 3 → Wts) (hb : ∀ i, Simplex (B i)) (he : ∀ i, D.atW (B i) = A.vertex i) :
    Plane A v (fun i => blend (B i) p) := by
  intro w hw z he' hz hr hv
  obtain ⟨C,hC,hbnd⟩ := hp _ (lift_simplex w hw B hb) z
    ((lift_point D A w B he).trans he') hz hr hv
  exact ⟨C,hC,hbnd.trans_eq (lift_blend w B p)⟩

theorem row_simplex (G : Rows) (g : ℕ) (hg : 0 < g) (i : Fin 3)
    (h : ∑ j, G i j = g) : Simplex (row G g i) := by
  refine ⟨fun j => div_nonneg (Nat.cast_nonneg _) (Nat.cast_nonneg _),?_⟩
  have hg' : (0:ℝ) < g := by exact_mod_cast hg
  simp only [row,div_eq_mul_inv,← sum_mul,← Nat.cast_sum,h]
  exact mul_inv_cancel₀ hg'.ne'

def childRow (j : Fin 4) (i : Fin 3) : Wts := fun k =>
  childCoord (fun m => if m.val = k.val then 1 else 0) j i

theorem child_row_simplex (j : Fin 4) (i : Fin 3) : Simplex (childRow j i) := by
  constructor
  · intro k
    fin_cases j <;> fin_cases i <;> fin_cases k <;>
      norm_num [childRow,childCoord,coord3]
  · rw [Fin.sum_univ_three]
    fin_cases j <;> fin_cases i <;> norm_num [childRow,childCoord,coord3]

theorem child_row_blend (p : Wts) (j : Fin 4) (i : Fin 3) :
    blend (childRow j i) p = childCoord p j i := by
  rw [blend_three]
  fin_cases j <;> fin_cases i <;> norm_num [childRow,childCoord,coord3] <;> ring

theorem plane_child (D : Shape) (v : Table.Role) (p : Wts) (hp : Plane D v p)
    (j : Fin 4) : Plane (child D j) v (childCoord p j) := by
  have he (i) : D.atW (childRow j i) = (child D j).vertex i :=
    Prod.ext (child_row_blend D.x j i) (child_row_blend D.y j i)
  have h := plane_restrict _ _ v p hp _ (child_row_simplex j) he
  simpa only [child_row_blend] using h

end NTL157.Fold

#print axioms NTL157.Fold.plane_tile
#print axioms NTL157.Fold.plane_mono
#print axioms NTL157.Fold.lift_simplex
#print axioms NTL157.Fold.lift_blend
#print axioms NTL157.Fold.lift_point
#print axioms NTL157.Fold.plane_restrict
#print axioms NTL157.Fold.row_simplex
#print axioms NTL157.Fold.child_row_simplex
#print axioms NTL157.Fold.child_row_blend
#print axioms NTL157.Fold.plane_child
