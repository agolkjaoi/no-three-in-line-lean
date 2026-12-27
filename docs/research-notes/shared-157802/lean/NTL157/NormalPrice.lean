import NTL157.Tube

/-!
D3. A single normal has one anisotropic field value. Conditional on any
form with this value, the phase lies in a short cyclic interval. Both
factors are explicit finite counts, with no exceptional translates.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset Excess Anisotropic
open scoped Classical

abbrev Quad (p : ℕ) := Form (ZMod p)
abbrev Point (p : ℕ) := ZMod p × ZMod p
variable {p B : ℕ} [Fact p.Prime] {M : ℕ} [NeZero M] {R : ℝ}
  {r : Vec} {d : Point p}

def sample (p M : ℕ) [Fact p.Prime] [NeZero M] :=
  (forms (ZMod p)) ×ˢ (univ : Finset (ZMod M))

def matchPairs (M : ℕ) [NeZero M] (r l : Vec) (d : Point p) (u : Quad p → ℝ) (R : ℝ) :=
  (sample p M).filter fun o => o.2 ∈ matchSet M r l (eval o.1 d) (u o.1) R

theorem sample_card :
    (sample p M).card = (forms (ZMod p)).card*M := by
  rw [sample, card_product, card_univ, ZMod.card]

theorem single_value (hd : d ≠ 0) {σ : ZMod p} (hs : σ ≠ 0) :
    (((forms (ZMod p)).filter fun q => eval q d = σ).card : ℝ) ≤
      2 * (forms (ZMod p)).card / (p:ℝ) := by
  have ht := Fact.out (p := p.Prime)
  have ht' := ht.two_le
  have hh := uniform_eval hd hs
  rw [ZMod.card] at hh
  have hc : p ≤ 2*(p-1) := by omega
  apply (le_div_iff₀ (by positivity : (0:ℝ) < p)).mpr
  have hc' : (p:ℝ) ≤ 2*((p-1:ℕ):ℝ) := by exact_mod_cast hc
  rw [hh, Nat.cast_mul, mul_comm _ (p:ℝ), ← mul_assoc]
  apply le_trans (mul_le_mul_of_nonneg_right hc' (Nat.cast_nonneg _))
  apply le_of_eq
  congr 3
  ext t
  simp

theorem match_total (hr : Distinct p r) (hpr : Primitive.prim r) (hb : Height r B)
    (hd : d ≠ 0) (hB : 0 < B) (hR : 0 < R) (mesh : (p:ℝ)*B ≤ M*R)
    (l : Vec) (u : Quad p → ℝ) :
    ((matchPairs M r l d u R).card:ℝ) ≤ (sample p M).card *
      (18*R/((p:ℝ)^2*B)) := by
  have hp := Fact.out (p := p.Prime) |>.pos
  rcases (matchPairs M r l d u R).eq_empty_or_nonempty with h|⟨⟨q,x⟩,hx⟩
  · rw [h, card_empty, Nat.cast_zero]
    positivity
  obtain ⟨hq,hx⟩ := mem_filter.mp hx
  obtain ⟨s,hs,es⟩ := (mem_filter.mp hx).2
  have hq' : eval q d ≠ 0 := eval_ne_zero (mem_product.mp hq).1 hd
  let A := (forms (ZMod p)).filter fun t => eval t d = eval q d
  let F := fun t : Quad p => ({t} : Finset (Quad p)) ×ˢ matchSet M r l (eval t d) (u t) R
  have sub : matchPairs M r l d u R ⊆ A.biUnion F := by
    rintro ⟨t,y⟩ hty
    obtain ⟨ht,hy⟩ := mem_filter.mp hty
    obtain ⟨w,hw,ew⟩ := (mem_filter.mp hy).2
    have he := sigma_unique hr hw hs (ew.trans es.symm)
    exact mem_biUnion.mpr ⟨t, mem_filter.mpr ⟨(mem_product.mp ht).1,he⟩,
      mem_product.mpr ⟨mem_singleton_self _,hy⟩⟩
  calc
    _ ≤ ∑ t ∈ A, ((F t).card:ℝ) := by
      exact_mod_cast (card_le_card sub).trans card_biUnion_le
    _ ≤ ∑ _t ∈ A, 9*M*R/((p:ℝ)*B) := by
      refine sum_le_sum fun t _ => ?_
      simp only [F, card_product, card_singleton, one_mul]
      exact match_count hr hpr hb hB hR mesh l _ _
    _ ≤ 2 * (forms (ZMod p)).card / (p:ℝ) * (9*M*R/((p:ℝ)*B)) := by
      rw [sum_const, nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (single_value hd hq') (by positivity)
    _ = _ := by
      rw [sample_card, Nat.cast_mul]
      field_simp
      ring

end NTL157.Four

#print axioms NTL157.Four.sample_card
#print axioms NTL157.Four.single_value
#print axioms NTL157.Four.match_total
