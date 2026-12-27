import NTL157.TuneChords

/-! Project in units of the 160 by 160 table. The vertical coordinate
of the direction is positive. For positive horizontal speed reverse
the horizontal coordinate in the projection. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

def col (rev : Bool) (i : Fin 160) := if rev then 159-i.val else i.val

def base (rev : Bool) (b k : ℕ) (i : Grid 160) : ℕ :=
  b*i.2.val + k*col rev i.1

def project (rev : Bool) (b k : ℕ) (x y : ℝ) : ℝ :=
  b*(160*y) + k*(if rev then 160-160*x else 160*x)

def ord (b : ℕ) (i : Grid 160) (y : ℝ) := b*(160*y-i.2.val)

variable {d : Dir} {b k : ℕ} {rev : Bool} {i : Grid 160}

theorem base_range (rev : Bool) (b k : ℕ) (i : Grid 160) :
    base rev b k i + b + k ≤ 160*(b+k) := by
  have h₁ : col rev i.1 + 1 ≤ 160 := by unfold col; split <;> omega
  have h₂ : i.2.val + 1 ≤ 160 := i.2.isLt
  unfold base
  nlinarith only [Nat.mul_le_mul_left k h₁, Nat.mul_le_mul_left b h₂]

theorem project_move (hd : d.1 = if rev then (b:ℤ) else -(b:ℤ))
    (hk : d.2 = (k:ℤ)) (x y t : ℝ) :
    project rev b k (x+t*d.1) (y+t*d.2) = project rev b k x y := by
  cases rev <;> simp [project,hd,hk] <;> ring

theorem local_bounds {x y : ℝ} (h : inCell i x y) :
    0 ≤ ord b i y ∧ ord b i y ≤ b ∧
    0 ≤ project rev b k x y - base rev b k i - ord b i y ∧
    project rev b k x y - base rev b k i - ord b i y ≤ k := by
  obtain ⟨h₁,h₂,h₃,h₄⟩ := h
  have hb : 0 ≤ (b:ℝ) := Nat.cast_nonneg _
  have hk : 0 ≤ (k:ℝ) := Nat.cast_nonneg _
  have hid : i.1.val ≤ 159 := by omega
  have hu : 0 ≤ 160*y-i.2.val := sub_nonneg.mpr h₃
  have hv : 160*y-i.2.val ≤ 1 := by linarith only [h₄]
  refine ⟨mul_nonneg hb hu,mul_le_of_le_one_right hb hv,?_⟩
  cases rev <;> simp [project,base,ord,col,Nat.cast_sub hid] <;> constructor <;>
    linarith only [mul_le_mul_of_nonneg_left h₁ hk,mul_le_mul_of_nonneg_left h₂.le hk]

theorem param_bounds (hd : d.1 = if rev then (b:ℤ) else -(b:ℤ))
    (hk : d.2 = (k:ℤ)) (x y t : ℝ) (h : inCell i (x+t*d.1) (y+t*d.2)) :
    max 0 (project rev b k x y - base rev b k i - k) ≤ ord b i (y+t*d.2) ∧
    ord b i (y+t*d.2) ≤ min (b:ℝ) (project rev b k x y - base rev b k i) := by
  have h' := local_bounds (b := b) (k := k) (rev := rev) h
  rw [project_move hd hk] at h'
  obtain ⟨ha,hb,hc,he⟩ := h'
  exact ⟨max_le ha (by linarith only [he]),le_min hb (by linarith only [hc])⟩

end NTL157.Knot

#print axioms NTL157.Knot.base_range
#print axioms NTL157.Knot.project_move
#print axioms NTL157.Knot.local_bounds
#print axioms NTL157.Knot.param_bounds
