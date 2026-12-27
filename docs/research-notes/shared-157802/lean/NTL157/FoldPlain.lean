import NTL157.FoldGeometry
import NTL157.FoldDirect

/-! The direct branch sums the full quadratic forms before testing
six symmetric coefficients. A constant plane records the resulting maximum. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

inductive Plain (D : Shape) (v : Table.Role) (c : Chart) : ℝ → ℝ → Matrix3 → Prop
  | leaf {l r : ℝ} {B : Vectors} (lt : l < r) (h : Roles D v c l r B) :
      Plain D v c l r (directBill v l r B)
  | split {l x r : ℝ} {A B : Matrix3} (left : Plain D v c l x A) (right : Plain D v c x r B) :
      Plain D v c l r (fun i j => A i j + B i j)

theorem plain_sound {D : Shape} {v : Table.Role} {c : Chart} {w : Wts} {z : ℝ × ℝ}
    {l r : ℝ} {Q : Matrix3} (hp : Pivot D v w z) (h : Plain D v c l r Q) :
    Bins (roleEnergy v (fixed.J actual z c)) l r (matrixValue w Q) := by
  induction h with
  | leaf lt h =>
    exact direct_cost v _ _ _ lt w _ (fun t _ _ i => fixed.J_nn actual z c i t) (h w z hp)
  | split _ _ ih₁ ih₂ =>
    exact Bins.split ih₁ ih₂ (by simp only [matrixValue,mul_add,sum_add_distrib,le_refl])

def six (q : Chart → Matrix3) (u : ℝ) : Prop :=
  ∀ i j, i ≤ j → (∑ c, q c i j) + (∑ c, q c j i) ≤ 2*u

theorem plain_plane (D : Shape) (v : Table.Role) (q : Chart → Matrix3) (u : ℝ)
    (h : ∀ c, Plain D v c 0 1 (q c)) (cap : six q u) : Plane D v (fun _ => u) := by
  intro w hw z he hz hr hv
  have hp : Pivot D v w z := ⟨hw,he,hz,hr,hv⟩
  refine ⟨fun c => matrixValue w (q c),fun c => plain_sound hp (h c),?_⟩
  rw [← matrix_sum]
  simp only [blend,← sum_mul,hw.2,one_mul]
  exact triangle_six hw.1 hw.2 _ cap

end NTL157.Fold

#print axioms NTL157.Fold.plain_sound
#print axioms NTL157.Fold.plain_plane
