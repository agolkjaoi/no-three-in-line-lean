import NTL157.Clip

/-!
D6. For the mean alarm sum only over the reduced pivot and external
data. A failed large-coefficient test can be charged at a fixed price
regardless of the size of the raw mean at that sample.
-/
set_option autoImplicit false
noncomputable section
open Finset NoThreeLine
open scoped Classical
namespace NTL157.Plane.Plan

variable {n L : ℕ} [NeZero L] {E K I : Type} [Field K] [Fintype E] [Fintype K]
  (p : Plan n L E K I) (x : Grid n) {ε : ℝ}

/-- A sum on the outer coordinates. This removes the slope multiplicity. -/
def outer (f : ZMod L → E → ℝ) :=
  ∑ u ∈ (p.site x).window, ∑ z, f u z

def size : ℝ := ((p.site x).window.card : ℝ) * Fintype.card E

theorem mean_count
    (h : p.outer x (fun u z => if p.B x + p.T x < p.originalMean x u z
      then 1 else 0) ≤ p.size x * (ε/6)) :
    (p.spec x).rare (p.bad x) ε := by
  let f := fun u z => if p.B x + p.T x < p.originalMean x u z then (1:ℝ) else 0
  have decomp (u : ZMod L) :
      (∑ v : E × K × K, if p.bad x (u,v) then (1:ℝ) else 0) =
      (Fintype.card (K × K) : ℝ) * ∑ z, f u z := by
    rw [Fintype.sum_prod_type, mul_sum]
    refine sum_congr rfl fun z _ => ?_
    change (∑ _v : K × K, if p.B x + p.T x < p.originalMean x u z
      then (1:ℝ) else 0) = _
    rw [sum_const, card_univ, nsmul_eq_mul]
  unfold Local.rare
  simp_rw [decomp]
  rw [← mul_sum, Fintype.card_prod E (K × K), Nat.cast_mul]
  apply le_trans (mul_le_mul_of_nonneg_left h (Nat.cast_nonneg _))
  change _ ≤ ((p.site x).window.card:ℝ) * _ * _
  unfold size
  exact le_of_eq (by ring)

/-- Outside a paid exceptional set, the large-range error can use a
deterministic allowance d. All other excesses can be combined in F. -/
theorem mean_of_excess (D : ZMod L → E → Prop) (F : ZMod L → E → ℝ)
    (d : ℝ) (hd : d < p.T x)
    (hf : ∀ u ∈ (p.site x).window, ∀ z, 0 ≤ F u z)
    (hm : ∀ u ∈ (p.site x).window, ∀ z, ¬D u z →
      p.originalMean x u z ≤ p.B x + d + F u z)
    (cost : p.outer x F + (p.T x - d) *
      p.outer x (fun u z => if D u z then 1 else 0) ≤
      (p.T x - d) * (p.size x * (ε/6))) :
    (p.spec x).rare (p.bad x) ε := by
  apply p.mean_count x
  apply le_of_mul_le_mul_left _ (sub_pos.mpr hd)
  apply le_trans _ cost
  unfold outer
  simp only [mul_sum, ← sum_add_distrib]
  refine sum_le_sum fun u hu => sum_le_sum fun z _ => ?_
  have hn := hf u hu z
  by_cases he : D u z
  · rw [if_pos he]
    split <;> linarith
  · rw [if_neg he]
    have hb := hm u hu z he
    split <;> linarith

end NTL157.Plane.Plan

#print axioms NTL157.Plane.Plan.mean_count
#print axioms NTL157.Plane.Plan.mean_of_excess
