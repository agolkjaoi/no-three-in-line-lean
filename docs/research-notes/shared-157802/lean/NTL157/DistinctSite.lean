import NTL157.DistinctMarginal

/-! Freeze the external variables other than the uniform phase.
Projection to each label is performed before the two-row argument. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Distinct
open Label JointLift Finset
open scoped Classical

variable {M B P p q p₀ : ℕ} [Fact M.Prime] [NeZero B] [NeZero p] [NeZero q]
    [NeZero P] {E : Type}
    (s : Data B M P p₀ E) (x : Data B M P p E) (y : Data B M P q E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M*P))

def delta (e : E) : ZMod (B*M*p) :=
  whole (B*M) (ZMod.castHom x.divides (ZMod p) (x.quad e)) -
  whole (B*M) (ZMod.castHom x.divides (ZMod p) (s.quad e))

def base (e : E) :=
  project (B*M) x.divides u +
    ((M*s.c^2:ℕ) : ZMod (B*M*p)) - ((M*x.c^2:ℕ) : ZMod (B*M*p)) -
    delta s x e

def response (e : E) (v : ZMod M) :=
  localMass B M p x.radius x.mass
    (base s x u e + lift B p (divisor_unit hP x.divides) v)

omit [NeZero P] in
/-- The divisibility of the tick radius is the only extra condition
needed for the exact marginal. Positivity and fit come from the site. -/
theorem response_sum (e : E) (hx : B*p ∣ x.radius) :
    ∑ v, response s x hP u e v = M*x.mass := by
  obtain ⟨k,hk⟩ := hx
  have hp := x.positive
  have ht := x.fits
  rw [hk] at hp ht
  have hs : 2*k ≤ M := by
    apply le_of_mul_le_mul_left _ (Nat.mul_pos (NeZero.pos B) (NeZero.pos p))
    rw [show B*p*(2*k) = 2*(B*p*k) by ring,show B*p*M = B*M*p by ring]
    exact ht
  exact marginal _ _ hk (Nat.pos_of_mul_pos_left hp) hs x.mass

/-- The determinant uses the signed step at each site, without any
division by a label prime. Each prime is absorbed by its own response. -/
theorem raw_response {D : ZMod M × ZMod M} {i : ZMod M}
    (hd : x.position-s.position = (i*D.1,i*D.2))
    (e e₀ : E) (hs : delta s x e = delta s x e₀) (V : ZMod M × ZMod M) :
    (site x hP θ).mass (lift B P hP)
      (((site s hP θ).atPivot (lift B P hP)).symm (u,e,V)) =
    response s x hP u e₀ (i*Slope.dot D V + ((s.c:ZMod M)-x.c)*θ e) := by
  have hdot : Slope.dot (x.position-s.position) V = i*Slope.dot D V := by
    rw [hd]
    unfold Slope.dot
    dsimp
    ring
  rw [raw_relative,relativeResidual,hdot,response,base,← hs,delta]
  congr 1
  abel

/-- Exact D4 product sum at a fixed intercept and fixed non-phase data.
Even if a signed index is divisible by its label prime, the same
expectation holds. -/
theorem fixed_sum {D : ZMod M × ZMod M} {i b : ZMod M}
    (hD : D ≠ 0) (hd : x.position-s.position = (i*D.1,i*D.2))
    (he : y.position-s.position = (b*D.1,b*D.2))
    (hm : b*((s.c:ZMod M)-x.c)-i*((s.c:ZMod M)-y.c) ≠ 0)
    (hx : B*p ∣ x.radius) (hy : B*q ∣ y.radius)
    (e : ZMod M → E) (hθ : ∀ j, θ (e j) = j)
    (hs : ∀ j, delta s x (e j) = delta s x (e 0))
    (ht : ∀ j, delta s y (e j) = delta s y (e 0)) :
    (∑ j : ZMod M, ∑ V : ZMod M × ZMod M,
      (site x hP θ).mass (lift B P hP)
        (((site s hP θ).atPivot (lift B P hP)).symm (u,e j,V)) *
      (site y hP θ).mass (lift B P hP)
        (((site s hP θ).atPivot (lift B P hP)).symm (u,e j,V))) =
      (M:ℝ)^3 * (x.mass*y.mass) := by
  have h₁ (j) := raw_response s x hP θ u hd (e j) (e 0) (hs j)
  have h₂ (j) := raw_response s y hP θ u he (e j) (e 0) (ht j)
  simp_rw [h₁,h₂,hθ]
  rw [plane_sum hD hm,response_sum _ _ _ _ _ hx,response_sum _ _ _ _ _ hy]
  ring

end NTL157.Distinct

#print axioms NTL157.Distinct.response_sum
#print axioms NTL157.Distinct.raw_response
#print axioms NTL157.Distinct.fixed_sum
