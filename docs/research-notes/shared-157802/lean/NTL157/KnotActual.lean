import NTL157.KnotTarget
import NTL157.KnotWalls

/-! Only the angular enclosure remains as an input. The table and the
clock are concrete, including at all boundaries retained by the plan. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

def fixed : Plan count := schedule actual fields

theorem actual_full :
    ∃ d : Fin (Fintype.card WallId) → Wall, fixed.full actual d :=
  full actual fields

theorem target_of_prices (h : fixed.priced actual) : Target157802 := by
  obtain ⟨d,hf⟩ := actual_full
  exact target_of_plan fixed d hf h

theorem target_of_triangles {m : ℕ} (T : Fin m → Tile) (h : fixed.covers T)
    (he : ∀ k, (T k).encloses fixed actual) (hp : ∀ k, (T k).passes) : Target157802 :=
  target_of_prices (fixed.from_tiles actual T h he hp)

theorem target_of_clocks (F : Fields) (h : (schedule actual F).priced actual) :
    Target157802 := by
  obtain ⟨d,hf⟩ := full actual F
  exact target_of_plan _ d hf h

end NTL157.Knot

#print axioms NTL157.Knot.actual_full
#print axioms NTL157.Knot.target_of_prices
#print axioms NTL157.Knot.target_of_triangles
#print axioms NTL157.Knot.target_of_clocks
