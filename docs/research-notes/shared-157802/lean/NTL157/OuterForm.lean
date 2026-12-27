import NTL157.FourDraw

/-!
# D3. Returning the form average to the full sample space

An equivalence separates the pivot's anisotropic form from the other
external data. A uniform bound at fixed external data then gives the
unnormalized sum bound used by the passing-window frequency test.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Anisotropic Finset
open scoped Classical

abbrev GoodForm (p : ℕ) [Fact p.Prime] := ↥(forms (ZMod p))

variable {p M : ℕ} [Fact p.Prime] [Fact M.Prime]
    {E F : Type} [Fintype E] [Fintype F]

/-- Clear the average denominator at fixed external data. The empty
form set contributes zero to both unnormalized sums. -/
theorem form_sum (g : Quad p → Point M → ℝ) {δ : ℝ} (ha : avg g ≤ δ) :
    (∑ q : GoodForm p, ∑ v, g q.val v) ≤ ∑ _q : GoodForm p, ∑ _v : Point M, δ := by
  have he (f : Quad p → Point M → ℝ) :
      (∑ q : GoodForm p, ∑ v, f q.val v) = ∑ q ∈ forms (ZMod p), ∑ v, f q v :=
    sum_attach (forms (ZMod p)) (fun q => ∑ v, f q v)
  rw [he g, he (fun _ _ => δ)]
  rcases (forms (ZMod p)).eq_empty_or_nonempty with hz | hn
  · rw [hz, sum_empty, sum_empty]
  · have hq := card_pos.mpr hn
    have hm := NeZero.pos M
    apply le_trans ((div_le_iff₀ (by positivity :
      0 < (forms (ZMod p)).card * (M:ℝ)^2)).mp ha)
    rw [sum_const, sum_const, card_univ, nsmul_eq_mul, nsmul_eq_mul]
    simp only [Point, Fintype.card_prod, ZMod.card, Nat.cast_mul]
    exact le_of_eq (by ring)

/-- A bound uniform in all data except the chosen form and the slope
controls the sum over a common external draw and its slope plane. -/
theorem outer_bound (e : E ≃ F × GoodForm p) (f : E → Point M → ℝ)
    (g : F → Quad p → Point M → ℝ) {δ : ℝ}
    (hle : ∀ y v, f y v ≤ g (e y).1 (e y).2.val v)
    (ha : ∀ z, avg (g z) ≤ δ) :
    (∑ r : E × Point M, f r.1 r.2) ≤ (Fintype.card (E × Point M) : ℝ)*δ := by
  calc
    _ ≤ ∑ r : E × Point M, g (e r.1).1 (e r.1).2.val r.2 :=
      sum_le_sum fun r _ => hle r.1 r.2
    _ = ∑ z : F, ∑ q : GoodForm p, ∑ v, g z q.val v := by
      rw [Fintype.sum_prod_type]
      exact (Equiv.sum_comp e (fun y => ∑ v, g y.1 y.2.val v)).trans
        (Fintype.sum_prod_type _)
    _ ≤ ∑ _z : F, ∑ _q : GoodForm p, ∑ _v : Point M, δ :=
      sum_le_sum fun z _ => form_sum (g z) (ha z)
    _ = _ := by
      rw [Fintype.card_prod, Fintype.card_congr e, Fintype.card_prod]
      simp only [sum_const, card_univ, nsmul_eq_mul, Nat.cast_mul, mul_assoc]

end NTL157.Four

#print axioms NTL157.Four.form_sum
#print axioms NTL157.Four.outer_bound
