import NTL157.FoldBase

/-! Turn an endpoint enclosure into the linear cost on a pivot triangle.
Only open slopes are charged and terminal estimates can be rounded up. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

def unitAt (l r t : ℝ) := (t-l)/(r-l)

theorem unit_range {l t r : ℝ} (hl : l < t) (hr : t < r) :
    0 ≤ unitAt l r t ∧ unitAt l r t ≤ 1 :=
  ⟨div_nonneg (sub_nonneg.mpr hl.le) (sub_nonneg.mpr (hl.trans hr).le),
    (div_le_one (sub_pos.mpr (hl.trans hr))).mpr (by linarith only [hr])⟩

theorem fine_eval (w : Wts) (E : Ends) (u : ℝ) :
    fine w u E / ticks = mix u (blend w (fun i => (E i 0:ℝ)/ticks))
      (blend w (fun i => (E i 1:ℝ)/ticks)) := by
  simp only [fine,blend,mix,lerp,div_eq_mul_inv,sum_mul,mul_sum,← sum_add_distrib]
  exact sum_congr rfl fun i _ => by ring

theorem mix_cost {H : ℝ → ℝ} {l r : ℝ} (lt : l < r) (a b : ℝ)
    (h : ∀ t, l < t → t < r → H t ≤ (mix (unitAt l r t) a b)^2) :
    Bins H l r (squareCost l r a b) := by
  let m := (b-a)/(r-l)
  let d := a-m*l
  have he (t : ℝ) : mix (unitAt l r t) a b = d+m*t := by
    unfold mix unitAt d m
    ring
  have hl : d+m*l = a := by unfold d; ring
  have hr : d+m*r = b := by
    rw [← he]
    have hn : r-l ≠ 0 := (sub_pos.mpr lt).ne'
    simp [unitAt,div_self hn,mix]
  have hh := square_bin (H := H) (a := d) (b := m) lt
    (fun t ht ht' => by rw [← he]; exact h t ht ht')
  rwa [hl,hr] at hh

theorem widen {H : ℝ → ℝ} {l r C C' : ℝ} (h : Bins H l r C) (hc : C ≤ C') :
    Bins H l r C' := by
  cases h with
  | leaf lt hb he => exact Bins.leaf lt hb (he.trans hc)
  | split h₁ h₂ he => exact Bins.split h₁ h₂ (he.trans hc)

theorem fine_cost {H : ℝ → ℝ} {l r : ℝ} (lt : l < r)
    (w : Wts) (hw : Simplex w) (E : Ends)
    (h : ∀ t, l < t → t < r → H t ≤ (fine w (unitAt l r t) E / ticks)^2) :
    Bins H l r (blend w (bill l r E)) := by
  apply widen _ (square_blend hw.1 hw.2 lt.le
    (fun i => (E i 0:ℝ)/ticks) (fun i => (E i 1:ℝ)/ticks))
  apply mix_cost lt
  intro t hl hr
  rw [← fine_eval]
  exact h t hl hr

end NTL157.Fold

#print axioms NTL157.Fold.unit_range
#print axioms NTL157.Fold.fine_eval
#print axioms NTL157.Fold.mix_cost
#print axioms NTL157.Fold.widen
#print axioms NTL157.Fold.fine_cost
