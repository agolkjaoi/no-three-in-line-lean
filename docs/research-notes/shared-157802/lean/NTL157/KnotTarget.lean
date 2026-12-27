import NTL157.KnotData
import NTL157.KnotVerify
import NTL157.AngleCover

/-! A concrete density witness. Neither the mass floor nor the continuum
line-load test is a hypothesis of the remaining implication. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

def actual : Density := table words actual_checks

theorem actual_mass : ∑ i, actual.g i = tableMass*25600 := by
  change (∑ i, (decode words i : ℝ) / 1000000000000) = _
  simp only [div_eq_mul_inv,← sum_mul,← Nat.cast_sum,exact_sum words actual_checks]
  norm_num [mass,tableMass]

theorem actual_chords : actual.Chords := table_chords words actual_checks

variable {u w m : ℕ} (P : Plan u) (d : Fin w → Wall)

theorem target_of_plan (hf : P.full actual d) (hp : P.priced actual) : Target157802 :=
  P.target actual actual_chords d hf hp

theorem target_of_cover (hf : P.full actual d) (T : Fin m → Tile)
    (h : P.covers T) (hc : ∀ k, (T k).encloses P actual)
    (hp : ∀ k, (T k).passes) : Target157802 :=
  target_of_tiles actual actual_chords P d hf T h hc hp

end NTL157.Knot

#print axioms NTL157.Knot.actual_mass
#print axioms NTL157.Knot.actual_chords
#print axioms NTL157.Knot.target_of_plan
#print axioms NTL157.Knot.target_of_cover
