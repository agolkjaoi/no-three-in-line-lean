import NTL157.FoldGeometry

/-! Unbounded signed arithmetic of one vertex in the support calculation.
The quotient and remainder use truncation toward zero, including when
the numerator or the pivot correction is negative. The bounds apply before
the optional rejection of an excessively large upper endpoint. -/
set_option autoImplicit false
namespace NTL157.Node

/-- Positive numerator rounding after adding the divisor minus one. -/
theorem pos_round (p a : ℤ) (ha : 0 < a) : p ≤ a * ((p+a-1).tdiv a) := by
  have h := Int.lt_tdiv_add_one_mul_self (p+a-1) ha
  rw [add_mul,one_mul,mul_comm _ a] at h
  omega

/-- A remainder of positive sign calls for one more unit. -/
theorem signed_round (n d : ℤ) (hd : 0 < d) :
    n ≤ d * (n.tdiv d + if 0 < n.tmod d then 1 else 0) := by
  split
  · rw [mul_comm]
    exact (Int.lt_tdiv_add_one_mul_self n hd).le
  · rw [add_zero]
    have h := Int.mul_tdiv_add_tmod n d
    omega

/-- The truncated central ordinate is clipped from below. -/
def center (p a b cap : ℤ) := max (-cap) ((2*p).tdiv (a+b))

theorem center_spec (p a b cap : ℤ) (hp : p ≤ 0) (hs : 0 < a+b) (hc : 0 ≤ cap) :
    center p a b cap ≤ 0 ∧ 2*p ≤ (a+b)*center p a b cap := by
  have hq := Int.tdiv_nonneg (a := -(2*p)) (b := a+b) (by omega) hs.le
  have hr := Int.tmod_nonneg (a+b) (a := -(2*p)) (by omega)
  rw [Int.neg_tdiv] at hq
  rw [Int.neg_tmod] at hr
  constructor
  · exact max_le (by omega) (by omega)
  · refine le_trans ?_ (mul_le_mul_of_nonneg_left (le_max_right _ _) hs.le)
    have h := Int.mul_tdiv_add_tmod (2*p) (a+b)
    omega

/-- The two sign tests correct the two opposite changes from the center. -/
def signedRow (z a b : ℤ) : ℤ × ℤ :=
  let n := z*(b-a)
  let q := n.tdiv (a+b)
  let r := n.tmod (a+b)
  (z+q+(if 0 < r then 1 else 0), z-q+(if r < 0 then 1 else 0))

theorem signedRow_spec (z a b : ℤ) (hs : 0 < a+b) :
    2*z*b ≤ (a+b)*(signedRow z a b).1 ∧ 2*z*a ≤ (a+b)*(signedRow z a b).2 := by
  have hx := signed_round (z*(b-a)) (a+b) hs
  have hy := signed_round (-(z*(b-a))) (a+b) hs
  simp only [Int.neg_tdiv,Int.neg_tmod,neg_pos] at hy
  dsimp only [signedRow]
  constructor
  · linarith only [hx]
  · linarith only [hy]

/-- Endpoint pair before the upper cutoff check. In the external code
the value of cap is one thousand times the radial scale. -/
def evalnode (p a b cap : ℤ) : ℤ × ℤ :=
  if 0 < p then ((p+a-1).tdiv a, (p+b-1).tdiv b)
  else signedRow (center p a b cap) a b

theorem evalnode_spec {p a b cap x y : ℤ} (_ha : 0 ≤ a) (_hb : 0 ≤ b) (hs : 0 < a+b)
    (hc : 0 ≤ cap) (hpos : 0 < p → 0 < a ∧ 0 < b) (hxy : evalnode p a b cap = (x,y)) :
    (0 < p → (p:ℝ) ≤ (a:ℝ)*x ∧ (p:ℝ) ≤ (b:ℝ)*y) ∧
    (p ≤ 0 → ∃ z : ℤ, z ≤ 0 ∧ 2*(p:ℝ) ≤ (a+b:ℝ)*z ∧
      2*(z:ℝ)*b ≤ (a+b:ℝ)*x ∧ 2*(z:ℝ)*a ≤ (a+b:ℝ)*y) := by
  unfold evalnode at hxy
  constructor
  · intro hp
    rw [if_pos hp] at hxy
    obtain ⟨rfl,rfl⟩ := Prod.mk.inj hxy
    constructor
    · exact_mod_cast pos_round p a (hpos hp).1
    · exact_mod_cast pos_round p b (hpos hp).2
  · intro hp
    rw [if_neg (not_lt.mpr hp)] at hxy
    obtain ⟨hz,hc'⟩ := center_spec p a b cap hp hs hc
    have hrow := signedRow_spec (center p a b cap) a b hs
    rw [hxy] at hrow
    refine ⟨_,hz,?_,?_,?_⟩
    · exact_mod_cast hc'
    · exact_mod_cast hrow.1
    · exact_mod_cast hrow.2

end NTL157.Node

#print axioms NTL157.Node.pos_round
#print axioms NTL157.Node.signed_round
#print axioms NTL157.Node.center_spec
#print axioms NTL157.Node.signedRow_spec
#print axioms NTL157.Node.evalnode_spec
