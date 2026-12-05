import NoThreeLine.MaskedAreaRiemann
import NoThreeLine.SpecifiedClockChordInput
import NoThreeLine481.DiscreteReduction

/-! Transfer a fixed rectangular terminal field to growing boards. The chord
majorant may use a coarser partition than the field used to compute the mass. -/
set_option autoImplicit false
noncomputable section
open Filter
open scoped Topology BigOperators

namespace NoThreeLine481.BinaryBoardSchedule
open NoThreeLine AuxiliaryODE FinitePhase PrimitiveLines FiniteDirections GridArea GridChord
  SpecifiedBoardCount SectionHeight

def terminal {n J : ℕ} (b : BinaryBoardSchedule n J) (q : Grid n) : ℝ :=
  b.schedule.cumulative (fun j => b.mask j q) b.schedule.total

private theorem eventually_error_lt (C δ : ℝ) (hδ : 0 < δ) :
    ∀ᶠ n : ℕ in atTop, C/(n:ℝ) < δ := by
  obtain ⟨N, hN⟩ := exists_nat_gt (C/δ)
  filter_upwards [eventually_ge_atTop N, eventually_ge_atTop 1] with n hn hn₁
  have hnR : 0 < (n:ℝ) := by exact_mod_cast (show 0 < n from hn₁)
  apply (div_lt_iff₀ hnR).2
  rw [mul_comm]
  exact (div_lt_iff₀ hδ).1 (hN.trans_le (by exact_mod_cast hn))

theorem mass_tendsto_of_terminal_field {ι : Type*} {J : ℕ} (boards : ∀ n, BinaryBoardSchedule n J)
    (S : Finset ι) (R : ι → Rect) (w : ZPoint → ι → ℝ) (V H : Finset ℝ) (M : ℝ)
    (hM : 0 ≤ M) (hsep : RectanglesSeparated S R) (hR : ∀ i ∈ S, (R i).InUnitSquare)
    (hw : ∀ z i, i ∈ S → 0 ≤ w z i ∧ w z i ≤ M)
    (hfield : ∀ᶠ n in atTop, ∀ q, (boards n).terminal q = maskedTypedBoardWeight S R w V H q) :
    Tendsto (fun n => (boards n).mass) atTop (𝓝 ((1/4:ℝ)*typedAreaIntegralSum S R w)) := by
  apply Metric.tendsto_nhds.mpr
  intro δ hδ
  filter_upwards [hfield, eventually_ge_atTop 1,
    eventually_error_lt (M*(12*(S.card:ℝ)+V.card+H.card)) δ hδ] with n ht hn herr
  have h := masked_board_normalized_area_error n S R w V H M hn hM hsep hR hw
  rw [maskedTypedAreaIntegralSum_eq] at h
  rw [Real.dist_eq]
  change |(∑ q : Grid n, (boards n).terminal q)/(n:ℝ)^2 - _| < δ
  simp_rw [ht]
  exact h.trans_lt herr

/-- The two chord ceilings leave fixed positive gaps below the discrete
thresholds. One lattice error bound works for every root and every line. -/
theorem eventually_line_caps_of_chords {ι : Type*} {J : ℕ}
    (P : ReductionParameters) (boards : ∀ n, BinaryBoardSchedule n J)
    (S : Finset ι) (R : ι → Rect) (w : ZPoint → ι → ℝ) (M D O : ℝ)
    (hM : 0 ≤ M) (hsep : RectanglesSeparated S R) (hR : ∀ i ∈ S, (R i).InUnitSquare)
    (hw : ∀ z i, i ∈ S → |w z i| ≤ M) (hD : D < P.H) (hO : O < P.lam)
    (hdom : ∀ᶠ n in atTop, ∀ q, (boards n).terminal q ≤ typedBoardWeight S R w q)
    (hchord : ∀ᶠ n in atTop, ∀ (p : Grid n) (L : RootBoardLineIndex p),
      (specified P.Γ L.val → shellChord S R w p (rootBoardLineDirection p L) /
        (2*(rootLineHeight p L:ℝ)) ≤ D) ∧
      (¬specified P.Γ L.val → shellChord S R w p (rootBoardLineDirection p L) /
        (2*(rootLineHeight p L:ℝ)) ≤ O)) :
    ∀ᶠ n in atTop,
      (∀ L ∈ specifiedBoardLines n P.Γ, (∑ q ∈ L.val, (boards n).terminal q)/(n:ℝ) ≤ P.H) ∧
      (∀ (p : Grid n) (L : RootBoardLineIndex p), ¬specified P.Γ L.val →
        (∑ q ∈ L.val.val.erase p, (boards n).terminal q)/(n:ℝ) ≤ P.lam) := by
  let C := (4*(S.card:ℝ)+2)*M
  filter_upwards [hdom, hchord, eventually_ge_atTop 1,
    eventually_error_lt C (P.H-D) (sub_pos.mpr hD),
    eventually_error_lt C (P.lam-O) (sub_pos.mpr hO)] with n hdomn hcn hn heD heO
  have hfull (p : Grid n) (L : RootBoardLineIndex p) :
      (∑ q ∈ L.val.val, (boards n).terminal q)/(n:ℝ) ≤
        shellChord S R w p (rootBoardLineDirection p L)/(2*(rootLineHeight p L:ℝ)) + C/n := by
    simpa only [one_mul, C] using fullLineInput_le_scaled_chord S R w p L (boards n).terminal
      M 1 hn hM zero_le_one hsep hw hR (fun q _ => by simpa only [one_mul] using hdomn q)
  constructor
  · intro L hL
    have hs := (Finset.mem_filter.mp hL).2
    obtain ⟨p, hp, _⟩ := hs
    let Lp : RootBoardLineIndex p := ⟨L, hp⟩
    have h := (hcn p Lp).1 ((Finset.mem_filter.mp hL).2)
    exact (hfull p Lp).trans (by linarith only [h, heD])
  · intro p L hL
    have h := (hcn p L).2 hL
    have hnon (q : Grid n) : 0 ≤ (boards n).terminal q := (boards n).schedule.cumulative_nonneg
      _ (fun j => ((boards n).mask_bounds j q).1) _ (boards n).schedule.total_nonneg
    have herase := Finset.sum_le_sum_of_subset_of_nonneg
      (Finset.erase_subset p L.val.val) (fun q _ _ => hnon q)
    exact (div_le_div_of_nonneg_right herase (Nat.cast_nonneg n)).trans
      ((hfull p L).trans (by linarith only [h, heO]))

#print axioms mass_tendsto_of_terminal_field
#print axioms eventually_line_caps_of_chords
end NoThreeLine481.BinaryBoardSchedule
