import NTL157.OverlapSum

/-! Full simultaneous shifts at distinct labels, including the
sub-half exponent regime. One event covers every shift column. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Overlap
open Frequency Phase Finset
open scoped Classical
variable {A B M r : ℕ} [Fact M.Prime] {Q x y : ℤ}

def failures (M : ℕ) [NeZero M] (A B V r : ℕ) (Q X Y x y : ℤ) : ℝ :=
  ∑ z ∈ Cyclic.ticks V, ((univ.filter fun θ : ZMod M =>
    ¬∀ j : ZMod M, allows A B Q (X+z+B*x*θ.val) (Y+z+B*y*θ.val) (B*r) j).card:ℝ)

theorem d5_mixed (hB : 0 < B) (hQ : 0 < Q)
    (hA : A ≤ M) (hq : (Q:ZMod M) ≠ 0) (hxy : (x:ZMod M) ≠ (y:ZMod M))
    (hr : 2*r ≤ M) (hm : Q.natAbs*A ≤ B*r)
    (X Y : ℤ) {V : ℕ} (hv : 0 < V) (ha : 0 < A) (hp : 0 < r) :
    failures M A B V r Q X Y x y/(2*V*M) ≤
      rate A B V (2*r) M (harmonic (2*A)) := by
  have hp' : (0:ℝ) < 2*r := by positivity
  apply normalize (Nat.cast_pos.mpr ha) (Nat.cast_pos.mpr hv) hp'
    (Nat.cast_pos.mpr (NeZero.pos M))
  unfold failures
  rw [sum_mul]
  apply le_trans _ (mixed_variance hB hQ hA hq hxy hr hm X Y V)
  refine sum_le_sum fun z _ => ?_
  exact shift_failure_bound (M := M) (B := B) (by exact_mod_cast hB) hQ.le
    A r hr univ (fun θ : ZMod M => X+z+B*x*θ.val) (fun θ => Y+z+B*y*θ.val)

theorem d5_threshold (hB : 0 < B) (hQ : 0 < Q)
    (hA : A ≤ M) (hq : (Q:ZMod M) ≠ 0) (hxy : (x:ZMod M) ≠ (y:ZMod M))
    (hr : 2*r ≤ M) (hm : Q.natAbs*A ≤ B*r)
    (X Y : ℤ) {V : ℕ} (hv : 0 < V) (hp : 0 < r)
    {T : ℝ} (ht : 0 < T) (ha : T ≤ A)
    (h₁ : M*T ≤ (A:ℝ)^2*(2*r))
    (h₂ : (B:ℝ)*M*((Nat.log 2 (2*A):ℝ)+2)*T ≤ (A:ℝ)^2*V) :
    failures M A B V r Q X Y x y/(2*V*M) ≤ 15/T := by
  have hf := d5_mixed hB hQ hA hq hxy hr hm X Y hv (Nat.cast_pos.mp (ht.trans_le ha)) hp
  apply hf.trans
  apply bound ht ha (Nat.cast_pos.mpr hv) (by positivity) h₁
  exact le_trans (mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_left (harmonic_log _) (by positivity)) ht.le) h₂

end NTL157.Overlap

#print axioms NTL157.Overlap.d5_mixed
#print axioms NTL157.Overlap.d5_threshold
