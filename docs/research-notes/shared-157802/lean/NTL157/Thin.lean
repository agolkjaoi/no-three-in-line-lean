import NTL157.ThinHeight
import NTL157.ExceptionWeight
import NTL157.Atlas
import NTL157.CrowdTail

/-! D5. Thin signed coefficients. For fixed W there are at most
N possible denominators and 2 floor(N/D) possible signed numerators,
where N = floor(n/ht W). No coprimality assumption is needed. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Thin
open Finset GridLine Exceptional
open scoped Classical

def small (n D : ℕ) (c : Code) : Prop :=
  D*c.2.1.natAbs ≤ n / ht c.2.2

variable {n D : ℕ} {S : Finset Code}

theorem valid_bounds {c : Code} (h : Valid n c) :
    c.2.2 ≠ 0 ∧ ht c.2.2 ≤ n ∧ c.1 ≤ n / ht c.2.2 := by
  obtain ⟨hne,hb⟩ := mem_vectors.mp h.2.2
  refine ⟨hne,hb.trans (Nat.div_le_self _ _),?_⟩
  rw [Nat.le_div_iff_mul_le (height_pos hne),mul_comm]
  exact (Nat.le_div_iff_mul_le h.1.1).mp hb

theorem small_slice (hs : ∀ c ∈ S, Valid n c) (hm : ∀ c ∈ S, small n D c)
    (hd : 0 < D) (W : Dir) :
    (S.filter fun c => c.2.2 = W).card * D ≤ 2 * (n / ht W)^2 := by
  let N := n / ht W
  have bound : (S.filter fun c => c.2.2 = W).card ≤
      (Icc 1 N ×ˢ Four.signed (N/D)).card := by
    apply card_le_card_of_injOn (fun c : Code => (c.1,c.2.1))
    · intro c hc
      obtain ⟨hc,he⟩ := mem_filter.mp hc
      have hv := hs c hc
      refine mem_product.mpr ⟨mem_Icc.mpr ⟨hv.1.1,?_⟩,
        Four.mem_signed.mpr ⟨(num_bounds hv.2.1).1.1,?_⟩⟩
      · unfold N
        rw [← he]
        exact (valid_bounds hv).2.2
      · unfold N
        rw [Nat.le_div_iff_mul_le hd,mul_comm,← he]
        exact hm c hc
    · intro c hc e he h
      obtain ⟨h₁,h₂⟩ := Prod.mk.inj h
      exact Prod.ext h₁ (Prod.ext h₂ ((mem_filter.mp hc).2.trans (mem_filter.mp he).2.symm))
  rw [card_product,Nat.card_Icc,Nat.add_sub_cancel,Four.card_signed] at bound
  calc
    _ ≤ N * (2 * (N/D)) * D := Nat.mul_le_mul_right D bound
    _ = 2 * (N * ((N/D)*D)) := by ring
    _ ≤ 2 * (N*N) := Nat.mul_le_mul_left _ (Nat.mul_le_mul_left _ (Nat.div_mul_le_self N D))
    _ = _ := by rw [sq]

theorem small_card (hs : ∀ c ∈ S, Valid n c) (hm : ∀ c ∈ S, small n D c)
    (hd : 0 < D) :
    (S.card:ℝ)*D ≤ 16*(n:ℝ)^2*Stride.harm n := by
  let T := S.image fun c => c.2.2
  have hT : ∀ W ∈ T, W ≠ 0 ∧ ht W ≤ n := by
    intro W hw
    obtain ⟨c,hc,rfl⟩ := mem_image.mp hw
    obtain ⟨hne,hb,_⟩ := valid_bounds (hs c hc)
    exact ⟨hne,hb⟩
  have he : ∀ c ∈ S, c.2.2 ∈ T := fun c hc => mem_image_of_mem _ hc
  calc
    _ = ∑ _c ∈ S, (D:ℝ) := by rw [sum_const,nsmul_eq_mul]
    _ ≤ ∑ W ∈ T, 2 * ((n / ht W : ℕ):ℝ)^2 := by
      rw [← sum_fiberwise_of_maps_to he]
      refine sum_le_sum fun W _ => ?_
      rw [sum_const,nsmul_eq_mul]
      exact_mod_cast small_slice hs hm hd W
    _ ≤ 2 * (8*(n:ℝ)^2*Stride.harm n) := by
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (height_sum hT) (by norm_num)
    _ = _ := by ring

theorem small_sum (hs : ∀ c ∈ S, Valid n c) (hm : ∀ c ∈ S, small n D c)
    (hd : 0 < D) :
    (∑ _c ∈ S, Exceptional.unit n) ≤ 1296 * Stride.harm n / D := by
  rcases Nat.eq_zero_or_pos n with rfl|hn
  · simp [Exceptional.unit,Stride.harm]
  rw [sum_const,nsmul_eq_mul,Exceptional.unit]
  have hc := small_card hs hm hd
  field_simp
  linarith only [hc]

end NTL157.Thin

#print axioms NTL157.Thin.valid_bounds
#print axioms NTL157.Thin.small_slice
#print axioms NTL157.Thin.small_card
#print axioms NTL157.Thin.small_sum
