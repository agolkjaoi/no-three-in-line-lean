import NTL157.PartnerExcess
import NTL157.PartnerJoint

/-! The averaged positive excess for a fixed coefficient pair and
displacement box. Only nonexceptional displacements are included. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess Anisotropic
open scoped Classical

variable {p M G B V H r s : ℕ} [Fact p.Prime] [Fact M.Prime] {ε U : ℝ} {l k m : ℤ}
    (I : Finset Point) (w : Point → ℝ)

def liftKernel (G r s : ℕ) (u l : ℤ) (t : ZMod p) :=
  Kernel.D (p*G) r s (u+(l*t.val)*G)

/-- The threshold uses the ordinary kernel with no multiplier from
conditioning on anisotropy. -/
def overshoot (p G r s : ℕ) [Fact p.Prime] (u l : ℤ) :=
  (∑ q ∈ forms (ZMod p), max
    (weighted I w (residue p) (liftKernel G r s u l) q -
      (∑ i ∈ I, w i) * Kernel.D G r s u) 0) / (forms (ZMod p)).card

theorem kernel_excess (h2 : (2:ZMod p) ≠ 0) (hg : 0 < G) (hr : 0 < r) (hs : 0 < s)
    (hH : 0 < H) (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H)
    (hn : ∀ j ∈ I, residue p j ≠ 0) (hU : 0 ≤ U)
    (hw : ∀ j ∈ I, 0 ≤ w j ∧ w j ≤ U) (hl : ¬ (p:ℤ) ∣ l)
    (hε : 0 ≤ ε) (he : 1 ≤ p*ε^2)
    (hK : 1 + ((p*G:ℕ):ℝ)/(2*((max r s:ℕ):ℝ)) ≤ H*ε^2) (u : ℤ) :
    overshoot I w p G r s u l ≤ 27*U*(H:ℝ)^2*ε*(1+Kernel.D G r s u) := by
  have hk (t : ZMod p) : liftKernel G r s u l t ≤
      1 + ((p*G:ℕ):ℝ)/(2*((max r s:ℕ):ℝ)) := by
    unfold liftKernel
    have hh := (abs_le.mp (Kernel.discrepancy (Nat.mul_pos (NeZero.pos p) hg) hr hs
      (u+(l*t.val)*G))).2
    linarith only [hh]
  have h := box_excess I w _ h2 hH hI hn hU hw
    (by intro t; unfold liftKernel Kernel.D; positivity) hk hε he hK
  have hμ : mean (fun t : ZMod p => liftKernel G r s u l t) = Kernel.D G r s u :=
    lift_mean hg _ _ _ _ hl
  rw [error,hμ] at h
  exact h

theorem joint_excess (h2 : (2:ZMod p) ≠ 0)
    (hb : 0 < B) (hv : 0 < V) (hr : 0 < r) (hs : 0 < s) (hd : B ∣ r)
    (ha : Active B M V r s k m) (c : ℤ)
    (hH : 0 < H) (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H)
    (hn : ∀ j ∈ I, residue p j ≠ 0) (hU : 0 ≤ U)
    (hw : ∀ j ∈ I, 0 ≤ w j ∧ w j ≤ U) (hl : ¬ (p:ℤ) ∣ l)
    (hε : 0 ≤ ε) (he : 1 ≤ p*ε^2)
    (hK : 1 + ((p*(B*M):ℕ):ℝ)/(2*((max r s:ℕ):ℝ)) ≤ H*ε^2) :
    (∑ z ∈ Cyclic.ticks V, ∑ θ : ZMod M, overshoot I w p (B*M) r s (arg B c k m z θ) l)
      / (2*(V:ℝ)*M) ≤ 324*U*(H:ℝ)^2*ε := by
  have hm : 0 < M := NeZero.pos M
  have h := joint_mean hb hv hr hs hd ha c
  rw [div_le_iff₀ (by positivity : (0:ℝ)<2*V*M)]
  refine le_trans (sum_le_sum fun z _ => sum_le_sum fun θ _ =>
    kernel_excess I w h2 (Nat.mul_pos hb hm) hr hs hH hI hn hU hw hl hε he hK
      (arg B c k m z θ)) ?_
  simp only [← mul_sum, sum_add_distrib, sum_const,card_univ,ZMod.card,Cyclic.card_ticks,
    nsmul_eq_mul, mul_one,Nat.cast_mul,Nat.cast_ofNat]
  refine (mul_le_mul_of_nonneg_left (add_le_add le_rfl h)
    (by positivity : 0 ≤ 27*U*(H:ℝ)^2*ε)).trans_eq ?_
  ring

end NTL157.Partner

#print axioms NTL157.Partner.kernel_excess
#print axioms NTL157.Partner.joint_excess
