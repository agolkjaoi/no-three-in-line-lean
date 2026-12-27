import NTL157.AngleAtoms

/-! One piece in one chart. Radius is a signed grid index,
whereas the chord length is measured in the unit square. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

structure Sheet (n : ℕ) where
  hit : ℝ → ℤ → Prop
  chord : ℝ → ℝ
  across : ∀ r, Interval (fun t => hit t r)
  along : ∀ t, 0 < t → t < 1 → ∀ i j k : ℤ,
    i ≤ j → j ≤ k → hit t i → hit t k → hit t j
  nn : ∀ t, 0 < t → t < 1 → 0 ≤ chord t
  span : ∀ t, 0 < t → t < 1 → ∀ j k : ℤ,
    hit t j → hit t k → (k:ℝ)-j ≤ n*chord t

namespace Sheet
variable {n : ℕ} (S T : Sheet n)
def F (t : ℝ) := fraction n (S.hit t)
def edge (r : ℤ) (t : ℝ) := S.hit t r ∧ S.hit t (r+1)

theorem edge_interval (r : ℤ) : Interval (S.edge r) :=
  (S.across r).both (S.across (r+1))

theorem F_bounds (t : ℝ) : 0 ≤ S.F t ∧ S.F t ≤ 2 := fraction_bounds _

theorem F_le {t : ℝ} (ha : 0 < t) (hb : t < 1) : S.F t ≤ S.chord t :=
  fraction_le _ (S.nn t ha hb) (S.span t ha hb)

theorem edge_sum (t : ℝ) :
    (∑ r ∈ bars n, pulse (S.edge r) t) = ((segment n (S.hit t)).card:ℝ) := by
  have h : ((segment n (S.hit t)).card:ℝ) = ∑ _ ∈ segment n (S.hit t), (1:ℝ) := by
    rw [sum_const,nsmul_eq_mul,mul_one]
  rw [h,segment,sum_filter]
  refine sum_congr rfl fun i _ => ?_
  by_cases hi : S.hit t i ∧ S.hit t (i+1) <;> simp [pulse,edge,hi]

def pair (j : ℤ × ℤ) (t : ℝ) := S.edge j.1 t ∧ T.edge j.2 t

theorem expand (hn : 1 ≤ n) (t : ℝ) :
    (∑ j ∈ bars n ×ˢ bars n, pulse (S.pair T j) t) =
      (n:ℝ)^2 * (S.F t * T.F t) := by
  have eq (W : Sheet n) : (n:ℝ)*W.F t = ((segment n (W.hit t)).card:ℝ) := by
    unfold F fraction
    field_simp
  rw [show (n:ℝ)^2*(S.F t*T.F t) = (n*S.F t)*(n*T.F t) by ring,
    eq S,eq T,← S.edge_sum,← T.edge_sum,sum_product,sum_mul]
  refine sum_congr rfl fun i _ => ?_
  rw [mul_sum]
  refine sum_congr rfl fun j _ => ?_
  by_cases h : S.edge i t <;> simp [pulse,pair,h]

end Sheet

end NTL157.Angle

#print axioms NTL157.Angle.Sheet.edge_interval
#print axioms NTL157.Angle.Sheet.F_le
#print axioms NTL157.Angle.Sheet.expand
