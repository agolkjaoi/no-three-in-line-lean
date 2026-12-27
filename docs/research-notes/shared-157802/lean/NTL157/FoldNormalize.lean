import NTL157.FoldMesh

/-! The verifier compares normalized scores. Undoing that normalization
commutes with all four midpoint maps, even for a failing parent. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

def normal (v : Table.Role) (x : ℝ) : ℝ := 1 - Table.alpha v + x / (2*Slack.Q0)

def raw (v : Table.Role) (p : Wts) : Wts :=
  fun i => (p i - (1 - Table.alpha v)) * (2*Slack.Q0)

theorem raw_normal (v : Table.Role) (p : Wts) :
    raw v (fun i => normal v (p i)) = p := by
  have h : 2*Slack.Q0 ≠ 0 := by norm_num [Slack.Q0]
  funext i
  simp only [raw,normal,add_sub_cancel_left,div_mul_cancel₀ _ h]

theorem raw_le (v : Table.Role) (p q : Wts) (h : ∀ i, p i ≤ q i) :
    ∀ i, raw v p i ≤ raw v q i := by
  intro i
  exact mul_le_mul_of_nonneg_right (sub_le_sub_right (h i) _) (by norm_num [Slack.Q0])

theorem raw_pass (v : Table.Role) (p : Wts) (h : ∀ i, p i ≤ 1) :
    ∀ i, raw v p i ≤ 2*Slack.Q0*Table.alpha v := by
  intro i
  have he := raw_le v p (fun _ => 1) h i
  exact he.trans_eq (by unfold raw; ring)

theorem raw_child (v : Table.Role) (p : Wts) (j : Fin 4) :
    raw v (childCoord p j) = childCoord (raw v p) j := by
  funext i
  fin_cases j <;> fin_cases i <;> norm_num [raw,childCoord,coord3] <;> ring

theorem normal_late (v : Table.Role) (hv : 18 ≤ v.val) (d n : ℕ) :
    normal v (amount d n) =
      2*(Table.width v:ℝ)/10^12 + (n:ℝ)/(d*10^12)/(314159265358979 / 10^14 : ℝ)^2 := by
  have hm : Table.modulus v = Table.width v := by
    unfold Table.modulus Table.width
    rw [if_neg (by omega)]
  unfold normal amount Slack.Q0 Table.alpha
  rw [hm]
  simp only [div_eq_mul_inv,mul_inv_rev]
  ring

end NTL157.Fold

#print axioms NTL157.Fold.raw_normal
#print axioms NTL157.Fold.raw_le
#print axioms NTL157.Fold.raw_pass
#print axioms NTL157.Fold.raw_child
#print axioms NTL157.Fold.normal_late
