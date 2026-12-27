import NTL157.Local

/-!
D6. Cap the unmarked pair sum deterministically. It still majorizes
the surviving risk, even for deletions depending on the entire plane.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane
open Finset
open scoped Classical

namespace Pairs
variable {J : Type} (S : Finset J) {f g : J → ℝ} {h : ℝ}

/-- Unordered distinct pair mass, via the double cover by ordered pairs. -/
def risk (f : J → ℝ) :=
  (∑ x ∈ S, ∑ y ∈ S, if x = y then (0:ℝ) else f x * f y) / 2

theorem nonneg (hf : ∀ x ∈ S, 0 ≤ f x) : 0 ≤ risk S f := by
  apply div_nonneg _ (by norm_num)
  refine sum_nonneg fun x hx => sum_nonneg fun y hy => ?_
  split
  · exact le_rfl
  · exact mul_nonneg (hf x hx) (hf y hy)

theorem mono (hf : ∀ x ∈ S, 0 ≤ f x) (hfg : ∀ x ∈ S, f x ≤ g x) :
    risk S f ≤ risk S g := by
  apply div_le_div_of_nonneg_right _ (by norm_num)
  refine sum_le_sum fun x hx => sum_le_sum fun y hy => ?_
  split
  · exact le_rfl
  · exact mul_le_mul (hfg x hx) (hfg y hy) (hf y hy) ((hf x hx).trans (hfg x hx))

theorem capped (hf : ∀ x ∈ S, 0 ≤ f x) (hh : ∑ x ∈ S, f x ≤ h) :
    risk S f ≤ h^2 / 2 := by
  apply div_le_div_of_nonneg_right _ (by norm_num)
  apply le_trans _ (pow_le_pow_left₀ (sum_nonneg hf) hh 2)
  rw [sq, sum_mul]
  refine sum_le_sum fun x hx => ?_
  rw [mul_sum]
  refine sum_le_sum fun y hy => ?_
  split
  · exact mul_nonneg (hf x hx) (hf y hy)
  · exact le_rfl

theorem squeeze (hf : ∀ x ∈ S, 0 ≤ f x) (hfg : ∀ x ∈ S, f x ≤ g x)
    (hh : ∑ x ∈ S, f x ≤ h) :
    risk S f ≤ min (risk S g) (h^2 / 2) :=
  le_min (mono S hf hfg) (capped S hf hh)

theorem congr_mass (he : ∀ x ∈ S, f x = g x) : risk S f = risk S g := by
  unfold risk
  congr 1
  refine sum_congr rfl fun x hx => sum_congr rfl fun y hy => ?_
  rw [he x hx, he y hy]

end Pairs

variable {L : ℕ} [NeZero L] {E K J : Type} [Field K]

/-- The displacement coefficient is only used on the earlier sites. -/
structure Ray (K J : Type) where
  prev : Finset J
  d : K × K
  step : J → K

namespace Ray
variable (r : Ray K J) (s : Site L E K) (ℓ : K →+ ZMod L) (t : J → Site L E K)

def aligned : Prop :=
  ∀ x ∈ r.prev, (t x).pos - s.pos = (r.step x * r.d.1, r.step x * r.d.2)

def unmarked (u : ZMod L) (z : E) (v : K) :=
  Pairs.risk r.prev fun x => s.along ℓ (t x) u z (r.step x) v

def clipped (h : ℝ) (u : ZMod L) (z : E) (v : K) :=
  min (r.unmarked s ℓ t u z v) (h^2 / 2)

omit [NeZero L] in
theorem bounds (h : ℝ) (u : ZMod L) (z : E) (v : K) :
    0 ≤ r.clipped s ℓ t h u z v ∧ r.clipped s ℓ t h u z v ≤ h^2 / 2 := by
  refine ⟨le_min (Pairs.nonneg _ ?_) (div_nonneg (sq_nonneg _) (by norm_num)), min_le_right _ _⟩
  intro x _
  unfold Site.along
  split
  · exact mul_nonneg (t x).nonneg (t x).gain_nonneg
  · exact le_rfl

theorem identify (ha : r.aligned s t) (o : Draw L E K) :
    Pairs.risk r.prev (fun x => (t x).mass ℓ o) =
    r.unmarked s ℓ t (s.atPivot ℓ o).1 o.2.1 (Slope.dot r.d o.2.2) := by
  refine Pairs.congr_mass _ fun x hx => ?_
  have eq := s.mass_along ℓ (t x) (d := r.d) (k := r.step x) (ha x hx)
    (s.atPivot ℓ o).1 (s.atPivot ℓ o).2.1 (s.atPivot ℓ o).2.2
  rw [Prod.mk.eta, Equiv.symm_apply_apply] at eq
  exact eq

/-- The final array may depend on all draws. -/
theorem dominates (ha : r.aligned s t) (o : Draw L E K) (h : ℝ) (f : J → ℝ)
    (hf : ∀ x ∈ r.prev, 0 ≤ f x) (hg : ∀ x ∈ r.prev, f x ≤ (t x).mass ℓ o)
    (hh : ∑ x ∈ r.prev, f x ≤ h) :
    Pairs.risk r.prev f ≤ r.clipped s ℓ t h (s.atPivot ℓ o).1 o.2.1
      (Slope.dot r.d o.2.2) := by
  unfold clipped
  rw [← r.identify s ℓ t ha o]
  exact Pairs.squeeze _ hf hg hh

end Ray
end NTL157.Plane

#print axioms NTL157.Plane.Pairs.squeeze
#print axioms NTL157.Plane.Ray.bounds
#print axioms NTL157.Plane.Ray.identify
#print axioms NTL157.Plane.Ray.dominates
