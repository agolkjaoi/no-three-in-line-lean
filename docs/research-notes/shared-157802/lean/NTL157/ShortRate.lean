import NTL157.ShortTests
import NTL157.ShiftLaw

/-! Conditional counts and the joint pivot probability. The choice of
the smaller bound is outside the integral and does not require a case
split on the exponents. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Short
open Finset
open scoped Classical

namespace Triple
variable (d : Triple) {M V : ℕ} [Fact M.Prime] {z : ℤ} {θ : ZMod M}

def cap (V : ℕ) :=
  if d.x = d.y then
    if d.c = d.x then 0 else 2*d.J * (2*(2*d.J*d.W)+1)
  else min (d.J*(2*d.J+1) * (2*(2*d.J*d.W)+1))
           ((32*d.J+1) * (2*(2*d.J*(d.W+V))+1))

theorem count_le (h : d.Check M V) (hz : |z| ≤ V) :
    d.count M z ≤ d.cap V := by
  unfold cap
  split
  · rename_i hxy
    split
    · rename_i hc
      have he : ∀ t : ZMod M, ¬ d.Bad z t := by
        rintro t ⟨b,i,_,hf,_⟩
        exact hf (by simp [freq,hc,hxy])
      simp [count,he]
    · exact d.gap_count h hxy _
  · exact le_min (d.pair_count h _) (d.freq_count h hz)

def fee (z : ℤ) (θ : ZMod M) : ℝ := if d.Bad z θ then 1 else 0

theorem fee_bound (h : d.Check M V) (hv : 0 < V) :
    (∑ z ∈ Cyclic.ticks V, ∑ θ : ZMod M, d.fee z θ) / (2*V*M) ≤ (d.cap V:ℝ)/M := by
  have hm : 0 < (M:ℝ) := by exact_mod_cast NeZero.pos M
  have hp : 0 < (2:ℝ)*V := by positivity
  have hz (z : ℤ) (hz : z ∈ Cyclic.ticks V) :
      (∑ θ : ZMod M, d.fee z θ) ≤ (d.cap V:ℝ) := by
    have hu := d.count_le h (z := z) (by
      rw [Cyclic.ticks,mem_Ico] at hz
      exact abs_le.mpr ⟨hz.1,hz.2.le⟩)
    unfold count at hu
    rw [← show ((univ.filter fun t : ZMod M => d.Bad z t).card:ℝ) =
      ∑ t : ZMod M, d.fee z t by rw [natCast_card_filter]; rfl]
    exact_mod_cast hu
  rw [div_le_div_iff₀ (mul_pos hp hm) hm]
  refine (mul_le_mul_of_nonneg_right (sum_le_sum hz) hm.le).trans_eq ?_
  rw [sum_const,nsmul_eq_mul,Cyclic.card_ticks,Nat.cast_mul,Nat.cast_ofNat]
  ring

end Triple

end NTL157.Short

#print axioms NTL157.Short.Triple.count_le
#print axioms NTL157.Short.Triple.fee_bound
