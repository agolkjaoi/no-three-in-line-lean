import NTL157.TuneInput

/-! All but a fixed finite family of capacity tests follow directly
from the mass cap. Start at the least index, avoiding a factor of two. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune

open NoThreeLine GridLine Finset
open scoped Classical

variable {n : ℕ}

theorem card_five (x : Grid n) (d : Dir) (hd : 5 ≤ ht d) :
    (line x d).card ≤ (n-1)/5 + 1 := by
  obtain ⟨z,hz,hmin⟩ := exists_min_image (line x d) (idx x d) ⟨x, GridLine.self x d⟩
  let k : ℤ := idx x d z
  let m : ℕ := (n-1)/5
  have hc : (line x d).card ≤ (Icc k (k+(m:ℤ))).card := by
    apply card_le_card_of_injOn (idx x d) _ (index_inj x d)
    intro y hy
    have he := GridLine.length (step_sub (spec hy) (spec hz))
    have ha := (Nat.mul_le_mul_left _ hd).trans_lt he
    have hl := hmin y hy
    apply mem_Icc.mpr
    unfold k m
    omega
  rw [Int.card_Icc] at hc
  unfold m at hc
  omega

namespace Raw
variable (b : Raw n)

def Capacity : Prop :=
  ∀ x, ∀ d ∈ dirs 0 4, load x b.b d ≤ 2 - 3*Slack.gamma/4

theorem all_lines (hc : b.Capacity) (hn : 50 ≤ n) (x : Grid n) {d : Dir}
    (hd : good d) : load x b.b d ≤ 2 - 3*Slack.gamma/4 := by
  by_cases h : ht d ≤ 4
  · exact hc x d (mem_dirs.mpr ⟨hd,ht_pos hd,h⟩)
  have he := card_five x d (by omega)
  have hb : 5*((line x d).card:ℝ) ≤ n+4 := by
    exact_mod_cast (show 5*(line x d).card ≤ n+4 by omega)
  have hp : (50:ℝ) ≤ n := by exact_mod_cast hn
  calc
    _ ≤ ∑ _y ∈ line x d, (9:ℝ)/n := sum_le_sum fun y _ => b.weight y
    _ = (line x d).card * ((9:ℝ)/n) := by rw [sum_const,nsmul_eq_mul]
    _ ≤ _ := by
      rw [← mul_div_assoc,div_le_iff₀ (by linarith only [hp] : 0 < (n:ℝ))]
      unfold Slack.gamma
      linarith only [hb,hp]

end Raw

end NTL157.Tune

#print axioms NTL157.Tune.card_five
#print axioms NTL157.Tune.Raw.all_lines
