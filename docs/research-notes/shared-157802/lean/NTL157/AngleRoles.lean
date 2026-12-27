import NTL157.AnglePrice

/-! Aggregate chords by role at an interior slope. An upper bound
for each weighted role chord transfers the full coefficient matrix,
including the cushion for the angular slack. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Tune Finset

variable {n u : ℕ}

def roleEnergy (r : Table.Role) (J : Table.Role → ℝ → ℝ) (t : ℝ) :=
  ∑ i, ∑ j, Table.coeff r i j * (J i t * J j t)

private theorem by_role (v : Pieces u) (f : Fin u → Fin u → ℝ) :
    (∑ i, ∑ j, f i j) = ∑ x, ∑ y,
      ∑ i ∈ univ.filter (fun i => v.role i = x),
      ∑ j ∈ univ.filter (fun j => v.role j = y), f i j := by
  rw [← sum_fiberwise_of_maps_to (t := univ) (g := v.role) (fun _ _ => mem_univ _)]
  refine sum_congr rfl fun x _ => ?_
  rw [sum_comm (s := (univ : Finset Table.Role))]
  refine sum_congr rfl fun i _ => ?_
  exact (sum_fiberwise_of_maps_to (t := univ) (g := v.role)
    (fun _ _ => mem_univ _) (f i)).symm

theorem role_identity (a : Density) (v : Pieces u) (S : Fin u → Sheet n)
    (r : Table.Role) (t : ℝ) :
    energy a v S (Table.coeff r) t =
      roleEnergy r (fun j t =>
        ∑ i ∈ univ.filter (fun i => v.role i = j), a.g (v.cell i)*(S i).chord t) t := by
  rw [energy, by_role v, roleEnergy]
  refine sum_congr rfl fun x _ => sum_congr rfl fun y _ => ?_
  rw [sum_mul,mul_sum]
  refine sum_congr rfl fun i hi => ?_
  rw [mul_sum,mul_sum]
  refine sum_congr rfl fun j hj => ?_
  rw [(mem_filter.mp hi).2,(mem_filter.mp hj).2]
  ring

theorem role_bound (a : Density) (v : Pieces u) (S : Fin u → Sheet n)
    (r : Table.Role) (J : Table.Role → ℝ → ℝ) {t : ℝ} (hl : 0 < t) (hr : t < 1)
    (h : ∀ j, (∑ i ∈ univ.filter (fun i => v.role i = j),
      a.g (v.cell i)*(S i).chord t) ≤ J j t) :
    energy a v S (Table.coeff r) t ≤ roleEnergy r J t := by
  have hp (j : Table.Role) :
      0 ≤ ∑ i ∈ univ.filter (fun i => v.role i = j), a.g (v.cell i)*(S i).chord t :=
    sum_nonneg fun i _ => mul_nonneg (a.nonneg _) ((S i).nn t hl hr)
  rw [role_identity]
  unfold roleEnergy
  refine sum_le_sum fun i _ => sum_le_sum fun j _ => ?_
  exact mul_le_mul_of_nonneg_left (mul_le_mul (h i) (h j) (hp j) ((hp i).trans (h i)))
    (by unfold Table.coeff; positivity)

end NTL157.Angle

#print axioms NTL157.Angle.role_identity
#print axioms NTL157.Angle.role_bound
