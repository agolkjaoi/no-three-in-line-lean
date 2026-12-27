import NTL157.Normal
import NTL157.SliceCount
import Mathlib.Data.Fintype.Perm
import Mathlib.Data.Int.Interval
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-!
# Counting all short normals at exact height B

There are six coordinate permutations and two signs of the fixed
coordinate. Overlaps between charts can only increase the count.
Within each chart the harmonic sum is charged only to the progression
term of the two-residue bound, so the cubic term has no logarithm.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Four

open Finset
open scoped Classical

private theorem cover {ι α : Type*} (S : Finset α) (T : Finset ι) (P : ι → α → Prop) [∀ i, DecidablePred (P i)]
    (u : ι → ℝ) (hc : ∀ x ∈ S, ∃ i ∈ T, P i x)
    (hu : ∀ i ∈ T, ((S.filter (P i)).card : ℝ) ≤ u i) :
    (S.card : ℝ) ≤ ∑ i ∈ T, u i := by
  have hs : S ⊆ T.biUnion (fun i => S.filter (P i)) := by
    intro x hx
    obtain ⟨i, hi, he⟩ := hc x hx
    exact mem_biUnion.mpr ⟨i, hi, mem_filter.mpr ⟨hx, he⟩⟩
  apply le_trans _ (sum_le_sum hu)
  exact_mod_cast (card_le_card hs).trans card_biUnion_le

private theorem vec_ext_perm (e : Equiv.Perm Ix) {r s : Vec}
    (h₀ : r (e 0) = s (e 0)) (h₁ : r (e 1) = s (e 1)) (h₂ : r (e 2) = s (e 2)) :
    r = s := by
  funext i
  obtain ⟨j, rfl⟩ := e.surjective i
  fin_cases j
  · exact h₀
  · exact h₁
  · exact h₂

variable {p B K : ℕ} [Fact p.Prime]

/-- Fix the chart, the signed top coordinate, and the entire normal. -/
private theorem fixed (hp : 2 < p) (e : Equiv.Perm Ix) (z a b c : ℤ) (S : Finset (Vec × Vec))
    (h : ∀ q ∈ S, Normal p B K q.1 q.2 ∧ q.1 (e 2) = z ∧ a.natAbs ≤ b.natAbs ∧
      q.2 (e 0) = a ∧ q.2 (e 1) = b ∧ q.2 (e 2) = c) :
    (S.card : ℝ) ≤ 2 + (4*B/(p : ℝ))*Stride.weight a b := by
  rcases S.eq_empty_or_nonempty with rfl|⟨w, hw⟩
  · rw [card_empty, Nat.cast_zero, Stride.weight]
    positivity
  obtain ⟨hn, hz, hab, ha, hb, hc⟩ := h w hw
  let f (q : Vec × Vec) := (q.1 (e 0), q.1 (e 1))
  have hf : Set.InjOn f S := by
    intro x hx y hy he
    obtain ⟨_, hx₂, _, ua, ub, uc⟩ := h x hx
    obtain ⟨_, hy₂, _, va, vb, vc⟩ := h y hy
    obtain ⟨h₀, h₁⟩ := Prod.mk.inj he
    exact Prod.ext (vec_ext_perm e h₀ h₁ (hx₂.trans hy₂.symm))
      (vec_ext_perm e (ua.trans va.symm) (ub.trans vb.symm) (uc.trans vc.symm))
  rw [← card_image_of_injOn hf]
  apply SliceCount.bound (B := B) (a := a) (b := b) (c := c) (z := z) hp
    (ha ▸ hn.units (e 0)) (hb ▸ hn.units (e 1)) (hc ▸ hn.units (e 2))
    (hz ▸ hn.nonzero (e 2)) hab
  intro v hv
  obtain ⟨q, hq, rfl⟩ := mem_image.mp hv
  obtain ⟨n, hz', _, ha', hb', hc'⟩ := h q hq
  have hl := (Equiv.sum_comp e (fun i => q.2 i * q.1 i)).trans n.linear
  have hs := (Equiv.sum_comp e (fun i => (q.2 i : ZMod p) * (q.1 i : ZMod p)^2)).trans n.square
  rw [Fin.sum_univ_three, ha', hb', hc', hz'] at hl hs
  exact ⟨n.height.box (e 0), hl, hs⟩

/-- Sum over all signed coefficients. Allowing both orders of the free
coefficients causes at most the factor already present in harmonic_bound. -/
private theorem prices (B K p : ℕ) (I : Finset ℤ)
    (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ K) :
    (∑ d ∈ I ×ˢ (I ×ˢ I), (2 + (4*B/(p : ℝ))*Stride.weight d.2.1 d.2.2)) ≤
      16*(K : ℝ)^3 + 64*B*(K : ℝ)^2*Stride.harm K/p := by
  have hc : (I.card : ℝ) ≤ 2*K := by
    simpa using Stride.multiples hI (by decide : 0 < 1)
  have hs := Stride.harmonic_bound hI
  calc
    _ = (I.card : ℝ) * ((I.card : ℝ)*((I.card : ℝ)*2) +
        (4*B/(p : ℝ))*(∑ i ∈ I, ∑ j ∈ I, Stride.weight i j)) := by
      simp only [sum_product, sum_add_distrib, sum_const, nsmul_eq_mul, ← mul_sum, card_product, Nat.cast_mul]
      ring
    _ ≤ (2*(K : ℝ)) * ((2*(K : ℝ))*(2*K*2) +
        (4*B/(p : ℝ))*(8*K*Stride.harm K)) := by
      have hw : 0 ≤ ∑ i ∈ I, ∑ j ∈ I, Stride.weight i j :=
        sum_nonneg fun _ _ => sum_nonneg fun _ _ => by unfold Stride.weight; positivity
      apply mul_le_mul hc _ (by positivity) (by positivity)
      exact add_le_add (mul_le_mul hc (mul_le_mul_of_nonneg_right hc (by positivity))
        (by positivity) (by positivity)) (mul_le_mul_of_nonneg_left hs (by positivity))
    _ = _ := by ring

private theorem chart (hp : 2 < p) (e : Equiv.Perm Ix) (z : ℤ) (S : Finset (Vec × Vec))
    (h : ∀ q ∈ S, Normal p B K q.1 q.2 ∧ q.1 (e 2) = z ∧
      (q.2 (e 0)).natAbs ≤ (q.2 (e 1)).natAbs) :
    (S.card : ℝ) ≤ 16*(K : ℝ)^3 + 64*B*(K : ℝ)^2*Stride.harm K/p := by
  let I : Finset ℤ := (Icc (-(K : ℤ)) K).erase 0
  have hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ K := by
    intro i hi
    simp only [I, mem_erase, mem_Icc] at hi
    omega
  let P (d : ℤ × ℤ × ℤ) (q : Vec × Vec) :=
    q.2 (e 0) = d.2.1 ∧ q.2 (e 1) = d.2.2 ∧ q.2 (e 2) = d.1
  apply le_trans _ (prices B K p I hI)
  apply cover S _ P
  · intro q hq
    have hn := (h q hq).1
    have hi (i : Ix) : q.2 i ∈ I := by
      have h₀ : q.2 i ≠ 0 := by
        intro he
        exact hn.units i (by rw [he, Int.cast_zero])
      have hb := hn.short i
      exact mem_erase.mpr ⟨h₀, mem_Icc.mpr (by omega)⟩
    exact ⟨(q.2 (e 2), q.2 (e 0), q.2 (e 1)),
      mem_product.mpr ⟨hi _, mem_product.mpr ⟨hi _, hi _⟩⟩, rfl, rfl, rfl⟩
  · intro d _
    apply fixed (K := K) hp e z d.2.1 d.2.2 d.1
    intro q hq
    obtain ⟨hu, ha, hb, hc⟩ := mem_filter.mp hq
    obtain ⟨hn, hz, hab⟩ := h q hu
    exact ⟨hn, hz, by rwa [ha, hb] at hab, ha, hb, hc⟩

/-- Count the pairs (r,l) with exact radial height B and normal height
at most K. The cubic term has no harmonic loss. -/
theorem normal_count (hp : 2 < p) (S : Finset (Vec × Vec))
    (h : ∀ q ∈ S, Normal p B K q.1 q.2) :
    (S.card : ℝ) ≤ 1024 * ((K : ℝ)^3 + B*(K : ℝ)^2*Stride.harm K/p) := by
  let z (b : Bool) : ℤ := if b then B else -(B : ℤ)
  let P (d : Equiv.Perm Ix × Bool) (q : Vec × Vec) :=
    q.1 (d.1 2) = z d.2 ∧ (q.2 (d.1 0)).natAbs ≤ (q.2 (d.1 1)).natAbs
  let u (_ : Equiv.Perm Ix × Bool) := 16*(K : ℝ)^3 + 64*B*(K : ℝ)^2*Stride.harm K/p
  have hc (q : Vec × Vec) (hq : q ∈ S) : ∃ d ∈ univ, P d q := by
    obtain ⟨i, hi⟩ := (h q hq).height.top
    obtain ⟨b, hb⟩ : ∃ b, q.1 i = z b := by
      by_cases hv : 0 ≤ q.1 i
      · exact ⟨true, by simp only [z, if_true]; omega⟩
      · exact ⟨false, by simp [z]; omega⟩
    let e := Equiv.swap (2 : Ix) i
    have he : q.1 (e 2) = z b := by simpa [e] using hb
    rcases le_total (q.2 (e 0)).natAbs (q.2 (e 1)).natAbs with h₁|h₁
    · exact ⟨(e,b), mem_univ _, he, h₁⟩
    · refine ⟨((Equiv.swap (0 : Ix) 1).trans e,b), mem_univ _, ?_, ?_⟩
      · simpa [Equiv.swap_apply_def] using he
      · simpa using h₁
  have hd (d) (_ : d ∈ univ) : ((S.filter (P d)).card : ℝ) ≤ u d := by
    apply chart (K := K) (B := B) hp d.1 (z d.2)
    intro q hq
    exact ⟨h q (mem_filter.mp hq).1, (mem_filter.mp hq).2⟩
  apply le_trans (cover S univ P u hc hd)
  have hn : Fintype.card (Equiv.Perm Ix × Bool) = 12 := by
    rw [Fintype.card_prod, Fintype.card_perm, Fintype.card_bool]
    change (Fintype.card (Fin 3)).factorial * 2 = 12
    rw [Fintype.card_fin]
    decide
  unfold u
  rw [sum_const, nsmul_eq_mul, card_univ, hn]
  have hh : 0 ≤ Stride.harm K := by
    exact sum_nonneg fun _ _ => by positivity
  have h₁ : 0 ≤ B*(K : ℝ)^2*Stride.harm K/p := by positivity
  simp only [div_eq_mul_inv] at h₁ ⊢
  norm_num
  linarith only [h₁, show 0 ≤ (K : ℝ)^3 by positivity]

#print axioms normal_count

end NTL157.Four
