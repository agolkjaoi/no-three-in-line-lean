import NTL157.FoldInteger
import NTL157.FoldRoute

/-! Direct integer accumulation. Compare one upper-triangular maximum
across the entire slope partition, with the width of each bin included. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

abbrev Counts := Fin 3 → Fin 3 → ℕ

def directAmount (d n : ℕ) := (n:ℝ)/(d*6*10^12*Table.F)

inductive Tally (D : Shape) (v : Table.Role) (c : Chart) (d : ℕ) : ℝ → ℝ → Counts → Prop
  | leaf {l r : ℝ} {h : ℕ} {B : Vectors} (lt : l < r) (len : r-l = (h:ℝ)/d)
      (roles : Roles D v c l r B) : Tally D v c d l r (fun i j => h * entry v B i j)
  | split {l x r : ℝ} {A B : Counts} (left : Tally D v c d l x A) (right : Tally D v c d x r B) :
      Tally D v c d l r (fun i j => A i j + B i j)

theorem tally_sound {D : Shape} {v : Table.Role} {c : Chart} {d : ℕ} {l r : ℝ} {p : Counts}
    (h : Tally D v c d l r p) :
    Plain D v c l r (fun i j => directAmount d (p i j)) ∧ ∀ i j, p i j = p j i := by
  induction h with
  | @leaf l r h B lt len roles =>
    constructor
    · have he : directBill v l r B = fun i j => directAmount d (h * entry v B i j) :=
        funext fun i => funext (entry_eq len v B i)
      rw [← he]
      exact Plain.leaf lt roles
    · intro i j
      exact congrArg (h * ·) (entry_symm v B i j)
  | split _ _ ih₁ ih₂ =>
    constructor
    · have he (x y : ℕ) : directAmount d (x + y) = directAmount d x + directAmount d y := by
        rw [directAmount,Nat.cast_add,add_div]
        rfl
      simp only [he]
      exact Plain.split ih₁.1 ih₂.1
    · intro i j
      exact congrArg₂ Nat.add (ih₁.2 i j) (ih₂.2 i j)

theorem direct_report {D : Shape} {v : Table.Role} {d n : ℕ} {q : Chart → Counts}
    (h : ∀ c, Tally D v c d 0 1 (q c)) (hmax : ∀ i j, i ≤ j → (∑ c, q c i j) ≤ n) :
    Report D v (fun _ => normal v (directAmount d n)) := by
  refine Report.direct (fun c => (tally_sound (h c)).1) ?_
  intro i j hij
  have he : (∑ c, directAmount d (q c j i)) = ∑ c, directAmount d (q c i j) :=
    sum_congr rfl fun c _ => congrArg _ ((tally_sound (h c)).2 j i)
  rw [he,← two_mul]
  refine mul_le_mul_of_nonneg_left ?_ (by norm_num)
  unfold directAmount
  simp only [div_eq_mul_inv,← sum_mul,← Nat.cast_sum]
  exact mul_le_mul_of_nonneg_right (by exact_mod_cast hmax i j hij) (by positivity)

theorem normal_direct (v : Table.Role) (d n : ℕ) :
    normal v (directAmount d n) =
      ((Table.modulus v:ℝ) + Table.width v)/10^12 +
        3*((n:ℝ)/d)/(6*10^12*6*10^12)/(314159265358979 / 10^14 : ℝ)^2 := by
  unfold normal directAmount Slack.Q0 Table.alpha Table.F
  simp only [div_eq_mul_inv,mul_inv_rev]
  push_cast
  ring

end NTL157.Fold

#print axioms NTL157.Fold.tally_sound
#print axioms NTL157.Fold.direct_report
#print axioms NTL157.Fold.normal_direct
