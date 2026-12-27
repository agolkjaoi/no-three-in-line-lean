import NTL157.Thin
import NTL157.PartnerPrice
import NTL157.TilingIndex

/-! D5. Padding on a sparse tiling. Repeated uses of the same displacement
cost a multiplicity factor K. The height sum then converts relative tile
area into a single logarithmic loss. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift.Batch
open Finset GridLine
open scoped Classical

variable (s : Batch)

structure Sparse (n : ℕ) (W : Fin s.k → Dir) (K : ℕ) : Prop where
  vectors : ∀ j, W j ≠ 0 ∧ ht (W j) ≤ n
  length : ∀ j, (s.piece j).N ≤ 2*(n / ht (W j))
  nonneg : 0 ≤ s.η
  weight : ∀ j, (s.piece j).weight ≤ Exceptional.unit n
  count : ∀ w, (univ.filter fun j => W j = w).card ≤ K
  error : s.η*K ≤ 1/10^16

variable {n K : ℕ} {W : Fin s.k → Dir}

theorem padding_area (h : s.Sparse n W K) :
    (∑ j, ((s.piece j).N:ℝ)^2) ≤ 32*K*(n:ℝ)^2*Stride.harm n := by
  let T := univ.image W
  have hT : ∀ w ∈ T, w ≠ 0 ∧ ht w ≤ n := by
    intro w hw
    obtain ⟨j,_,rfl⟩ := mem_image.mp hw
    exact h.vectors j
  have he : ∀ j ∈ univ, W j ∈ T := fun j hj => mem_image_of_mem W hj
  rw [← sum_fiberwise_of_maps_to he]
  calc
    _ ≤ ∑ w ∈ T, (4*(K:ℝ)) * ((n / ht w : ℕ):ℝ)^2 := by
      refine sum_le_sum fun w _ => ?_
      calc
        _ ≤ ∑ _j ∈ univ.filter (fun j => W j = w), (2*((n / ht w : ℕ):ℝ))^2 := by
          refine sum_le_sum fun j hj => ?_
          rw [← (mem_filter.mp hj).2]
          exact pow_le_pow_left₀ (by positivity) (by exact_mod_cast h.length j) _
        _ ≤ K * (2*((n / ht w : ℕ):ℝ))^2 := by
          rw [sum_const,nsmul_eq_mul]
          exact mul_le_mul_of_nonneg_right (Nat.cast_le.mpr (h.count w)) (sq_nonneg _)
        _ = _ := by ring
    _ ≤ (4*(K:ℝ)) * (8*(n:ℝ)^2*Stride.harm n) := by
      rw [← mul_sum]
      exact mul_le_mul_of_nonneg_left (Thin.height_sum hT) (by positivity)
    _ = _ := by ring

theorem padding_harm (h : s.Sparse n W K) (hn : 0 < n) :
    s.padding ≤ 2592*(s.η*K)*Stride.harm n := by
  have he := h.nonneg
  calc
    _ ≤ ∑ j, Exceptional.unit n * (s.η * ((s.piece j).N:ℝ)^2) :=
      sum_le_sum fun j _ => mul_le_mul_of_nonneg_right (h.weight j) (by positivity)
    _ ≤ Exceptional.unit n * (s.η * (32*K*(n:ℝ)^2*Stride.harm n)) := by
      rw [← mul_sum,← mul_sum]
      exact mul_le_mul_of_nonneg_left
        (mul_le_mul_of_nonneg_left (s.padding_area h) he) (by unfold Exceptional.unit; positivity)
    _ = _ := by unfold Exceptional.unit; field_simp; ring

theorem padding_le (h : s.Sparse n W K) (hn : 0 < n) (hl : 1 ≤ Real.log n) :
    s.padding ≤ Partner.margin n := by
  have hh : 0 ≤ Stride.harm n := by
    unfold Stride.harm
    exact sum_nonneg fun _ _ => by positivity
  have hc := mul_le_mul_of_nonneg_right h.error hh
  have ht := (Stride.harm_log n).trans (Partner.binary_bound hn hl)
  unfold Partner.margin Slack.gamma
  linarith only [s.padding_harm h hn,hc,ht,hl]

end NTL157.Shift.Batch

#print axioms NTL157.Shift.Batch.padding_area
#print axioms NTL157.Shift.Batch.padding_harm
#print axioms NTL157.Shift.Batch.padding_le
