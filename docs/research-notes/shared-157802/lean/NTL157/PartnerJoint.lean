import NTL157.PartnerPhase
import NTL157.PartnerTicks

/-! The leading comparison has bounded average before any restriction
on the sample. A nonzero frequency yields exact equality in the first
line of the proof. At a common label, use the strict deletion first. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess Anisotropic
open scoped Classical

variable {M B r s V : ℕ} [Fact M.Prime] {k m : ℤ}

def arg (B : ℕ) (c k m z : ℤ) (θ : ZMod M) := k*z+c+B*m*θ.val

def Active (B M V r s : ℕ) (k m : ℤ) :=
  (¬ (M:ℤ) ∣ m) ∨
    (k ≠ 0 ∧ k.natAbs ≤ r+s ∧ B*M ≤ r+s+k.natAbs*V)

theorem joint_mean (hb : 0 < B) (hv : 0 < V) (hr : 0 < r) (hs : 0 < s) (hd : B ∣ r)
    (h : Active B M V r s k m) (c : ℤ) :
    (∑ z ∈ Cyclic.ticks V, ∑ θ : ZMod M, Kernel.D (B*M) r s (arg B c k m z θ))
      ≤ 11*(2*(V:ℝ)*M) := by
  have hp : 0 < M := NeZero.pos M
  rcases h with hm|⟨hk,hmesh,hnd⟩
  · have he (z : ℤ) :
        (∑ θ : ZMod M, Kernel.D (B*M) r s (arg B c k m z θ)) = M := by
      exact (div_eq_one_iff_eq (by positivity : (M:ℝ) ≠ 0)).mp
        (phase_mean hb hr hs hd (k*z+c) m hm)
    simp_rw [he]
    rw [sum_const,nsmul_eq_mul,Cyclic.card_ticks,Nat.cast_mul,Nat.cast_ofNat]
    exact le_mul_of_one_le_left (by positivity) (by norm_num)
  · rw [sum_comm]
    have hh (θ : ZMod M) :
        (∑ z ∈ Cyclic.ticks V, Kernel.D (B*M) r s (arg B c k m z θ)) ≤ 11*(2*(V:ℝ)) := by
      have h₀ := affine_mean (Nat.mul_pos hb hp) hv hr hs hk hmesh hnd (c+B*m*θ.val)
      simp only [arg, add_assoc]
      exact (div_le_iff₀ (by positivity : (0:ℝ)<2*V)).mp h₀
    apply le_trans (sum_le_sum (fun θ _ => hh θ))
    rw [sum_const,card_univ,ZMod.card,nsmul_eq_mul]
    exact le_of_eq (by ring)

end NTL157.Partner

#print axioms NTL157.Partner.joint_mean
