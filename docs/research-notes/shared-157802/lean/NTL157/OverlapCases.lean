import NTL157.OverlapMixed
import NTL157.OverlapSame

/-! D5. Bound the same simultaneous-shift failure probability in the
simple-frequency, common-label and wide-window regimes. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Overlap
open Frequency Phase Finset
open scoped Classical

theorem d5_simple {A B V M r : ℕ} [Fact M.Prime] {Q x y : ℤ}
    (hB : 0 < B) (hQ : 0 < Q) (hA : A ≤ M) (hq : (Q:ZMod M) ≠ 0)
    (hxy : (x:ZMod M) ≠ 0 ∨ (y:ZMod M) ≠ 0)
    (hr : 2*r ≤ M) (X Y : ℤ) {T : ℝ} (ht : 0 < T) (hv : 0 < V)
    (h : (M:ℝ)*T ≤ (A:ℝ)*(2*r)) :
    failures M A B V r Q X Y x y / (2*V*M) ≤ 1/T := by
  have hm : (0:ℝ) < M := Nat.cast_pos.mpr (NeZero.pos M)
  apply (div_le_div_iff₀ (by positivity) ht).mpr
  rw [one_mul,failures,sum_mul]
  have hsize : (∑ _z ∈ Cyclic.ticks V, (M:ℝ)) = 2*V*M := by
    rw [sum_const, nsmul_eq_mul, Cyclic.card_ticks, Nat.cast_mul, Nat.cast_ofNat]
  rw [← hsize]
  refine sum_le_sum fun z _ => ?_
  let S := univ.filter fun θ : ZMod M =>
    ¬∀ j : ZMod M, allows A B Q (X+z+B*x*θ.val) (Y+z+B*y*θ.val) (B*r) j
  have hf : S.card*A*(2*r) ≤ M^2 := d5_half (M := M) (B := B) (by exact_mod_cast hB)
    hQ.le (X+z) (Y+z) x y hA hr hq hxy
  apply le_of_mul_le_mul_right _ hm
  calc
    (S.card : ℝ) * T * M = S.card * ((M:ℝ)*T) := by ring
    _ ≤ (S.card:ℝ) * (A*(2*(r:ℝ))) := mul_le_mul_of_nonneg_left h (Nat.cast_nonneg _)
    _ ≤ (M:ℝ) * M := by rw [← mul_assoc, ← sq]; exact_mod_cast hf

theorem d5_common {A B V M r Q R : ℕ} [Fact M.Prime]
    (hB : 0 < B) (hQ : 0 < Q) (reach : B*M ≤ Q*A*R) (step : Q*V ≤ 2*B*r)
    {T : ℝ} (ht : 0 < T) (hv : 0 < V) (h : (R:ℝ)*T ≤ V) :
    failures M A B V r Q 0 0 0 0 / (2*V*M) ≤ 1/T := by
  have hm : (0:ℝ) < M := Nat.cast_pos.mpr (NeZero.pos M)
  let P := fun z : ℤ => ¬∀ j : ZMod M, allows A B Q z z ((B:ℤ)*r) j
  have hf : (((Cyclic.ticks V).filter P).card:ℝ) ≤ 2 * (R:ℝ) := by
    exact_mod_cast same_failure hB hQ reach step
  have e : failures M A B V r Q 0 0 0 0 = ((Cyclic.ticks V).filter P).card * (M:ℝ) := by
    rw [failures, natCast_card_filter, sum_mul]
    refine sum_congr rfl fun z _ => ?_
    simp only [zero_add, mul_zero, zero_mul, add_zero]
    change (((univ : Finset (ZMod M)).filter fun _ => P z).card:ℝ) =
      (if P z then (1:ℝ) else 0)*M
    by_cases hp : P z <;> simp [hp, ZMod.card]
  apply (div_le_div_iff₀ (by positivity) ht).mpr
  rw [e,one_mul]
  calc
    _ ≤ 2 * (R:ℝ) * M * T :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right hf hm.le) ht.le
    _ = 2 * ((R:ℝ)*T) * M := by ring
    _ ≤ _ := mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_left h (by norm_num)) hm.le

theorem d5_wide {A B V M r Q : ℕ} [Fact M.Prime]
    (hr : M ≤ 2*r) (X Y x y : ℤ) : failures M A B V r Q X Y x y = 0 := by
  unfold failures
  refine sum_eq_zero fun z _ => ?_
  simp [allows_wide A B Q _ _ hr]

end NTL157.Overlap

#print axioms NTL157.Overlap.d5_simple
#print axioms NTL157.Overlap.d5_common
#print axioms NTL157.Overlap.d5_wide
