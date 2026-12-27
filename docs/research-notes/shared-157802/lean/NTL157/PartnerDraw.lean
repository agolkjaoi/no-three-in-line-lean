import NTL157.PartnerKernel
import NTL157.OuterForm
import NTL157.ShiftLaw

/-! Return the box comparison to the original draw. The unobserved
intercept lift may depend on the intercept, phase, and other coordinates.
Only the selected form must remain uniform. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess Anisotropic
open scoped Classical

variable {p G r s H : ℕ} [Fact p.Prime] {U ε : ℝ} {l : ℤ}
    {F A : Type} [Fintype F] [Fintype A]
    (I : Finset Point) (w : Point → ℝ)

structure Box (p G r s H : ℕ) [Fact p.Prime] (l : ℤ) (U ε : ℝ) : Prop where
  odd : (2:ZMod p) ≠ 0
  period : 0 < G
  first : 0 < r
  second : 0 < s
  side : 0 < H
  loc : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H
  nonzero : ∀ j ∈ I, residue p j ≠ 0
  cap : 0 ≤ U
  mass : ∀ j ∈ I, 0 ≤ w j ∧ w j ≤ U
  step : ¬ (p:ℤ) ∣ l
  positive : 0 ≤ ε
  prime : 1 ≤ p*ε^2
  scale : 1 + ((p*G:ℕ):ℝ)/(2*((max r s:ℕ):ℝ)) ≤ H*ε^2

def excess (G r s : ℕ) (u l : ℤ) (g : F ≃ A × Four.GoodForm p)
    (t : A → ℤ) (y : F) :=
  max (weighted I w (residue p) (liftKernel G r s (u+G*t (g y).1) l) (g y).2.val -
    (∑ i ∈ I, w i) * Kernel.D G r s u) 0

theorem draw_sum (a : Box I w p G r s H l U ε)
    (g : F ≃ A × Four.GoodForm p) (u : ℤ) (t : A → ℤ) :
    (∑ y, excess I w G r s u l g t y) ≤
      Fintype.card F * (27*U*(H:ℝ)^2*ε*(1+Kernel.D G r s u)) := by
  let f (x : A) (q : Form (ZMod p)) :=
    max (weighted I w (residue p) (liftKernel G r s (u+G*t x) l) q -
      (∑ i ∈ I, w i) * Kernel.D G r s u) 0
  have hs (x : A) :
      (∑ q : Four.GoodForm p, f x q.val) ≤
        (forms (ZMod p)).card * (27*U*(H:ℝ)^2*ε*(1+Kernel.D G r s u)) := by
    rw [show (∑ q : Four.GoodForm p, f x q.val) =
        ∑ q ∈ forms (ZMod p), f x q from sum_attach _ (f x)]
    rcases (forms (ZMod p)).eq_empty_or_nonempty with hz|hn
    · simp [hz]
    have hp := card_pos.mpr hn
    have h := kernel_excess I w a.odd a.period a.first a.second a.side a.loc a.nonzero
      a.cap a.mass a.step a.positive a.prime a.scale (u+G*t x)
    have he : Kernel.D G r s (u+G*t x) = Kernel.D G r s u :=
      Kernel.periodic ⟨t x, by ring⟩ _ _
    rw [overshoot,he,div_le_iff₀ (by positivity : (0:ℝ) < (forms (ZMod p)).card),
      mul_comm _ ((forms (ZMod p)).card:ℝ)] at h
    exact h
  change (∑ y, f (g y).1 (g y).2.val) ≤ _
  rw [Fintype.sum_equiv g _ (fun z => f z.1 z.2.val) (fun _ => rfl),Fintype.sum_prod_type]
  refine (sum_le_sum fun x _ => hs x).trans_eq ?_
  rw [sum_const,nsmul_eq_mul,card_univ,Fintype.card_congr g,Fintype.card_prod]
  simp only [Four.GoodForm,Fintype.card_coe,Nat.cast_mul,mul_assoc]

end NTL157.Partner

#print axioms NTL157.Partner.draw_sum
