import NTL157.TuneSpan
import NTL157.TuneMissing
import NTL157.TuneLines

/-! The geometric line-capacity check is independent of n. Within one
cell the number of sampled points exceeds n times the chord by at most
one, even if the real line meets a boundary. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine Finset
open scoped Classical

namespace Density
variable {n : ℕ} (a : Density)

def Chords : Prop :=
  ∀ d ∈ dirs 0 4, ∀ x y : ℝ, ∃ v : Grid 160 → ℝ,
    (∀ i, spans x y d i (v i)) ∧ ∑ i, v i * a.g i ≤ 2 - 1/10000

theorem total_upper : ∑ i, a.g i ≤ 230400 := by
  calc
    _ ≤ ∑ _i : Grid 160, (9:ℝ) := sum_le_sum fun i _ => a.upper i
    _ = _ := by
      rw [sum_const,nsmul_eq_mul,card_univ,Fintype.card_prod,Fintype.card_fin]
      norm_num

theorem line_estimate (h : a.Chords) (p : Grid n) (d : Dir) (hd : d ∈ dirs 0 4) :
    ∑ q ∈ line p d, a.g (pixel2 q) ≤ (n:ℝ)*(2-1/10000) + 230400 := by
  obtain ⟨v,hv,hb⟩ := h d hd (centre p.1) (centre p.2)
  rw [fiber_sum (line p d) pixel2 a.g]
  apply le_trans _ (add_le_add (mul_le_mul_of_nonneg_left hb (Nat.cast_nonneg n))
    a.total_upper)
  rw [mul_sum,← sum_add_distrib]
  refine sum_le_sum fun i _ => ?_
  apply (mul_le_mul_of_nonneg_right (span_card p d i (v i) (hv i)) (a.nonneg i)).trans
  rw [add_mul,one_mul,mul_assoc]

theorem lines (h : a.Chords) (hn : 10^10 ≤ n) (p : Grid n) (d : Dir)
    (hd : d ∈ dirs 0 4) : load p a.sample d ≤ 2 - 3*Slack.gamma/4 := by
  have hb : (10:ℝ)^10 ≤ n := by exact_mod_cast hn
  unfold load sample
  simp only [div_eq_mul_inv (a.g _), ← sum_mul]
  rw [← div_eq_mul_inv, div_le_iff₀ (by linarith only [hb] : 0 < (n:ℝ))]
  unfold Slack.gamma
  linarith only [a.line_estimate h p d hd,hb]

end Density

end NTL157.Tune

#print axioms NTL157.Tune.Density.total_upper
#print axioms NTL157.Tune.Density.line_estimate
#print axioms NTL157.Tune.Density.lines
