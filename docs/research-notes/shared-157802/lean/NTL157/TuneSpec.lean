import NTL157.RoleCases
import NTL157.CanonicalShort

/-! # D5. Two constant-factor width comparisons per role
All masses and widths below are deterministic. W and V count p*k
before multiplication by the common denominator 2001. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

def powWidth (n : ℕ) (r : Table.Role) :=
  (n:ℝ)^((6*(Table.width r:ℝ))/Table.F)

def powDiscount (n : ℕ) (v i j : Table.Role) :=
  (n:ℝ)^((Table.discount v i j:ℝ)/Table.F)

structure Window (n M U : ℕ) (r : Table.Role) : Prop where
  low : (M:ℝ) ≤ 2*powWidth n r*U
  high : powWidth n r*U ≤ 2*(M:ℝ)

structure Powers (M W V c i j : ℕ) (z : ℝ) : Prop where
  equal : i = j → c = i → z*((W:ℝ)+V) ≤ 4*(M:ℝ)
  shared : i = j → c ≠ i → z^2*W ≤ 2*(M:ℝ)
  distinct : i ≠ j → z^3*W ≤ 2*(M:ℝ) ∨ z^2*((W:ℝ)+V) ≤ 4*(M:ℝ)
  common : i = j → c = i → (M:ℝ) ≤ 2*z*W ∨
    ((M:ℝ) ≤ 2*z*V ∧ z*V ≤ 2*(M:ℝ) ∧ (M:ℝ) ≤ 2*z^2*W)
  other : ¬(i = j ∧ c = i) → (M:ℝ) ≤ 2*z^2*W ∨
    (i ≠ j ∧ (M:ℝ) ≤ 2*z^3*W ∧ (M:ℝ) ≤ 2*z^2*V)

structure Fits (M J A Q W V c i j : ℕ) (L z : ℝ) : Prop extends Powers M W V c i j z where
  big : (10:ℝ)^100 ≤ L
  scale : 1 ≤ z
  mesh : 9 < M
  first : 8 ≤ J
  shortStep : (J:ℝ)*L ≤ z
  longStep : z*L ≤ (A:ℝ)
  upper : A ≤ M
  logBound : (Nat.log 2 (2*A):ℝ)+2 ≤ 4*L
  stride : 0 < Q
  small : Q < M
  factor : 4*(Q:ℝ) ≤ L
  wide : Q ≤ W
  pivot : 10^32 ≤ V
  near : (W:ℝ)*L ≤ M
  far : (V:ℝ)*L ≤ M
  labels : (1 ≤ c ∧ c ≤ 9) ∧ (1 ≤ i ∧ i ≤ 9) ∧ (1 ≤ j ∧ j ≤ 9)

theorem Fits.pos {M J A Q W V c i j : ℕ} {L z : ℝ}
    (h : Fits M J A Q W V c i j L z) : 0 < M ∧ 0 < W ∧ 0 < V ∧ 0 < J ∧ 0 < A := by
  have hA : 0 < (A:ℝ) :=
    lt_of_lt_of_le (mul_pos (lt_of_lt_of_le zero_lt_one h.scale)
      (lt_of_lt_of_le (by norm_num) h.big)) h.longStep
  exact ⟨lt_trans (by decide) h.mesh,h.stride.trans_le h.wide,
    lt_of_lt_of_le (by decide) h.pivot,lt_of_lt_of_le (by decide) h.first,Nat.cast_pos.mp hA⟩

end NTL157.Tune

#print axioms NTL157.Tune.Fits.pos
