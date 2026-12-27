import NTL157.KnotZone
import NTL157.KnotPredecessors
import NTL157.KnotDisjoint

/-! Bound the sum over the 21 roles using just one span on each triangle.
The four clock bands have disjoint convex sections, even at time ties. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

def total (a : Density) (U : Grid 160 → Bool → Set (ℝ × ℝ)) (z : ℝ × ℝ) (c : Chart) (t : ℝ) :=
  ∑ i, ∑ s, a.g i * spanLength z c (U i s) t

variable (a : Density) (F : Fields) (z : ℝ × ℝ) (c : Chart) (t : ℝ)

theorem total_le (U : Grid 160 → Bool → Set (ℝ × ℝ)) (hbox : ∀ i s, boxed (U i s))
    (hu : ∀ i s j, sectionOf a F i s j z ⊆ U i s) :
    (∑ r, (schedule a F).J a z c r t) ≤ total a U z c t := by
  rw [role_total, ← Equiv.sum_comp orderPieces, Fintype.sum_prod_type]
  refine sum_le_sum fun i _ => ?_
  rw [Fintype.sum_prod_type]
  refine sum_le_sum fun s _ => ?_
  have he (j : Fin 4) : (schedule a F).v.cell (orderPieces (i,s,j)) = i := by
    simp only [schedule,makePlan_v,pieces,Equiv.symm_apply_apply]
  simp only [he,← mul_sum]
  exact mul_le_mul_of_nonneg_left
    (sum_span z c t (fun j => sectionOf a F i s j z) (U i s) (hbox i s)
      (fun _ => zone_convex _ _ _) (hu i s) (fun j k h => separate a F i s j z k h))
    (a.nonneg i)

theorem large_total (hf : Aligned F) (ha : (schedule a F).phase z = 1)
    (hv : cut 0 ≤ (schedule a F).value z) :
    (∑ r, (schedule a F).J a z c r t) ≤
      total a (fun i s => largeZone F i s ((schedule a F).value z)) z c t :=
  total_le a F z c t _ (fun _ _ _ hw => ⟨hw.1,hw.2.1⟩)
    (fun i s j => large_contains a F i s j z hf ha hv)

theorem small_total (ha : (schedule a F).phase z = 0) :
    (∑ r, (schedule a F).J a z c r t) ≤
      total a (fun i s => smallZone F i s ((schedule a F).value z)) z c t :=
  total_le a F z c t _ (fun _ _ _ hw => ⟨hw.1,hw.2.1⟩)
    (fun i s j => small_contains a F i s j z ha)

end NTL157.Knot

#print axioms NTL157.Knot.total_le
#print axioms NTL157.Knot.large_total
#print axioms NTL157.Knot.small_total
