import NTL157.FoldGeometry

/-! Coalescing face runs uses signed endpoint sums. Interpolate those
integers first, then clip the interpolant at zero and round upward.
The power-of-two stepping rule is a special case. -/
set_option autoImplicit false
namespace NTL157.Node
open Fold

def clipped (x y : ℤ) (k m : ℕ) : ℕ :=
  (max 0 (x*((m:ℤ)-k)+y*k+m-1)).toNat / m

private theorem ceil_scaled (n : ℤ) {m : ℕ} (hm : 0 < m) :
    n ≤ (((max 0 (n+m-1)).toNat / m : ℕ) : ℤ) * m := by
  let a := (max 0 (n+m-1)).toNat
  have h₁ := Nat.mod_lt a hm
  have h₂ := Nat.mod_add_div a m
  rw [mul_comm m] at h₂
  have h₃ : n+m-1 ≤ (a:ℤ) := by unfold a; omega
  change n ≤ ((a / m : ℕ) : ℤ) * m
  rw [← Nat.cast_mul]
  omega

/-- Even when a signed interpolant crosses zero, the integer endpoint
is an upper bound at the corresponding fine cut. -/
theorem clip_bound (x y : ℤ) {k m : ℕ} (_hk : k ≤ m) (hm : 0 < m) :
    mix (pos k m) (x:ℝ) (y:ℝ) ≤ (clipped x y k m : ℝ) := by
  have hm' : (0:ℝ) < m := by exact_mod_cast hm
  have h : x*((m:ℤ)-k)+y*k ≤ (clipped x y k m:ℤ)*m := ceil_scaled _ hm
  have hr : (x:ℝ)*((m:ℝ)-k)+(y:ℝ)*k ≤ (clipped x y k m:ℝ)*m := by exact_mod_cast h
  apply (mul_le_mul_iff_left₀ hm').mp
  refine le_trans (le_of_eq ?_) hr
  unfold mix pos
  field_simp

theorem clip_scaled (x y : ℤ) {k m : ℕ} (hk : k ≤ m) (hm : 0 < m) {τ : ℝ} (ht : 0 < τ) :
    mix (pos k m) ((x:ℝ)/τ) ((y:ℝ)/τ) ≤ (clipped x y k m : ℝ)/τ := by
  refine le_trans (le_of_eq ?_) (div_le_div_of_nonneg_right (clip_bound x y hk hm) ht.le)
  unfold mix
  ring

private theorem whole (x : ℤ) {m : ℕ} (hm : 0 < m) :
    (max 0 (x*(m:ℤ)+m-1)).toNat / m = x.toNat := by
  by_cases hx : 0 ≤ x
  · have he : (x.toNat * m : ℕ) = (x*(m:ℤ)).toNat := by
      rw [Int.toNat_mul hx (by omega),Int.toNat_natCast]
    have hp : 0 ≤ x*(m:ℤ) := mul_nonneg hx (by omega)
    apply Nat.div_eq_of_lt_le
    · rw [he]
      omega
    · rw [add_mul,one_mul,he]
      omega
  · have hp : x*(m:ℤ) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (by omega) (by omega)
    have hz : x.toNat = 0 := by omega
    rw [hz,Nat.div_eq_of_lt (by omega)]

theorem clip_left (x y : ℤ) {m : ℕ} (hm : 0 < m) : clipped x y 0 m = x.toNat := by
  simpa only [clipped,Nat.cast_zero,sub_zero,mul_zero,add_zero] using whole x hm

theorem clip_right (x y : ℤ) {m : ℕ} (hm : 0 < m) : clipped x y m m = y.toNat := by
  simpa only [clipped,sub_self,mul_zero,zero_add] using whole y hm

theorem clip_skip {x y : ℤ} {k m : ℕ} (hx : x ≤ 0) (hy : y ≤ 0)
    (hk : k ≤ m) (hm : 0 < m) : clipped x y k m = 0 := by
  have h₁ : x*((m:ℤ)-k) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg hx (by omega)
  have h₂ : y*(k:ℤ) ≤ 0 := mul_nonpos_of_nonpos_of_nonneg hy (by omega)
  exact Nat.div_eq_of_lt (by omega)

theorem clip_shift (x y : ℤ) (k e : ℕ) :
    clipped x y k (2^e) =
      ((max 0 (x*(2:ℤ)^e+(2:ℤ)^e-1+k*(y-x))).toNat >>> e) := by
  rw [Nat.shiftRight_eq_div_pow,clipped]
  have h : x*((((2^e:ℕ):ℤ))-k)+y*k+((2^e:ℕ):ℤ)-1 =
      x*(2:ℤ)^e+(2:ℤ)^e-1+k*(y-x) := by push_cast; ring
  rw [h]

end NTL157.Node

#print axioms NTL157.Node.clip_bound
#print axioms NTL157.Node.clip_scaled
#print axioms NTL157.Node.clip_left
#print axioms NTL157.Node.clip_right
#print axioms NTL157.Node.clip_skip
#print axioms NTL157.Node.clip_shift
