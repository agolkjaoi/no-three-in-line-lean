import NTL157.NodeWall

/-! A late shared triangle has no contribution unless its cell minimum
lies strictly below the vertex cap. The two diagonal clock values differ,
and each has positive weight at every point of the open source triangle. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def cornerMin (f : List ℕ) (i : Grid 160) : ℝ :=
  let x := i.1.val
  let y := i.2.val
  min (min (tickAt f x y) (tickAt f (x+1) (y+1)))
    (min (tickAt f (x+1) y) (tickAt f x (y+1)))

def minS (i : Grid 160) : ℝ := cornerMin fields.S i

private theorem strict_three {a b c L u v : ℝ} (ha : L ≤ a) (hb : L ≤ b) (hc : L ≤ c)
    (hne : a ≠ c) (hu : 0 < u) (huv : u < v) (hv : v < 1) :
    L < (1-v)*a + (v-u)*b + u*c := by
  have h₁ := sub_pos.mpr hv
  have h₂ := mul_le_mul_of_nonneg_left hb (sub_nonneg.mpr huv.le)
  calc
    L = (1-v)*L + (v-u)*L + u*L := by ring
    _ < _ := by
      rcases ha.eq_or_lt with he|ht
      · have hh : L < c := lt_of_le_of_ne hc (fun h => hne (he.symm.trans h))
        exact add_lt_add_of_le_of_lt
          (add_le_add (mul_le_mul_of_nonneg_left ha h₁.le) h₂) (mul_lt_mul_of_pos_left hh hu)
      · exact add_lt_add_of_lt_of_le
          (add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left ht h₁) h₂)
          (mul_le_mul_of_nonneg_left hc hu.le)

theorem cornerMin_lt (f : List ℕ) (hf : Mirror.source f) (i : Grid 160) (s : Bool)
    (x : ℝ × ℝ) (hx : holds (triFaces i s) x) :
    cornerMin f i < evalKey (fieldKey f i s) x := by
  obtain ⟨hl,hr,hl',hr',hd⟩ := (tri_spec i s x).mp hx
  have he := diagonal_ne f hf i
  unfold cornerMin
  cases s with
  | false =>
    simp only [Bool.false_eq_true,if_false] at hd
    rw [field_lower]
    exact strict_three ((min_le_left _ _).trans (min_le_left _ _))
      ((min_le_right _ _).trans (min_le_left _ _))
      ((min_le_left _ _).trans (min_le_right _ _)) he
      (sub_pos.mpr hl') hd (by linarith only [hr])
  | true =>
    simp only [if_true] at hd
    rw [field_upper]
    exact strict_three ((min_le_left _ _).trans (min_le_left _ _))
      ((min_le_right _ _).trans (min_le_right _ _))
      ((min_le_left _ _).trans (min_le_right _ _)) he
      (sub_pos.mpr hl) hd (by linarith only [hr'])

theorem vertex_cap {D : Shape} {w : Wts} {z : ℝ × ℝ} {H : ℝ} (f : AffineKey)
    (hw : Simplex w) (hp : D.atW w = z) (hh : ∀ a, evalKey f (D.vertex a) ≤ H) :
    evalKey f z ≤ H := by
  rw [← hp,eval_atW D f w hw.2]
  calc
    _ ≤ ∑ i, w i * H :=
      sum_le_sum fun i _ => mul_le_mul_of_nonneg_left (hh i) (hw.1 i)
    _ = H := by rw [← sum_mul,hw.2,one_mul]

theorem shared_min {D : Shape} {v : Table.Role} {w : Wts} {z x : ℝ × ℝ} {q : Tri}
    {i : Grid 160} {s : Bool} {H : ℝ} (hv : 18 ≤ v.val) (h : WithinRoot D i s)
    (hp : Fold.Pivot D v w z) (hh : ∀ a, evalKey (rootClock i s v) (D.vertex a) ≤ H)
    (hx : x ∈ sharedZone v q z) : minS q.1 < H := by
  rw [sharedZone,if_neg (not_lt.mpr hv)] at hx
  have hs := cornerMin_lt fields.S (Or.inr (Or.inr rfl)) q.1 q.2 x hx.2.2.1
  have hcap := vertex_cap (rootClock i s v) hp.simple hp.point hh
  exact hs.trans_le (hx.2.2.2.trans ((pivot_clock h hp).trans_le hcap))

end NTL157.Node

#print axioms NTL157.Node.cornerMin_lt
#print axioms NTL157.Node.vertex_cap
#print axioms NTL157.Node.shared_min
