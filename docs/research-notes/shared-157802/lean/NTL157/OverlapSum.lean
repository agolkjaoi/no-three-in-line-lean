import NTL157.OverlapPair
import NTL157.OverlapRate
import NTL157.OverlapVariance

/-! The only dependence on the length of the list of signed differences
in the concentration term is a harmonic sum. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Overlap
open Frequency Phase Finset
open scoped Classical
variable {A B M r : ℕ} [Fact M.Prime] {Q x y : ℤ}

theorem collisions (hB : 0 < B) (hQ : 0 < Q)
    (hA : A ≤ M) (hq : (Q:ZMod M) ≠ 0) (hxy : (x:ZMod M) ≠ (y:ZMod M))
    (hr : 2*r ≤ M) (hm : Q.natAbs*A ≤ B*r)
    (X Y : ℤ) (V : ℕ) (i : Fin A × Fin A) :
    (∑ k ∈ partners M Q x y i, ∑ z ∈ Cyclic.ticks V,
      ((W (M := M) B Q X Y (B*r) z i ∩ W B Q X Y (B*r) z k).card:ℝ)) ≤
      charge A B V (2*r) M (harmonic (2*A)) := by
  let S := partners M Q x y i
  have hc : (S.card:ℝ) ≤ A := Nat.cast_le.mpr (partners_card hA hq hxy i)
  have hs : (∑ k ∈ S, 1 / ((D i k).natAbs:ℝ)) ≤ 2 * harmonic (2*A) :=
    partners_sum hA hq hxy i
  calc
    _ ≤ ∑ k ∈ S, 9*(2*(r:ℝ))^2*((V:ℝ)/M + (B:ℝ)*(1/((D i k).natAbs:ℝ))) :=
      sum_le_sum fun k hk => window_pair hB hQ hr hm X Y V i k (D_pos hA hq hxy i hk)
    _ ≤ 9*(2*(r:ℝ))^2*((A:ℝ)*((V:ℝ)/M) + (B:ℝ)*(2*harmonic (2*A))) := by
      rw [← mul_sum,sum_add_distrib,sum_const,nsmul_eq_mul,← mul_sum]
      apply mul_le_mul_of_nonneg_left _ (by positivity)
      exact add_le_add (mul_le_mul_of_nonneg_right hc (by positivity))
        (mul_le_mul_of_nonneg_left hs (Nat.cast_nonneg _))
    _ = _ := by unfold charge; ring

theorem mixed_variance (hB : 0 < B) (hQ : 0 < Q)
    (hA : A ≤ M) (hq : (Q:ZMod M) ≠ 0) (hxy : (x:ZMod M) ≠ (y:ZMod M))
    (hr : 2*r ≤ M) (hm : Q.natAbs*A ≤ B*r)
    (X Y : ℤ) (V : ℕ) :
    let μ := (A:ℝ)*A*(2*r)/M
    (∑ z ∈ Cyclic.ticks V, ∑ θ : ZMod M, ∑ j : ZMod M,
      ((count A B Q (X + z + B*x*θ.val) (Y + z + B*y*θ.val) (B*r) j:ℝ) - μ)^2) ≤
      (A:ℝ)*A*M*(2*V*(2*r)+charge A B V (2*r) M (harmonic (2*A))) := by
  have h := overlap_variance (Cyclic.ticks V)
    (W (A := A) (M := M) B Q X Y (B*r)) (frequency Q x y)
    (fun z _ i => W_card (by exact_mod_cast hB) hr Q X Y z i)
    (collisions hB hQ hA hq hxy hr hm X Y V)
  simp only [Fintype.card_prod,Fintype.card_fin,Cyclic.card_ticks,
    Nat.cast_mul,Nat.cast_ofNat] at h
  intro μ
  simp_rw [count_eq_total]
  exact h

end NTL157.Overlap

#print axioms NTL157.Overlap.collisions
#print axioms NTL157.Overlap.mixed_variance
