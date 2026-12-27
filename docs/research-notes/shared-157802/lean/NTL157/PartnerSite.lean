import NTL157.PartnerDraw

/-! On the original site window and external product space the same
bound survives an arbitrary offset lift independent of the chosen form. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess Anisotropic
open scoped Classical

variable {L M B p r s H : ℕ} [NeZero L] [Fact M.Prime] [Fact p.Prime]
    {E F A : Type} [Fintype E] [Fintype F] [Fintype A] [Nonempty E]
    (site : Plane.Site L E (ZMod M)) (e : E ≃ ZMod M × F)
    (I : Finset Point) (w : Point → ℝ) {k m l : ℤ} {U ε : ℝ}

theorem site_excess (box : Box I w p (B*M) r s H l U ε)
    (hb : 0 < B) (hd : B ∣ r)
    (ha : Active B M site.radius r s k m)
    (g : F ≃ A × Four.GoodForm p) (c : ℤ) (t : ZMod L → ZMod M → A → ℤ) :
    (∑ u ∈ site.window, ∑ y : E, excess I w (B*M) r s
      (arg B c k m (site.signed u) (e y).1) l g (t u (e y).1) (e y).2) /
      ((site.window.card:ℝ)*Fintype.card E) ≤ 324*U*(H:ℝ)^2*ε := by
  let coeff := 27*U*(H:ℝ)^2*ε
  let price := fun (z : ℤ) (θ : ZMod M) =>
    coeff*(1+Kernel.D (B*M) r s (arg B c k m z θ))
  have he (u : ZMod L) :
      (∑ y : E, excess I w (B*M) r s (arg B c k m (site.signed u) (e y).1)
        l g (t u (e y).1) (e y).2) ≤ ∑ y : E, price (site.signed u) (e y).1 := by
    rw [Fintype.sum_equiv e _ (fun y => excess I w (B*M) r s
      (arg B c k m (site.signed u) y.1) l g (t u y.1) y.2) (fun _ => rfl),
      Fintype.sum_equiv e (fun y => price (site.signed u) (e y).1)
        (fun y => price (site.signed u) y.1) (fun _ => rfl),
      Fintype.sum_prod_type,Fintype.sum_prod_type]
    refine sum_le_sum fun θ _ => ?_
    dsimp only
    rw [sum_const,nsmul_eq_mul,card_univ]
    exact draw_sum I w box g (arg B c k m (site.signed u) θ) (t u θ)
  apply le_trans (div_le_div_of_nonneg_right (sum_le_sum fun u _ => he u) (by positivity))
  have hv := site.positive
  have hm : 0 < M := NeZero.pos M
  rw [site.signed_law e price,div_le_iff₀ (by positivity : (0:ℝ)<2*site.radius*M)]
  have h := joint_mean hb hv box.first box.second hd ha c
  have hc : 0 ≤ coeff := by
    have := box.positive
    have := box.cap
    unfold coeff
    positivity
  simp only [price,← mul_sum, sum_add_distrib, sum_const,card_univ,ZMod.card,Cyclic.card_ticks,
    nsmul_eq_mul,mul_one,Nat.cast_mul,Nat.cast_ofNat]
  refine (mul_le_mul_of_nonneg_left (add_le_add le_rfl h) hc).trans_eq ?_
  unfold coeff
  ring

end NTL157.Partner

#print axioms NTL157.Partner.site_excess
