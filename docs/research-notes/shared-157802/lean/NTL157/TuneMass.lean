import NTL157.TuneInput

/-! A fixed bound on the number of boundary lines is enough to absorb
all losses in the centre-sampling estimate. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine Finset

structure Density where
  g : Grid 160 → ℝ
  nonneg : ∀ i, 0 ≤ g i
  upper : ∀ i, g i ≤ 9
  total : tableMass*25600 ≤ ∑ i, g i

def massStart (w : ℕ) := 10^12*(1920+9*w)

theorem pixel_price {n w : ℕ} (hn : massStart w ≤ n) :
    (tableMass - tol/2)*n*n + 9*w*n ≤
      ((↑(n/160 - 2:ℕ) : ℝ)^2)*(tableMass*25600) := by
  let k : ℝ := ↑(n/160 - 2:ℕ)
  have hr : (n:ℝ) ≤ 160*k+480 := by
    unfold k
    exact_mod_cast (show n ≤ 160*(n/160 - 2)+480 by omega)
  have hs : (n:ℝ)^2 - 25600*k^2 ≤ 960*n := by
    linarith only [sq_nonneg ((n:ℝ)-160*k),mul_le_mul_of_nonneg_right hr
      (Nat.cast_nonneg n (α := ℝ))]
  have he : (10:ℝ)^12*(1920+9*w) ≤ n := by unfold massStart at hn; exact_mod_cast hn
  have ht := mul_le_mul_of_nonneg_right he (Nat.cast_nonneg n (α := ℝ))
  have hb := mul_le_mul_of_nonneg_left hs (by norm_num [tableMass] : 0 ≤ tableMass)
  have hp := mul_le_mul_of_nonneg_right (by norm_num [tableMass] : tableMass ≤ 2)
    (Nat.cast_nonneg n (α := ℝ))
  unfold tol
  change _ ≤ k^2 * _
  linarith only [hb,hp,ht]

theorem fiber_sum {A B : Type} [Fintype B] [DecidableEq B]
    (S : Finset A) (c : A → B) (g : B → ℝ) :
    (∑ x ∈ S, g (c x)) = ∑ i, ((S.filter fun x => c x = i).card:ℝ)*g i := by
  have h : ∀ x ∈ S, c x ∈ (univ : Finset B) := fun x _ => mem_univ (c x)
  rw [← sum_fiberwise_of_maps_to (g := c) h (fun x => g (c x))]
  refine sum_congr rfl fun i _ => ?_
  rw [← nsmul_eq_mul, ← sum_const]
  exact sum_congr rfl fun _ hx => congrArg g (mem_filter.mp hx).2

theorem Density.sample_sum (a : Density) {n : ℕ} (c : Grid n → Grid 160)
    (hc : ∀ i, (n/160 - 2)^2 ≤ (univ.filter fun x => c x = i).card) :
    (↑(n/160 - 2:ℕ) : ℝ)^2*(tableMass*25600) ≤ ∑ x, a.g (c x) := by
  apply (mul_le_mul_of_nonneg_left a.total (sq_nonneg _)).trans
  rw [mul_sum, fiber_sum univ c a.g]
  exact sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (by exact_mod_cast hc i) (a.nonneg i)

end NTL157.Tune

#print axioms NTL157.Tune.pixel_price
#print axioms NTL157.Tune.fiber_sum
#print axioms NTL157.Tune.Density.sample_sum
