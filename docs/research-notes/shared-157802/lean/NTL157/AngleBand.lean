import NTL157.AngleDual

/-! A total chord suffices near a chart boundary. The same bound
also covers a whole bin where some role descriptions are unavailable. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

theorem total_square (v : Table.Role) (J : Table.Role → ℝ → ℝ)
    (t : ℝ) (hn : ∀ i, 0 ≤ J i t) :
    roleEnergy v J t ≤ (∑ i, J i t)^2 := by
  rw [sq,sum_mul]
  refine sum_le_sum fun i _ => ?_
  rw [mul_sum]
  exact sum_le_sum fun j _ =>
    mul_le_of_le_one_left (mul_nonneg (hn i) (hn j)) (Table.coeff_bounds v i j).2

theorem total_bin (v : Table.Role) (J : Table.Role → ℝ → ℝ) {l r a b : ℝ}
    (lt : l < r) (hn : ∀ t, l < t → t < r → ∀ i, 0 ≤ J i t)
    (h : ∀ t, l < t → t < r → (∑ i, J i t) ≤ a+b*t) :
    Bins (roleEnergy v J) l r (squareCost l r (a+b*l) (a+b*r)) := by
  refine square_bin lt ?_
  intro t hl hr
  exact (total_square v J t (hn t hl hr)).trans
    (pow_le_pow_left₀ (sum_nonneg fun i _ => hn t hl hr i) (h t hl hr) 2)

theorem band_bin (v : Table.Role) (J : Table.Role → ℝ → ℝ) {l r V : ℝ}
    (lt : l < r) (hn : ∀ t, l < t → t < r → ∀ i, 0 ≤ J i t)
    (h : ∀ t, l < t → t < r → (∑ i, J i t) ≤ V) :
    Bins (roleEnergy v J) l r ((r-l)*V^2) := by
  have e : squareCost l r (V+0*l) (V+0*r) = (r-l)*V^2 := by unfold squareCost; ring
  rw [← e]
  exact total_bin v J lt hn (by simpa using h)

end NTL157.Angle

#print axioms NTL157.Angle.total_square
#print axioms NTL157.Angle.total_bin
#print axioms NTL157.Angle.band_bin
