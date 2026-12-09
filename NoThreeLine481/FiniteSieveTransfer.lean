import NoThreeLine.FiniteS6

/-! Transfer the angular hypothesis of Theorem 1.1 to the lattice with the
finite sieve chosen by the schedule. The cutoff is uniform in the root and
in all bounded cell weights, including weights at different deadlines. -/
set_option autoImplicit false
noncomputable section
open Set MeasureTheory Filter
open scoped BigOperators Interval

namespace NoThreeLine481
open NoThreeLine PrimitiveLines FiniteDirections GridChord

structure AngularSieve where
  factors : Finset ℕ
  gt_one : ∀ p ∈ factors, 1 < p
  coprime : (factors : Set ℕ).Pairwise Nat.Coprime
  odd : ∀ p ∈ factors, Odd p

namespace AngularSieve

private theorem product_pos (s : AngularSieve) : 0 < ∏ p ∈ s.factors, p :=
  Finset.prod_pos fun p hp => Nat.zero_lt_one.trans (s.gt_one p hp)

private theorem error_nonneg (s : AngularSieve) : 0 ≤ finiteSieveErrorConstant s.factors := by
  unfold finiteSieveErrorConstant finiteSieveAbsoluteFactor
  have hlog := Real.log_nonneg (by exact_mod_cast s.product_pos :
    (1 : ℝ) ≤ (∏ p ∈ s.factors, p : ℕ))
  positivity

private theorem pair_chart_bound {ι : Type*} (s : AngularSieve)
    (S : Finset ι) (R : ι → Rect) (w w' : ι → ℝ) (f : Fin 4) (V H : Finset ℝ)
    (M x y D : ℝ) (n ε η : ℕ) (hM : 0 ≤ M) (hD : finiteSieveDensity s.factors ≤ D)
    (hsep : RectanglesSeparated S R) (hw : ∀ i ∈ S, 0 ≤ w i ∧ w i ≤ M)
    (hw' : ∀ i ∈ S, 0 ≤ w' i ∧ w' i ≤ M) (hR : ∀ i ∈ S, (R i).InUnitSquare)
    (hn : (∏ p ∈ s.factors, p) ≤ n) (hε : ε ≤ 1) (hη : η ≤ 1) :
    primitiveParityK n ε η (pairAngularSquare S R w w' f V H x y) ≤
      (D/3) * (∫ u in (0:ℝ)..1, pairAngularSquare S R w w' f V H x y u) * Real.log n +
      4 * finiteSieveErrorConstant s.factors * (4*(S.card:ℝ)+3)*M^2 := by
  rw [pairAngularSquare_eq_add_weights]
  let v := fun i => w i + w' i
  let g := angularSquare S R v f V H x y
  have hv (i) (hi : i ∈ S) : 0 ≤ v i ∧ v i ≤ 2*M := by
    dsimp [v]
    constructor <;> linarith [(hw i hi).1, (hw i hi).2, (hw' i hi).1, (hw' i hi).2]
  have h2M : 0 ≤ 2*M := by positivity
  have hbv := erased_directionalChord_square_boundedVariationOn S R v f V H (2*M) x y h2M hsep hv hR
  have hbound (u : ℝ) (_ : u ∈ Icc (0:ℝ) 1) : 0 ≤ g u ∧ g u ≤ (2*M)^2 :=
    erased_directionalChord_square_bounds S R v f V H (2*M) x y u h2M hsep hv hR
  have hbase := finite_sieve_BV_upper_bound s.factors n ε η g ((2*M)^2)
    s.gt_one s.coprime s.odd hn hε hη hbv hbound
  have hi := (bv_unit_integral_bounds g ((2*M)^2) hbv hbound).1
  have hlog := Real.log_nonneg (by exact_mod_cast s.product_pos.trans_le hn : (1:ℝ) ≤ n)
  have hmain := mul_le_mul_of_nonneg_right
    (mul_le_mul_of_nonneg_right (div_le_div_of_nonneg_right hD (by norm_num : (0:ℝ) ≤ 3)) hi) hlog
  have hvar := erased_directionalChord_square_variation_real S R v f V H (2*M) x y h2M hsep hv hR
  have herr := mul_le_mul_of_nonneg_left (add_le_add (le_refl ((2*M)^2)) hvar) s.error_nonneg
  apply hbase.trans (add_le_add hmain (herr.trans_eq ?_))
  ring

private def remainder (s : AngularSieve) (m : ℕ) (M : ℝ) : ℝ :=
  ((4*(m:ℝ)+1)*M)^2 + 5*M*((4*(m:ℝ)+1)*M) + 10*M^2 +
    6*finiteSieveErrorConstant s.factors*(4*(m:ℝ)+3)*M^2

private theorem board_bound {ι : Type*} {n : ℕ} (s : AngularSieve)
    (S : Finset ι) (R : ι → Rect) (w : ZPoint → ι → ℝ) (V H : Finset ℝ) (p : Grid n)
    (M D : ℝ) (hM : 0 ≤ M) (hD : finiteSieveDensity s.factors ≤ D)
    (hsep : RectanglesSeparated S R) (hw : ∀ z i, i ∈ S → 0 ≤ w z i ∧ w z i ≤ M)
    (hR : ∀ i ∈ S, (R i).InUnitSquare) (hn : (∏ q ∈ s.factors, q) ≤ n) :
    normalizedPairSum p (maskedTypedBoardWeight S R w V H) ≤
      (D/24) * typedAngularIntegralSum S R w V H p * Real.log n + s.remainder S.card M := by
  have hb := masked_four_family_pair_bound_safe S R w V H p M (s.product_pos.trans_le hn) hM hsep hw hR
  rw [four_family_main_eq_primitiveParityK] at hb
  have hsum := Finset.sum_le_sum (s := (Finset.univ : Finset (Fin 4 × Fin 3)))
    (fun z _ => s.pair_chart_bound S R (w (parity (gridEmbed p))) (typedPartners w p z.2)
      z.1 V H M (normX n (gridEmbed p)) (normY n (gridEmbed p)) D n
      (familyEpsilon z.1 z.2) (familyEta z.1 z.2) hM hD hsep (hw _) (hw _)
      hR hn (familyEpsilon_le _ _) (familyEta_le _ _))
  rw [Finset.sum_add_distrib, Finset.sum_const, ← Finset.sum_mul, ← Finset.mul_sum] at hsum
  simp only [Finset.card_univ, Fintype.card_prod, Fintype.card_fin, nsmul_eq_mul] at hsum
  unfold typedAngularIntegralSum remainder
  linarith only [hb, hsum]

theorem eventually_pair_budget {ι : Type*} (s : AngularSieve)
    (S : Finset ι) (R : ι → Rect) (V H : Finset ℝ) (M D r a : ℝ)
    (hM : 0 ≤ M) (hD : finiteSieveDensity s.factors ≤ D) (hra : r < a)
    (hsep : RectanglesSeparated S R) (hR : ∀ i ∈ S, (R i).InUnitSquare) :
    ∀ᶠ n : ℕ in atTop, ∀ (p : Grid n) (w : ZPoint → ι → ℝ),
      (∀ z i, i ∈ S → 0 ≤ w z i ∧ w z i ≤ M) →
      (D/24)*typedAngularIntegralSum S R w V H p ≤ r →
      normalizedPairSum p (maskedTypedBoardWeight S R w V H) ≤ a*Real.log n := by
  obtain ⟨N, hN⟩ := exists_nat_gt (Real.exp (s.remainder S.card M/(a-r)))
  filter_upwards [eventually_ge_atTop N, eventually_ge_atTop (∏ q ∈ s.factors, q)] with n hn hQ
  intro p w hw hr
  have hn1 : (1:ℝ) ≤ n := by exact_mod_cast s.product_pos.trans_le hQ
  have hlog := Real.log_nonneg hn1
  have hgap := sub_pos.mpr hra
  have hNn : (N:ℝ) ≤ n := by exact_mod_cast hn
  have herr : s.remainder S.card M ≤ Real.log n * (a-r) := by
    apply (div_le_iff₀ hgap).mp
    rw [← Real.log_exp (s.remainder S.card M/(a-r))]
    exact Real.log_le_log (Real.exp_pos _) (hN.le.trans hNn)
  have hb := s.board_bound S R w V H p M D hM hD hsep hw hR hQ
  linarith only [hb, mul_le_mul_of_nonneg_right hr hlog, herr]

#print axioms eventually_pair_budget
end AngularSieve
end NoThreeLine481
