import NTL157.ShiftRule

/-! The three roles of a short pair and the two frequencies that enter
the comparison. All widths are integer ticks in a period of 2001 M. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Short
open Finset
open scoped Classical

structure Triple where
  c : ℤ
  x : ℤ
  y : ℤ
  J : ℕ
  W : ℕ

structure Primitive (J : ℕ) (b i : ℤ) : Prop where
  pos : 0 < b
  small : b ≤ J
  index : i ≠ 0
  bound : |i| ≤ b
  distinct : i ≠ b
  reduced : IsCoprime b i

namespace Primitive
variable {J : ℕ} {b i : ℤ} (h : Primitive J b i)
include h

theorem gap : 0 < b-i ∧ b-i ≤ 2*(J:ℤ) := by
  have := abs_le.mp h.bound
  have := h.distinct
  have := h.small
  omega

theorem width (W : ℕ) : 2*b*W ≤ ((2*J*W : ℕ) : ℤ) := by
  push_cast
  exact mul_le_mul_of_nonneg_right (by have := h.small; omega) (by positivity)

theorem shift {V : ℕ} {z : ℤ} (hz : |z| ≤ V) :
    |(b-i)*z| ≤ ((2*J*V : ℕ) : ℤ) := by
  rw [abs_mul,abs_of_pos h.gap.1]
  push_cast
  exact mul_le_mul h.gap.2 hz (abs_nonneg _) (by positivity)
end Primitive

namespace Triple
variable (d : Triple)

structure Check (M V : ℕ) : Prop where
  pivot : 1 ≤ d.c ∧ d.c ≤ 9
  left : 1 ≤ d.x ∧ d.x ≤ 9
  right : 1 ≤ d.y ∧ d.y ≤ 9
  modulus : 2001*(16*d.J) < M
  separated : d.x ≠ d.y → 18*(d.W+V) < M
  strict : d.x = d.y → d.c = d.x → 2*d.J*(d.W+V) < 2001*M

def freq (b i : ℤ) := b*(d.c-d.x)-i*(d.c-d.y)
def offset (b i : ℤ) := b*(d.c^2-d.x^2)-i*(d.c^2-d.y^2)
def phase {M : ℕ} [NeZero M] (b i z : ℤ) (θ : ZMod M) :=
  (M:ℤ)*d.offset b i + (b-i)*z + 2001*d.freq b i*θ.val

/-- The same phases as in the large-coefficient argument. -/
def rule (M Q A r : ℕ) : Shift.Rule :=
  ⟨2001,Q,A,r,(M:ℤ)*(d.c^2-d.x^2),(M:ℤ)*(d.c^2-d.y^2),d.c-d.x,d.c-d.y⟩

theorem phase_eq {M : ℕ} [Fact M.Prime] (Q A r : ℕ) (b i z : ℤ) (θ : ZMod M) :
    d.phase b i z θ =
    b*(d.rule M Q A r).first z θ - i*(d.rule M Q A r).second z θ := by
  simp only [phase,offset,freq,rule,Shift.Rule.first,Shift.Rule.second]
  push_cast
  ring

variable {M V : ℕ} {b i : ℤ}

theorem freq_bound (h : d.Check M V) (p : Primitive d.J b i) :
    |d.freq b i| ≤ 16*(d.J:ℤ) := by
  have hc := h.pivot
  have hx := h.left
  have hy := h.right
  have h₁ : |d.c-d.x| ≤ 8 := abs_le.mpr (by omega)
  have h₂ : |d.c-d.y| ≤ 8 := abs_le.mpr (by omega)
  refine (abs_sub _ _).trans ?_
  rw [abs_mul, abs_mul, abs_of_pos p.pos]
  have f := mul_le_mul p.small h₁ (abs_nonneg _) (by positivity)
  have g := mul_le_mul (p.bound.trans p.small) h₂ (abs_nonneg _) (by positivity)
  omega

theorem unit_bound (h : d.Check M V) (p : Primitive d.J b i) :
    |2001*d.freq b i| < M := by
  rw [abs_mul, abs_of_pos (by decide : (0:ℤ)<2001)]
  have := d.freq_bound h p
  have := h.modulus
  omega

end Triple

end NTL157.Short

#print axioms NTL157.Short.Primitive.gap
#print axioms NTL157.Short.Primitive.shift
#print axioms NTL157.Short.Triple.phase_eq
#print axioms NTL157.Short.Triple.freq_bound
#print axioms NTL157.Short.Triple.unit_bound
