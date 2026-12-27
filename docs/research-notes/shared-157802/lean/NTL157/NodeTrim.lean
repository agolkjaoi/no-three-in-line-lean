import NTL157.NodeAxis

/-! For an open transverse pixel, use floor(left/d) and floor((right-1)/d).
The claim is valid also for negative coordinates and exact edge contacts. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

theorem floor_lt {d : ℤ} (hd : 0 < d) (x i : ℤ) : x / d ≤ i ↔ x < d*(i+1) := by
  have he := Int.emod_add_mul_ediv x d
  have h₀ := Int.emod_nonneg x hd.ne'
  have h₁ := Int.emod_lt_of_pos x hd
  constructor
  · intro hi
    have hk := mul_le_mul_of_nonneg_left hi hd.le
    linarith only [he,h₁,hk]
  · intro hx
    by_contra! h
    have hk := mul_le_mul_of_nonneg_left (show i+1 ≤ x/d by omega) hd.le
    linarith only [he,h₀,hk,hx]

theorem floor_open {d : ℤ} (hd : 0 < d) (L R i : ℤ) :
    (L < d*(i+1) ∧ d*i < R) ↔ (L/d ≤ i ∧ i ≤ (R-1)/d) := by
  rw [← floor_lt hd]
  have h := floor_lt hd (R-1) (i-1)
  rw [sub_add_cancel] at h
  omega

theorem trim_subset {d L R i : ℤ} (hd : 0 < d) (h : L/d ≤ i ∧ i ≤ (R-1)/d) :
    (L-1)/d ≤ i ∧ i ≤ R/d := by
  obtain ⟨hl,hr⟩ := (floor_open hd L R i).mpr h
  have e := floor_open hd (L-1) (R+1) i
  rw [show R+1-1 = R by omega] at e
  exact e.mp ⟨by omega,by omega⟩

def Bracket (D : Shape) (c : Chart) (l r : ℝ) (p : Grid 160) (d L R : ℤ) : Prop :=
  ∀ a e b, (L:ℝ) ≤ (d:ℝ)*160*windowValue D c l r p a e b ∧
    (d:ℝ)*160*windowValue D c l r p a e b ≤ R

theorem hit_trim {D : Shape} {c : Chart} {l r : ℝ} {p : Grid 160} {d L R : ℤ}
    (hd : 0 < d) (hb : Bracket D c l r p d L R) (h : Hit D c l r p) :
    L/d ≤ ((minorIndex c p).val:ℤ) ∧ ((minorIndex c p).val:ℤ) ≤ (R-1)/d := by
  obtain ⟨⟨a,e,b,h₀⟩,⟨a',e',b',h₁⟩⟩ := h
  have hd' : (0:ℝ) < d := by exact_mod_cast hd
  have hp : (0:ℝ) < d*160 := by positivity
  have hl := (hb a e b).1.trans_lt (mul_lt_mul_of_pos_left h₀ hp)
  have hr := (mul_lt_mul_of_pos_left h₁ hp).trans_le (hb a' e' b').2
  simp only [slabEdge,if_true,Bool.false_eq_true,if_false] at hl hr
  apply (floor_open hd _ _ _).mp
  constructor
  · have he : (L:ℝ) < (d:ℝ)*((minorIndex c p).val+1) := by linarith only [hl]
    exact_mod_cast he
  · have he : (d:ℝ)*(minorIndex c p).val < (R:ℝ) := by linarith only [hr]
    exact_mod_cast he


theorem trim_axis {D : Shape} {v : Table.Role} {c : Chart} {l r L R H : ℝ} {b : ℕ}
    {i : Grid 160} {s : Bool} (root : WithinRoot D i s) (late : 18 ≤ v.val)
    (lo : L ≤ l) (hi : r ≤ R) (clock : ∀ a, evalKey (rootClock i s v) (D.vertex a) ≤ H)
    (M : Fin 160 → ℝ) (hn : ∀ j, 0 ≤ M j) (d : ℤ) (hd : 0 < d)
    (A B : Fin 160 → ℤ)
    (hb : ∀ p, Bracket D c L R p d (A (majorIndex c p)) (B (majorIndex c p)))
    (test : ∀ p, A (majorIndex c p)/d ≤ ((minorIndex c p).val:ℤ) →
      ((minorIndex c p).val:ℤ) ≤ (B (majorIndex c p)-1)/d →
      minS p < H → actual.g p ≤ M (majorIndex c p))
    (cost : (∑ j, M j) / 160 ≤ (b:ℝ)/Fold.ticks) : Axis D v c l r b := by
  refine Axis.test root late lo hi clock M hn ?_ cost
  intro p ht
  obtain ⟨ha,hb'⟩ := hit_trim hd (hb p) ht
  exact test p ha hb'

end NTL157.Node

#print axioms NTL157.Node.floor_lt
#print axioms NTL157.Node.floor_open
#print axioms NTL157.Node.trim_subset
#print axioms NTL157.Node.hit_trim
#print axioms NTL157.Node.trim_axis
