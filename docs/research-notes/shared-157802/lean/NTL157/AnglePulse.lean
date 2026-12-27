import NTL157.AnglePrime
import NTL157.AngleAtoms

/-! Only the least and greatest occupied primitive slopes matter.
The interval need not be closed, or even have nonempty interior. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

variable {n : ℕ} {β : ℝ} {A : Rule}

def samplePrimitive (n : ℕ) (β : ℝ) : Rule where
  eval := primitive n β
  add f g := by simp only [primitive,add_div,sum_add_distrib]
  scale c f := by simp only [primitive,mul_div_assoc,mul_sum]

theorem log_nn (hn : 1 ≤ n) : 0 ≤ Real.log n :=
  Real.log_nonneg (by exact_mod_cast hn)

theorem Samples.compare (ha : Samples (knots n) 0 1 A) (hn : 1 ≤ n)
    (hb : 0 ≤ β) {P : ℝ → Prop} (h : Interval P) :
    Slack.Q1 * primitive n β (pulse P) ≤ β * Real.log n * A.eval (pulse P) + 84 := by
  have hp := mul_nonneg hb (log_nn hn)
  by_cases he : ∃ t ∈ knots n, P t
  · obtain ⟨a,h₁,b,h₂,hab,hl,hu⟩ := hull h he
    have h₃ := (knots_inside h₁).1.le
    have h₄ := (knots_inside h₂).2.le
    have h₅ := ha.span a b (fun _ _ => h₁) (fun _ _ => h₂)
    rw [min_eq_right h₄,max_eq_right h₃] at h₅
    have heval := h₅.trans (ha.mono _ _ fun t _ _ => hu t)
    apply (mul_le_mul_of_nonneg_left (primitive_mono n β hl) Slack.Q1_pos.le).trans
    exact (primitive_interval hn hb h₃ hab h₄).trans
      (add_le_add_left (mul_le_mul_of_nonneg_left heval hp) _)
  · push Not at he
    have hz : primitive n β (pulse P) = 0 := by
      refine sum_eq_zero fun k hk => ?_
      simp [pulse,he _ (mem_image_of_mem slope (mem_filter.mp hk).1)]
    have hv := ha.nn (f := pulse P) (fun t _ _ => pulse_nn _ t)
    rw [hz,mul_zero]
    exact add_nonneg (mul_nonneg hp hv) (by norm_num)

end NTL157.Angle

#print axioms NTL157.Angle.samplePrimitive
#print axioms NTL157.Angle.Samples.compare
