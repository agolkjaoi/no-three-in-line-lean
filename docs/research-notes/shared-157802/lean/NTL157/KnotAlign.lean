import NTL157.KnotFaces
import NTL157.KnotBands
import NTL157.KnotClock

/-! The first cut selects the same region for both interpolated fields.
Within a cell, either the fields agree at every corner or neither field
can drop below the threshold on either of the two triangles. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open NoThreeLine Angle

def Aligned (F : Fields) : Prop :=
  ∀ i s z, holds (triFaces i s) z →
    (evalKey (fieldKey F.T i s) z < cut 0 ↔ evalKey (fieldKey F.S i s) z < cut 0)

def Corners (F : Fields) : Prop :=
  ∀ i : Grid 160,
    (∀ dx dy : ℕ, dx ≤ 1 → dy ≤ 1 →
      tickAt F.T (i.1.val+dx) (i.2.val+dy) = tickAt F.S (i.1.val+dx) (i.2.val+dy)) ∨
    (∀ dx dy : ℕ, dx ≤ 1 → dy ≤ 1 →
      cut 0 ≤ tickAt F.T (i.1.val+dx) (i.2.val+dy) ∧
      cut 0 ≤ tickAt F.S (i.1.val+dx) (i.2.val+dy))

private theorem blend {a b c L u v : ℝ} (ha : L ≤ a) (hb : L ≤ b) (hc : L ≤ c)
    (hu : 0 ≤ u) (huv : u ≤ v) (hv : v ≤ 1) :
    L ≤ (1-v)*a + (v-u)*b + u*c := by
  calc
    L = (1-v)*L + (v-u)*L + u*L := by ring
    _ ≤ _ := add_le_add (add_le_add
      (mul_le_mul_of_nonneg_left ha (sub_nonneg.mpr hv))
      (mul_le_mul_of_nonneg_left hb (sub_nonneg.mpr huv)))
      (mul_le_mul_of_nonneg_left hc hu)

private theorem field_floor (f : List ℕ) (i : Grid 160) (s : Bool) (z : ℝ × ℝ)
    (hz : holds (triFaces i s) z)
    (h : ∀ dx dy : ℕ, dx ≤ 1 → dy ≤ 1 → cut 0 ≤ tickAt f (i.1.val+dx) (i.2.val+dy)) :
    cut 0 ≤ evalKey (fieldKey f i s) z := by
  obtain ⟨hx,hx',hy,hy',hd⟩ := (tri_spec i s z).mp hz
  have ha := h 0 0 (by decide) (by decide)
  have hc := h 1 1 le_rfl le_rfl
  cases s with
  | false =>
    simp only [Bool.false_eq_true,if_false] at hd
    rw [field_lower]
    exact blend ha (h 1 0 le_rfl (by decide)) hc (sub_nonneg.mpr hy.le) hd.le
      (by linarith only [hx'])
  | true =>
    simp only [if_true] at hd
    rw [field_upper]
    exact blend ha (h 0 1 (by decide) le_rfl) hc (sub_nonneg.mpr hx.le) hd.le
      (by linarith only [hy'])

theorem align (F : Fields) (h : Corners F) : Aligned F := by
  intro i s z hz
  rcases h i with he|hu
  · have ha := he 0 0 (by decide) (by decide)
    have hb := he 0 1 (by decide) le_rfl
    have hc := he 1 0 le_rfl (by decide)
    have hd := he 1 1 le_rfl le_rfl
    simp only [Nat.add_zero] at ha hb hc
    cases s with
    | false => rw [field_lower,field_lower,ha,hc,hd]
    | true => rw [field_upper,field_upper,ha,hb,hd]
  · have ht := field_floor F.T i s z hz (fun x y hx hy => (hu x y hx hy).1)
    have hs := field_floor F.S i s z hz (fun x y hx hy => (hu x y hx hy).2)
    exact iff_of_false (not_lt.mpr ht) (not_lt.mpr hs)

end NTL157.Knot

#print axioms NTL157.Knot.align
