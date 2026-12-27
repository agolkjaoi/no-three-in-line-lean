import NTL157.OverlapWindow
import NTL157.OverlapTicks
import NTL157.OverlapPartners

/-! Count intersections of two windows at all signed pivot ticks.
Each nonempty intersection has size at most the width of one window. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Overlap
open Frequency Finset
open scoped Classical
variable {A B M r : ℕ} [NeZero M] {Q : ℤ}

theorem window_pair (hB : 0 < B) (hQ : 0 < Q)
    (hr : 2*r ≤ M) (hm : Q.natAbs*A ≤ B*r)
    (X Y : ℤ) (V : ℕ) (i k : Fin A × Fin A) (hd : 0 < (D i k).natAbs) :
    (∑ z ∈ Cyclic.ticks V, ((W (M := M) B Q X Y (B*r) z i ∩
      W B Q X Y (B*r) z k).card:ℝ)) ≤
      9*(2*(r:ℝ))^2*((V:ℝ)/M + (B:ℝ)*(1/((D i k).natAbs:ℝ))) := by
  let G := B*M
  let R := 2*(B*r)
  let d := Q*D i k
  let c := intercept Q X Y i k
  let T := (Cyclic.ticks V).filter fun z => ∃ t : ℤ,
    -(R:ℤ) ≤ d*z+c-G*t ∧ d*z+c-G*t ≤ R
  have hB' : 0 < (B:ℤ) := by exact_mod_cast hB
  have hs : ∀ z ∈ Cyclic.ticks V, (W (M := M) B Q X Y (B*r) z i ∩
      W B Q X Y (B*r) z k).Nonempty → z ∈ T := by
    intro z hz hn
    refine mem_filter.mpr ⟨hz,?_⟩
    have hw := necessary (d := d) rfl hn
    unfold R G c
    push_cast
    exact hw
  have hn : d.natAbs = Q.natAbs * (D i k).natAbs := Int.natAbs_mul _ _
  have hl : (D i k).natAbs ≤ d.natAbs := by
    rw [hn]
    exact Nat.le_mul_of_pos_left _ (by omega)
  have ht : d.natAbs ≤ R := by
    rw [hn]
    apply (Nat.mul_le_mul_left _ (D_bound i k)).trans
    unfold R
    nlinarith only [hm]
  have h₁ := ticks_bound (V := V) (show d ≠ 0 by omega) (Nat.mul_pos hB (NeZero.pos M)) ht c
  have h₂ := div_le_div_of_nonneg_left (Nat.cast_nonneg (α := ℝ) R)
    (Nat.cast_pos.mpr hd) (Nat.cast_le.mpr hl)
  apply (row_charge hB' hr Q X Y i k (Cyclic.ticks V) T hs).trans
  calc
    _ ≤ (9*((V:ℝ)*R/G + (R:ℝ)/(D i k).natAbs)) * (2*r) :=
      mul_le_mul_of_nonneg_right (h₁.trans (by gcongr)) (by positivity)
    _ = _ := by
      have hM := NeZero.pos M
      unfold G R
      push_cast
      field_simp

end NTL157.Overlap
#print axioms NTL157.Overlap.window_pair
