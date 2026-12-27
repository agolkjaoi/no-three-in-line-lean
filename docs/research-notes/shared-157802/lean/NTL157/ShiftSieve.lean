import NTL157.Stride

/-! D5. Bounding the extra pairs admitted by a finite sieve.
Use both signs in each coordinate. The two signed counts are squared,
then an elementary telescoping majorant handles the divisor tail. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Shift
open Finset

private theorem divisor_tail (N : ℕ) {u : ℝ} (hp : 0 < u) :
    (2*N / (u+1))^2 ≤ 4*(N:ℝ)^2/u - 4*(N:ℝ)^2/(u+1) := by
  calc
    _ = 4*(N:ℝ)^2 / (u+1)^2 := by rw [div_pow]; ring
    _ ≤ 4*(N:ℝ)^2 / (u*(u+1)) := by
      apply div_le_div_of_nonneg_left (by positivity) (by positivity)
      linarith only [hp]
    _ = _ := by field_simp; ring

theorem sieve (s : Finset (ℤ × ℤ)) {N D : ℕ} (hd : 0 < D)
    (h : ∀ p ∈ s, 0 < p.1.natAbs ∧ p.1.natAbs ≤ N ∧
      0 < p.2.natAbs ∧ p.2.natAbs ≤ N ∧
      ∃ d : ℕ, D < d ∧ (d:ℤ) ∣ p.1 ∧ (d:ℤ) ∣ p.2) :
    (s.card:ℝ) ≤ 4 * (N:ℝ)^2/D := by
  let I := s.image Prod.fst ∪ s.image Prod.snd
  have hI (t : ℤ) (ht : t ∈ I) : 0 < t.natAbs ∧ t.natAbs ≤ N := by
    rcases mem_union.mp ht with ht|ht
    · obtain ⟨p,hp,rfl⟩ := mem_image.mp ht
      exact ⟨(h p hp).1,(h p hp).2.1⟩
    · obtain ⟨p,hp,rfl⟩ := mem_image.mp ht
      exact ⟨(h p hp).2.2.1,(h p hp).2.2.2.1⟩
  let T := fun j : ℕ => I.filter (fun t => D+j+1 ∣ t.natAbs)
  have hs : s ⊆ (range N).biUnion (fun j => T j ×ˢ T j) := by
    intro p hp
    obtain ⟨h₁,h₂,_,_,d,hd',ha,hb⟩ := h p hp
    have ha' := Int.natCast_dvd.mp ha
    have hb' := Int.natCast_dvd.mp hb
    have hn := (Nat.le_of_dvd h₁ ha').trans h₂
    refine mem_biUnion.mpr ⟨d-D-1,mem_range.mpr (by omega),mem_product.mpr ⟨?_,?_⟩⟩
    · exact mem_filter.mpr ⟨mem_union.mpr (.inl (mem_image_of_mem _ hp)),
        by rwa [show D + (d-D-1) + 1 = d by omega]⟩
    · exact mem_filter.mpr ⟨mem_union.mpr (.inr (mem_image_of_mem _ hp)),
        by rwa [show D + (d-D-1) + 1 = d by omega]⟩
  let f := fun j : ℕ => 4*(N:ℝ)^2/((D:ℝ)+j)
  calc
    _ ≤ ∑ j ∈ range N, ((T j ×ˢ T j).card : ℝ) := by
      exact_mod_cast (card_le_card hs).trans card_biUnion_le
    _ ≤ ∑ j ∈ range N, (f j - f (j+1)) := by
      refine sum_le_sum fun j _ => ?_
      rw [card_product,Nat.cast_mul,← sq]
      have hm : ((T j).card : ℝ) * ((D:ℝ) + j + 1) ≤ 2*N := by
        simpa only [T,Nat.cast_add,Nat.cast_one] using
          Stride.multiples hI (show 0 < D+j+1 by omega)
      have hu : 0 < (D:ℝ) + j := by positivity
      apply (pow_le_pow_left₀ (Nat.cast_nonneg _) ((le_div_iff₀ (by positivity)).mpr hm) 2).trans
      simpa only [f,Nat.cast_add,Nat.cast_one,add_assoc] using divisor_tail N hu
    _ ≤ _ := by
      rw [sum_range_sub' f N]
      have hn : 0 ≤ f N := by unfold f; positivity
      simpa only [f,Nat.cast_zero,add_zero] using sub_le_self (f 0) hn

end NTL157.Shift

#print axioms NTL157.Shift.sieve
