import NTL157.AngleRoles

/-! A shared-price certificate on one open bin. The integer reference may
vanish on some active roles, but the price check still applies there.
Only the resulting scalar bound needs an affine majorant. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Finset

/-- Integral of the square of an affine function with endpoint values L and R. -/
def squareCost (l r L R : ℝ) := (r-l)*(L^2+L*R+R^2)/3

theorem square_bin {H : ℝ → ℝ} {l r a b : ℝ} (lt : l < r)
    (h : ∀ t, l < t → t < r → H t ≤ (a+b*t)^2) :
    Bins H l r (squareCost l r (a+b*l) (a+b*r)) := by
  refine Bins.leaf (a := a^2) (b := 2*a*b) (c := b^2) lt ?_ ?_
  · intro t hl hr
    exact (h t hl hr).trans_eq (by unfold Slack.quad; ring)
  · exact le_of_eq (by unfold squareCost Slack.primitive; ring)

structure Prices (v : Table.Role) where
  E : Finset Table.Role
  h : Table.Role → ℕ
  p : Table.Role → ℕ
  R : ℕ
  L : ℕ
  hR : 0 < R
  hL : 0 < L
  hh : ∀ i ∈ univ, i ∉ E → h i = 0
  hl : L^2 ≤ Table.F * ∑ i, ∑ j, h i * Table.price v i j * h j
  hp : ∀ i ∈ E, R * (∑ j, Table.price v i j * h j) ≤ L * p i
  p₀ : ℝ
  hfloor : 0 ≤ p₀
  hlow : ∀ i ∈ E, p₀ ≤ p i

namespace Prices
variable {v : Table.Role} (q : Prices v)

def quote (U : ℝ) (V : Table.Role → ℝ) :=
  (q.p₀ * U + ∑ i ∈ q.E, ((q.p i:ℝ) - q.p₀) * V i) / q.R

theorem point (J : Table.Role → ℝ → ℝ) (t U : ℝ) (V : Table.Role → ℝ)
    (hJ : ∀ i ∈ q.E, 0 ≤ J i t) (hzero : ∀ i ∉ q.E, J i t = 0)
    (htotal : (∑ i, J i t) ≤ U) (hchord : ∀ i ∈ q.E, J i t ≤ V i) :
    0 ≤ q.quote U V ∧ roleEnergy v J t ≤ (q.quote U V)^2 := by
  have hn : ∀ i, 0 ≤ J i t := by
    intro i
    by_cases hi : i ∈ q.E
    · exact hJ i hi
    · exact (hzero i hi).symm.le
  constructor
  · have hu := (sum_nonneg (s := univ) fun i _ => hn i).trans htotal
    refine div_nonneg (add_nonneg (mul_nonneg q.hfloor hu) ?_) (Nat.cast_nonneg _)
    exact sum_nonneg fun i hi =>
      mul_nonneg (sub_nonneg.mpr (q.hlow i hi)) ((hn i).trans (hchord i hi))
  · refine le_trans ?_ (Table.shared_upper v q.E q.h q.p q.R q.L q.hR q.hL q.hh q.hl
      q.hp (fun i => J i t) V hJ (fun i _ => hzero i) q.p₀ U q.hfloor q.hlow htotal hchord)
    unfold roleEnergy Price.form
    exact le_of_eq (sum_congr rfl fun i _ => sum_congr rfl fun j _ => by ring)

theorem bin (J : Table.Role → ℝ → ℝ) (U : ℝ → ℝ) (V : Table.Role → ℝ → ℝ)
    {l r a b : ℝ} (lt : l < r)
    (hJ : ∀ t, l < t → t < r → ∀ i ∈ q.E, 0 ≤ J i t)
    (hzero : ∀ t, l < t → t < r → ∀ i ∉ q.E, J i t = 0)
    (htotal : ∀ t, l < t → t < r → (∑ i, J i t) ≤ U t)
    (hchord : ∀ t, l < t → t < r → ∀ i ∈ q.E, J i t ≤ V i t)
    (haff : ∀ t, l < t → t < r → q.quote (U t) (fun i => V i t) ≤ a+b*t) :
    Bins (roleEnergy v J) l r (squareCost l r (a+b*l) (a+b*r)) := by
  refine square_bin lt ?_
  intro t hl hr
  obtain ⟨hn,hb⟩ := q.point J t (U t) (fun i => V i t) (hJ t hl hr)
    (hzero t hl hr) (htotal t hl hr) (hchord t hl hr)
  exact hb.trans (pow_le_pow_left₀ hn (haff t hl hr) 2)

end Prices
end NTL157.Angle

#print axioms NTL157.Angle.square_bin
#print axioms NTL157.Angle.Prices.point
#print axioms NTL157.Angle.Prices.bin
