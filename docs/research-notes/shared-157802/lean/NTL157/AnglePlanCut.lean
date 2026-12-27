import NTL157.AnglePlan

/-! One normalized predecessor set works for every grid. The final
coordinate comparisons are unchanged by the positive scaling and the
half-cell translation, even when both affine clock keys tie. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine Tune GridLine.Design

variable {n u : ℕ}

def Plan.zone (P : Plan u) (z : ℝ × ℝ) (i : Fin u) : Set (ℝ × ℝ) :=
  {w | w.1 ∈ Set.Icc (0:ℝ) 1 ∧ w.2 ∈ Set.Icc (0:ℝ) 1 ∧ estate P.v i w ∧
    (evalKey (P.v.phase i) w < P.phase z ∨
      (evalKey (P.v.phase i) w = P.phase z ∧
        (evalKey (P.v.value i) w < P.value z ∨
          (evalKey (P.v.value i) w = P.value z ∧
            (w.1 < z.1 ∨ (w.1 = z.1 ∧ w.2 < z.2))))))}

theorem Plan.poly_eq (P : Plan u) (x : Grid n) (i : Fin u) :
    poly (P.picture n) (liftPieces n P.v) x i = P.zone (mid x) i := by
  have hn : 0 < n := Nat.zero_lt_of_lt x.1.isLt
  have hp : 0 < (n:ℝ) := Nat.cast_pos.mpr hn
  have lt (k : Fin n) (t : ℝ) : (n:ℝ)*t - 1/2 < k.val ↔ t < centre k := by
    rw [centre, lt_div_iff₀ hp, mul_comm t, sub_lt_iff_lt_add]
  have eq (k : Fin n) (t : ℝ) : (n:ℝ)*t - 1/2 = k.val ↔ t = centre k := by
    rw [centre, eq_div_iff hp.ne', mul_comm t, sub_eq_iff_eq_add]
  ext w
  simp only [poly,zone,Set.mem_setOf_eq,lift_faces hn]
  simp only [clockKeys,clockTime,cutPrior,liftPieces,picture,lift_eval hn,and_false,or_false]
  simp only [extendKey,zero_mul,one_mul,zero_add,add_zero,lt,eq,mid]

end NTL157.Angle

#print axioms NTL157.Angle.Plan.poly_eq
