import NTL157.Stride
import NTL157.ShortIndex
import NTL157.PartnerRow
import NTL157.GridLine

/-! Signed numerators in a fixed denominator slice. Both i and b-i
are nonzero, so their exceptional sets start only at 2b ≥ p. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Exceptional
open Finset
open scoped Classical


abbrev Index := ℕ × ℤ × GridLine.Dir

def numerators (b : ℕ) := (Cyclic.ticks b).erase 0

def Off (p b : ℕ) (i : ℤ) := p ∣ i.natAbs ∨ p ∣ ((b:ℤ)-i).natAbs

variable {b p : ℕ} {i : ℤ}

theorem num_bounds (hi : i ∈ numerators b) :
    (0 < i.natAbs ∧ i.natAbs ≤ b) ∧
    (0 < ((b:ℤ)-i).natAbs ∧ ((b:ℤ)-i).natAbs ≤ 2*b) := by
  rw [numerators,mem_erase,Cyclic.ticks,mem_Ico] at hi
  omega

theorem num_card (b : ℕ) : (numerators b).card ≤ 2*b := by
  exact (card_le_card (erase_subset _ _)).trans_eq (Cyclic.card_ticks _)

theorem large_of_off (hi : i ∈ numerators b) (ho : Off p b i) : p ≤ 2*b := by
  obtain ⟨⟨hu,hv⟩,⟨hw,hh⟩⟩ := num_bounds hi
  rcases ho with h|h
  · exact (Nat.le_of_dvd hu h).trans (by omega)
  · exact (Nat.le_of_dvd hw h).trans hh

theorem off_card (hp : 0 < p) (b : ℕ) :
    (((numerators b).filter (Off p b)).card : ℝ) ≤
      if p ≤ 2*b then 6*((b:ℝ)/p) else 0 := by
  split
  · let g : ℤ → ℤ := fun i => (b:ℤ)-i
    let s := (numerators b).filter (fun i => p ∣ i.natAbs)
    let t := (numerators b).filter (fun i => p ∣ (g i).natAbs)
    have h1 : (s.card:ℝ)*p ≤ 2*b :=
      Stride.multiples (fun _ hi => (num_bounds hi).1) hp
    have h2 : (t.card:ℝ)*p ≤ 2*((2*b:ℕ):ℝ) := by
      have hi : Function.Injective g := by intro i j h; unfold g at h; omega
      have he : t.image g = ((numerators b).image g).filter (fun j => p ∣ j.natAbs) := by
        ext j
        simp only [t,mem_image,mem_filter]
        constructor
        · rintro ⟨k,⟨hk,hd⟩,rfl⟩
          exact ⟨⟨k,hk,rfl⟩,hd⟩
        · rintro ⟨⟨k,hk,rfl⟩,hd⟩
          exact ⟨k,⟨hk,hd⟩,rfl⟩
      rw [← card_image_of_injective t hi, he]
      apply Stride.multiples _ hp
      intro j hj
      obtain ⟨k,hk,rfl⟩ := mem_image.mp hj
      exact (num_bounds hk).2
    have hh : (numerators b).filter (Off p b) ⊆ s ∪ t := by
      intro j hj
      obtain ⟨hj,h|h⟩ := mem_filter.mp hj
      · exact mem_union_left _ (mem_filter.mpr ⟨hj,h⟩)
      · exact mem_union_right _ (mem_filter.mpr ⟨hj,h⟩)
    apply (Nat.cast_le.mpr ((card_le_card hh).trans (card_union_le s t))).trans
    rw [Nat.cast_add,← mul_div_assoc,le_div_iff₀ (by positivity : (0:ℝ)<p)]
    push_cast at h2
    linarith only [h1,h2]
  · rename_i ho
    have hz : (numerators b).filter (Off p b) = ∅ := eq_empty_of_forall_notMem fun _ hj =>
      ho (large_of_off (mem_filter.mp hj).1 (mem_filter.mp hj).2)
    simp [hz]

end NTL157.Exceptional

#print axioms NTL157.Exceptional.num_bounds
#print axioms NTL157.Exceptional.num_card
#print axioms NTL157.Exceptional.large_of_off
#print axioms NTL157.Exceptional.off_card
