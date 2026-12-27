import NTL157.MirrorBand

/-! A closed triangle encoded by three unit-square coordinates. We allow
degenerate triangles. The barycentric data are used again in the cost test. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

structure Shape where
  x : Fin 3 → ℝ
  y : Fin 3 → ℝ

def Shape.atW (D : Shape) (b : Fin 3 → ℝ) : ℝ × ℝ := (blend b D.x,blend b D.y)

def Shape.vertex (D : Shape) (i : Fin 3) := (D.x i,D.y i)

def Simplex (b : Fin 3 → ℝ) := (∀ i, 0 ≤ b i) ∧ ∑ i, b i = 1

def Shape.has (D : Shape) (z : ℝ × ℝ) := ∃ b, Simplex b ∧ D.atW b = z

def Shape.tile (D : Shape) (v : Table.Role) (q : Fin 3 → Fin 3 → ℝ) : Tile :=
  ⟨D.x,D.y,v,q⟩

theorem tile_point (D : Shape) (v : Table.Role) (q : Fin 3 → Fin 3 → ℝ) (b : Fin 3 → ℝ) :
    (D.tile v q).atWeights b = D.atW b := rfl

theorem blend_three (a w : Fin 3 → ℝ) :
    blend w a = w 0*a 0+w 1*a 1+w 2*a 2 := by
  rw [blend,Fin.sum_univ_three]

end NTL157.Mirror

#print axioms NTL157.Mirror.tile_point
#print axioms NTL157.Mirror.blend_three
