import NTL157.FoldPlane
import NTL157.FoldCost

/-! Pulling an enclosure on a parent triangle and a coarse slope interval
back to a child and one subinterval, using exact affine identities. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

structure Pivot (D : Shape) (v : Table.Role) (w : Wts) (z : ℝ × ℝ) : Prop where
  simple : Simplex w
  point : D.atW w = z
  inside : interior z
  supported : ∃ i, estate fixed.v i z
  role : fixed.role z = v

def Roles (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (B : Vectors) : Prop :=
  ∀ w z, Pivot D v w z → ∀ t, l < t → t < r →
    ∀ i, fixed.J actual z c i t ≤ fine w (unitAt l r t) (B i) / ticks

def Total (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (U : Ends) : Prop :=
  ∀ w z, Pivot D v w z → ∀ t, l < t → t < r →
    shared z c t ≤ fine w (unitAt l r t) U / ticks

structure Lift (A D : Shape) (G : Rows) (g : ℕ) : Prop where
  positive : 0 < g
  rows : ∀ a, ∑ i, G a i = g
  point : ∀ a, A.atW (row G g a) = D.vertex a

structure Segment (L R l r : ℝ) (k m : ℕ) : Prop where
  step : k < m
  sub : L ≤ l ∧ l < r ∧ r ≤ R
  left : l = mix (pos k m) L R
  right : r = mix (pos (k+1) m) L R

variable {A D : Shape} {G : Rows} {g k m : ℕ} {w : Wts} {v : Table.Role} {z : ℝ × ℝ}
    {L R l r : ℝ} {c : Chart} {B : Vectors}

theorem lift_pivot (h : Lift A D G g) (hp : Pivot D v w z) :
    Pivot A v (liftW w (row G g)) z :=
  ⟨lift_simplex w hp.simple _ (fun a => row_simplex _ _ h.positive a (h.rows a)),
   (lift_point _ _ _ _ h.point).trans hp.point,hp.inside,hp.supported,hp.role⟩

theorem unit_sub (h : Segment L R l r k m) (t : ℝ) :
    unitAt L R t = subpos k m (unitAt l r t) := by
  obtain ⟨hl,hm,hr⟩ := h.sub
  have ha := (sub_pos.mpr (hl.trans_lt (hm.trans_le hr))).ne'
  have hb := (sub_pos.mpr hm).ne'
  apply (div_eq_iff ha).mpr
  calc
    t-L = mix (unitAt l r t) l r - L := by
      unfold unitAt mix
      field_simp
      ring
    _ = _ := by
      generalize unitAt l r t = x
      rw [h.left,h.right]
      unfold subpos mix
      ring

theorem pull_roles (h : Lift A D G g) (hs : Segment L R l r k m)
    (ha : Roles A v c L R B) (hp : Pivot D v w z) (t : ℝ) (hl : l < t) (hr : t < r)
    (i : Table.Role) :
    fixed.J actual z c i t ≤ coarse w G g (subpos k m (unitAt l r t)) (B i) / ticks := by
  have he := ha _ _ (lift_pivot h hp) t (hs.sub.1.trans_lt hl) (hr.trans_le hs.sub.2.2) i
  rw [unit_sub hs,fine,lift_blend] at he
  exact he

end NTL157.Fold

#print axioms NTL157.Fold.lift_pivot
#print axioms NTL157.Fold.unit_sub
#print axioms NTL157.Fold.pull_roles
