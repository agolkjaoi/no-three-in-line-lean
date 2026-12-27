import NTL157.AngleRoles

/-! Direct angular bins keep every ordered role pair, including the
diagonal. A separate affine bound on each role chord is sufficient.
The endpoint values below belong to the affine bounds, so the proof
does not require any regularity of the chords at a cut. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Finset

/-- Integral of a product of two affine functions from their endpoint values. -/
def productCost (l r uL uR vL vR : ℝ) :=
  (r-l)*(2*uL*vL + uL*vR + uR*vL + 2*uR*vR)/6

def directCost (v : Table.Role) (a b : Table.Role → ℝ) (l r : ℝ) :=
  ∑ i, ∑ j, Table.coeff v i j * productCost l r
    (a i + b i*l) (a i + b i*r) (a j + b j*l) (a j + b j*r)

theorem direct_bin (v : Table.Role) (J : Table.Role → ℝ → ℝ)
    (a b : Table.Role → ℝ) {l r C : ℝ} (lt : l < r)
    (hJ : ∀ t, l < t → t < r → ∀ i, 0 ≤ J i t)
    (hbound : ∀ t, l < t → t < r → ∀ i, J i t ≤ a i + b i*t)
    (hcost : directCost v a b l r ≤ C) : Bins (roleEnergy v J) l r C := by
  let A := ∑ i, ∑ j, Table.coeff v i j * (a i * a j)
  let B := ∑ i, ∑ j, Table.coeff v i j * (a i * b j + b i * a j)
  let D := ∑ i, ∑ j, Table.coeff v i j * (b i * b j)
  refine Bins.leaf (a := A) (b := B) (c := D) lt ?_ ?_
  · intro t hl hr
    have hn := hJ t hl hr
    have hu := hbound t hl hr
    calc
      roleEnergy v J t ≤ ∑ i, ∑ j, Table.coeff v i j * ((a i + b i*t)*(a j + b j*t)) := by
        refine sum_le_sum fun i _ => sum_le_sum fun j _ => ?_
        exact mul_le_mul_of_nonneg_left (mul_le_mul (hu i) (hu j) (hn j) ((hn i).trans (hu i)))
          (by unfold Table.coeff; positivity)
      _ = Slack.quad A B D t := by
        simp only [Slack.quad,A,B,D,sum_mul,← sum_add_distrib]
        exact sum_congr rfl fun i _ => sum_congr rfl fun j _ => by ring
  · refine le_trans (le_of_eq ?_) hcost
    simp only [Slack.primitive,A,B,D,div_eq_mul_inv,sum_mul,← sum_add_distrib,
      ← sum_sub_distrib,directCost]
    refine sum_congr rfl fun i _ => sum_congr rfl fun j _ => ?_
    unfold productCost
    ring

end NTL157.Angle

#print axioms NTL157.Angle.direct_bin
