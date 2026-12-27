import NTL157.ShiftRule
import NTL157.ShiftError

/-! Each rule is shared by all displacements and both endpoint signs.
The deterministic error is independent of the number of shifts. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset
open scoped Classical

structure Piece where
  s : Finset Index
  N : ℕ
  H : ℕ
  E : ℕ
  D : ℕ
  a : ℕ
  b : ℕ
  neg : Bool
  weight : ℝ

namespace Piece
variable (p : Piece) (d : Rule) {M : ℕ} [Fact M.Prime]

structure Fits (η : ℝ) : Prop where
  pos : 0 ≤ p.weight
  domain : Domain p.s p.H p.N p.E
  size : p.H ≤ p.N
  lower : 0 < p.H
  edge : 0 < p.E
  cutoff : 0 < p.D
  width : 0 < p.a ∧ 0 < p.b ∧ d.B ∣ p.a
  motion : d.Q*d.A ≤ p.E
  step : 2*(d.B*d.r) ≤ p.E * max p.a p.b
  divisible : ∀ k : ℕ, 0 < k → k ≤ p.D → k ∣ d.Q
  relative : 64*(p.E:ℝ) ≤ η*p.H
  sieve : 64 ≤ η*p.D

def cost (z : ℤ) (θ : ZMod M) :=
  p.weight * ∑ i ∈ p.s, price M d.B p.a p.b (d.first z θ)
    (if p.neg then -(d.second z θ) else d.second z θ) i

def budget (η : ℝ) := p.weight * (p.s.card + η*(p.N:ℝ)^2)

variable {η : ℝ} {z : ℤ} {θ : ZMod M}

theorem compare (p₀ : p.Fits d η) (hB : 0 < d.B) (he : 0 < η) (he1 : η ≤ 1)
    (h : d.good z θ) : p.cost d z θ ≤ p.budget η := by
  have sh (j : ZMod M) : Phase.allows d.A d.B d.Q (d.first z θ)
      (if p.neg then -(d.second z θ) else d.second z θ) ((d.B:ℤ)*d.r) j := by
    split
    · obtain ⟨u,v,k,hu,hv,h₁,h₂,h₃⟩ := h j
      refine ⟨u,-v,k,hu,dvd_neg.mpr hv,h₁,by simpa using h₂,?_⟩
      rw [neg_mul_neg]
      exact h₃
    · exact h j
  obtain ⟨ha,hb,hd⟩ := p₀.width
  exact mul_le_mul_of_nonneg_left
    ((compare_domain p₀.domain p₀.lower p₀.edge hB ha hb hd p₀.motion p₀.step p₀.cutoff
      p₀.divisible sh).trans
        (additive p₀.domain p₀.lower p₀.size he he1 p₀.relative p₀.sieve)) p₀.pos

end Piece

end NTL157.Shift

#print axioms NTL157.Shift.Piece.compare
