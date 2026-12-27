import NTL157.FoldAnalytic

/-! Real-valued sheets of endpoints. The bounds are uniform over all
permitted pivots and all slopes in the open bin. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

abbrev Sheet := Fin 3 → Fin 2 → ℝ

def surface (w : Wts) (u : ℝ) (E : Sheet) := blend w (fun i => mix u (E i 0) (E i 1))

def Box (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ)
    (region : ℝ × ℝ → Set (ℝ × ℝ)) (E : Sheet) : Prop :=
  ∀ w z, Fold.Pivot D v w z → ∀ t, l < t → t < r →
    spanLength z c (region z) t ≤ surface w (unitAt l r t) E

theorem surface_mix (w : Wts) (u : ℝ) (E : Sheet) :
    surface w u E = mix u (blend w (fun i => E i 0)) (blend w (fun i => E i 1)) := by
  unfold surface mix blend
  simp only [mul_sum,mul_add,← sum_add_distrib]
  exact sum_congr rfl fun i _ => by ring

theorem surface_mono (w : Wts) (hw : Simplex w) {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1)
    {A B : Sheet} (h : ∀ i e, A i e ≤ B i e) : surface w u A ≤ surface w u B := by
  unfold surface blend
  refine sum_le_sum fun i _ => mul_le_mul_of_nonneg_left ?_ (hw.1 i)
  exact add_le_add (mul_le_mul_of_nonneg_left (h i 0) (sub_nonneg.mpr hu'))
    (mul_le_mul_of_nonneg_left (h i 1) hu)

end NTL157.Node

#print axioms NTL157.Node.surface_mix
#print axioms NTL157.Node.surface_mono
