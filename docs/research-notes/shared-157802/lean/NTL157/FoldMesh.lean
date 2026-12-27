import NTL157.FoldAnalytic
import NTL157.FoldScore

/-! A slope partition with a common integer denominator. The strip and
shared branches contribute in identical units. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

abbrev Values := Fin 3 → ℕ

def units (d : ℕ) (a : Values) : Wts := fun i => amount d (a i)

inductive Mesh (D : Shape) (v : Table.Role) (c : Chart) (d : ℕ) : ℝ → ℝ → Values → Prop
  | priced {A : Shape} {G : Rows} {g m k h : ℕ} {L R l r : ℝ} {B : Vectors} {U : Ends}
      (len : r-l = (h:ℝ)/d) (lift : Lift A D G g) (seg : Segment L R l r k m)
      (roles : Roles A v c L R B) (tot : Total D v c l r U) :
      Mesh D v c d l r (fun i => h * charge (measured v B G g m k U) i)
  | strip {l r : ℝ} {a h : ℕ} (lt : l < r) (len : r-l = (h:ℝ)/d) (hc : Strip D v c l r a) :
      Mesh D v c d l r (fun _ => h * (3*a^2))
  | split {l x r : ℝ} {p q : Values} (first : Mesh D v c d l x p) (second : Mesh D v c d x r q) :
      Mesh D v c d l r (fun i => p i+q i)

theorem mesh_sound {D : Shape} {v : Table.Role} {c : Chart} {d : ℕ} {w : Wts} {z : ℝ × ℝ}
    {l r : ℝ} {p : Values} (hp : Pivot D v w z) (h : Mesh D v c d l r p) :
    Bins (roleEnergy v (fixed.J actual z c)) l r (blend w (units d p)) := by
  induction h with
  | @priced A G g m k h L R l r B U len lift seg roles tot =>
    have hb := assembled_bin hp lift seg roles tot
    have eq (E : Ends) : bill l r E = units d (fun i => h * charge E i) :=
      funext (bill_eq len E)
    rw [eq] at hb
    exact hb
  | strip lt len hc =>
    simp only [blend,units,← sum_mul,hp.simple.2,one_mul,← strip_eq len]
    exact capped_bin hp lt hc
  | split _ _ ih₁ ih₂ =>
    exact Bins.split ih₁ ih₂ (by simp only [blend,units,amount_add,mul_add,sum_add_distrib,le_refl])

theorem mesh_plane (D : Shape) (v : Table.Role) (d : ℕ) (q : Chart → Values)
    (hm : ∀ c, Mesh D v c d 0 1 (q c)) :
    Plane D v (units d (fun i => ∑ c, q c i)) := by
  intro w hw z he hz hr hv
  have hp : Pivot D v w z := ⟨hw,he,hz,hr,hv⟩
  refine ⟨fun c => blend w (units d (q c)),fun c => mesh_sound hp (hm c),?_⟩
  unfold blend units amount
  rw [sum_comm]
  simp only [Nat.cast_sum,div_eq_mul_inv,sum_mul,mul_sum,le_refl]

end NTL157.Fold

#print axioms NTL157.Fold.mesh_sound
#print axioms NTL157.Fold.mesh_plane
