import NTL157.ExceptionBox

/-! Uniform cardinalities for subsets of the actual parameterization.
The box for W depends on the farther coefficient, not on its gcd. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Exceptional
open Finset
open scoped Classical

open GridLine
variable {p n b : ℕ} [Fact p.Prime] {S : Finset Index}

def multiplicity (p b : ℕ) : ℝ :=
  (if p ∣ b then 2*(b:ℝ) else 0) + (if p ≤ 2*b then 6*((b:ℝ)/p) else 0)
    + 2*((b:ℝ)/p^2)

theorem valid_card (hs : ∀ c ∈ S, Valid n c)
    (hb : 1 ≤ b ∧ b ≤ n) :
    ((slice S b).card:ℝ) ≤ 9*((n:ℝ)/b)^2 * (2*b) := by
  have hp : 0 < n/b := Nat.div_pos hb.2 hb.1
  have h1 := Partner.total_box _ hp (in_box _)
  have h2 : ((numerators b).card:ℝ) ≤ 2*b := by exact_mod_cast num_card b
  have h3 : (↑(n/b:ℕ):ℝ) ≤ (n:ℝ)/b :=
    (le_div_iff₀ (by exact_mod_cast (show 0 < b from hb.1) : (0:ℝ)<b)).mpr
      (by exact_mod_cast Nat.div_mul_le_self n b)
  have he : ((slice S b).card:ℝ) ≤
      (numerators b).card*((vectors (n/b)).card:ℝ) + (∅:Finset ℤ).card*((∅:Finset Dir).card:ℝ) := by
    refine project_bound (b := b) _ _ _ _ ?_
    intro c hc
    obtain ⟨hc,he⟩ := mem_filter.mp hc
    exact ⟨he, Or.inl (he ▸ (hs c hc).2)⟩
  simp only [card_empty,Nat.cast_zero,zero_mul,add_zero] at he
  rw [mul_comm (9*((n:ℝ)/b)^2)]
  exact he.trans (mul_le_mul h2 (h1.trans (mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (by positivity) h3 2) (by norm_num))) (by positivity) (by positivity))

theorem bad_card (hs : ∀ c ∈ S, Valid n c) (hd : ∀ c ∈ S, Bad p c)
    (hb : 1 ≤ b ∧ b ≤ n) :
    ((slice S b).card:ℝ) ≤ 9*((n:ℝ)/b)^2 * multiplicity p b := by
  let T := (vectors (n/b)).filter fun W => vec p W = 0
  have he : ((slice S b).card:ℝ) ≤
      (affected p b).card*((vectors (n/b)).card:ℝ) + (numerators b).card*(T.card:ℝ) := by
    refine project_bound (b := b) _ _ _ _ ?_
    intro c hc
    obtain ⟨hm,he⟩ := mem_filter.mp hc
    refine ⟨he,?_⟩
    subst b
    have hv := (hs c hm).2
    rcases hd c hm with h|h|h
    · exact Or.inl ⟨mem_filter.mpr ⟨hv.1,Or.inl h⟩,hv.2⟩
    · exact Or.inl ⟨mem_filter.mpr ⟨hv.1,Or.inr h⟩,hv.2⟩
    · exact Or.inr ⟨hv.1,mem_filter.mpr ⟨hv.2,h⟩⟩
  have hp : 0 < n/b := Nat.div_pos hb.2 hb.1
  have h1 := Partner.total_box _ hp (in_box _)
  have h2 : ((numerators b).card:ℝ) ≤ 2*b := by exact_mod_cast num_card b
  have h3 : (↑(n/b:ℕ):ℝ) ≤ (n:ℝ)/b :=
    (le_div_iff₀ (by exact_mod_cast (show 0 < b from hb.1) : (0:ℝ)<b)).mpr
      (by exact_mod_cast Nat.div_mul_le_self n b)
  have h4 := affected_bound (p := p) b
  have h5 : (T.card:ℝ) ≤ 9*(((n:ℝ)/b)/p)^2 :=
    (zero_card _).trans (mul_le_mul_of_nonneg_left
      (pow_le_pow_left₀ (by positivity) (div_le_div_of_nonneg_right h3 (by positivity)) 2)
      (by norm_num))
  have hu := h1.trans (mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (by positivity) h3 2) (by norm_num))
  refine he.trans ((add_le_add
    (mul_le_mul h4 hu (by positivity) ((Nat.cast_nonneg _).trans h4))
    (mul_le_mul h2 h5 (by positivity) (by positivity))).trans_eq ?_)
  unfold multiplicity
  ring

end NTL157.Exceptional

#print axioms NTL157.Exceptional.valid_card
#print axioms NTL157.Exceptional.bad_card
