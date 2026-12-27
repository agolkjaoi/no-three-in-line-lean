import NTL157.PartnerRow

/-! A single first-moment error bound for the anisotropic draw. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Partner
open Finset Excess Anisotropic
open scoped Classical

variable {p H : ℕ} [Fact p.Prime] {ε K U : ℝ}
    (I : Finset Point) (w : Point → ℝ) (f : ZMod p → ℝ)

def error :=
  (∑ q ∈ forms (ZMod p), max (weighted I w (residue p) f q - (∑ i ∈ I, w i) * mean f) 0)
    / (forms (ZMod p)).card

theorem box_excess (h2 : (2:ZMod p) ≠ 0)
    (hH : 0 < H) (hI : ∀ j ∈ I, |j.1| ≤ H ∧ |j.2| ≤ H)
    (hv : ∀ j ∈ I, residue p j ≠ 0)
    (hU : 0 ≤ U) (hw : ∀ j ∈ I, 0 ≤ w j ∧ w j ≤ U)
    (hf : ∀ t, 0 ≤ f t) (hk : ∀ t, f t ≤ K)
    (hε : 0 ≤ ε) (he : 1 ≤ p*ε^2) (hK : K ≤ H*ε^2) :
    error I w f ≤ 27*U*(H:ℝ)^2*ε*(1+mean f) := by
  have hn := mean_pos f hf
  have hfr (t) : 0 ≤ reset f t := by unfold reset; split <;> simp [hf]
  have hkr (t) : reset f t ≤ f t := by unfold reset; split <;> simp [hf]
  have hν := mean_pos _ hfr
  have hm : mean (reset f) ≤ 1+mean f := by
    refine le_trans ?_ (le_add_of_nonneg_left zero_le_one)
    exact div_le_div_of_nonneg_right (sum_le_sum (fun t _ => hkr t)) (by positivity)
  let B := U * (18*(H:ℝ)^2*ε^2*(1+mean f))
  have hb : 0 ≤ B := by unfold B; positivity
  have hrow (i) (hi : i ∈ I) (q : Form (ZMod p)) :
      ∑ j ∈ I with det (residue p j) (residue p i) = 0,
        w j * reset f (eval q (residue p j)) ≤ B := by
    have h := row I (reset f) hH hI hfr (by simp [reset])
      (fun t => (hkr t).trans (hk t)) he hK _ (hv i hi) q
    refine (sum_le_sum (fun j hj => mul_le_mul_of_nonneg_right
      (hw j (mem_filter.mp hj).1).2 (hfr (eval q (residue p j))))).trans ?_
    rw [← mul_sum]
    apply mul_le_mul_of_nonneg_left _ hU
    have hmn : mean (reset f) ≤ mean f :=
      div_le_div_of_nonneg_right (sum_le_sum (fun t _ => hkr t)) (by positivity)
    exact h.trans (mul_le_mul_of_nonneg_left (add_le_add le_rfl hmn) (by positivity))
  have hs : (∑ j ∈ I, w j) ≤ 9*(H:ℝ)^2*U := by
    refine (sum_le_sum (fun j hj => (hw j hj).2)).trans ?_
    rw [sum_const,nsmul_eq_mul]
    exact mul_le_mul_of_nonneg_right (total_box I hH hI) hU
  have hq := anisotropic_excess h2 I w (residue p) f
    (fun j hj => (hw j hj).1) hv hf hb (by
      intro i hi q
      apply le_trans _ (hrow i hi q)
      apply le_of_eq
      apply sum_congr _ (fun _ _ => rfl)
      ext j
      simp)
  have hle : 2 * (error I w f)^2 ≤
      2 * (27*U*(H:ℝ)^2*ε*(1+mean f))^2 := by
    apply hq.trans
    refine (mul_le_mul_of_nonneg_left (mul_le_mul_of_nonneg_left
      (mul_le_mul hs hm hν (by positivity)) hb) (by norm_num : (0:ℝ) ≤ 9)).trans_eq ?_
    unfold B
    ring
  exact le_of_sq_le_sq (by linarith only [hle]) (by positivity)

end NTL157.Partner

#print axioms NTL157.Partner.box_excess
