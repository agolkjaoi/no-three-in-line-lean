import NTL157.ExceptionIndex

/-! Count the exceptional codes at fixed b in a full box. This
bound will apply unchanged to any subset of actual predecessors. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Exceptional
open Finset
open scoped Classical

open GridLine

def vectors (H : ℕ) : Finset Dir :=
  ((Icc (-(H:ℤ)) H) ×ˢ (Icc (-(H:ℤ)) H)).erase 0

theorem mem_vectors {H : ℕ} {W : Dir} :
    W ∈ vectors H ↔ W ≠ 0 ∧ ht W ≤ H := by
  rw [vectors,mem_erase,mem_product,mem_Icc,mem_Icc,ht,max_le_iff]
  refine and_congr_right fun _ => ?_
  omega

theorem in_box (H : ℕ) (W : Dir) (hw : W ∈ vectors H) :
    |W.1| ≤ H ∧ |W.2| ≤ H := by
  have hl := (mem_vectors.mp hw).2
  unfold ht at hl
  exact ⟨abs_le.mpr (by omega),abs_le.mpr (by omega)⟩

variable {p H : ℕ} [Fact p.Prime]

theorem zero_card (H : ℕ) :
    (((vectors H).filter fun W => vec p W = 0).card : ℝ) ≤ 9*((H:ℝ)/p)^2 := by
  rcases le_or_gt p H with h|h
  · exact Partner.fibre h (vectors H) (in_box _) 0
  · have he : ((vectors H).filter fun W => vec p W = 0) = ∅ := by
      refine eq_empty_of_forall_notMem fun W hw => ?_
      obtain ⟨hw,he⟩ := mem_filter.mp hw
      obtain ⟨hne,hh⟩ := mem_vectors.mp hw
      unfold ht at hh
      have h1 : (W.1:ZMod p) = 0 := congrArg Prod.fst he
      have h2 : (W.2:ZMod p) = 0 := congrArg Prod.snd he
      rw [ZMod.intCast_zmod_eq_zero_iff_dvd] at h1 h2
      exact hne (Prod.ext (Int.eq_zero_of_dvd_of_natAbs_lt_natAbs h1 (by omega))
        (Int.eq_zero_of_dvd_of_natAbs_lt_natAbs h2 (by omega)))
    rw [he,card_empty,Nat.cast_zero]
    positivity

def Bad (p : ℕ) (c : Index) :=
  (p ∣ c.1) ∨ Off p c.1 c.2.1 ∨ vec p c.2.2 = 0

def Valid (n : ℕ) (c : Index) :=
  (1 ≤ c.1 ∧ c.1 ≤ n) ∧ c.2.1 ∈ numerators c.1 ∧ c.2.2 ∈ vectors (n/c.1)

def slice (S : Finset Index) (b : ℕ) := S.filter fun c => c.1 = b

theorem project_bound {S : Finset Index} {b : ℕ}
    (s t : Finset ℤ) (v w : Finset Dir)
    (hS : ∀ c ∈ S, c.1 = b ∧
      ((c.2.1 ∈ s ∧ c.2.2 ∈ v) ∨ (c.2.1 ∈ t ∧ c.2.2 ∈ w))) :
    (S.card:ℝ) ≤ s.card*(v.card:ℝ) + t.card*(w.card:ℝ) := by
  have h : S.card ≤ ((s ×ˢ v) ∪ (t ×ˢ w)).card := by
    refine card_le_card_of_injOn Prod.snd ?_ ?_
    · intro c hc
      change c.2 ∈ (s ×ˢ v) ∪ (t ×ˢ w)
      rw [mem_union,mem_product,mem_product]
      exact (hS c hc).2
    · intro c hc d hd he
      exact Prod.ext ((hS c hc).1.trans (hS d hd).1.symm) he
  have hh := h.trans (card_union_le _ _)
  rw [card_product,card_product] at hh
  exact_mod_cast hh

def affected (p b : ℕ) : Finset ℤ :=
  (numerators b).filter fun i => p ∣ b ∨ Off p b i

theorem affected_bound (b : ℕ) :
    ((affected p b).card:ℝ) ≤
      (if p ∣ b then 2*(b:ℝ) else 0) + (if p ≤ 2*b then 6*((b:ℝ)/p) else 0) := by
  by_cases hd : p ∣ b
  · rw [if_pos hd]
    refine le_add_of_le_of_nonneg ?_ (by split <;> positivity)
    exact_mod_cast (card_le_card (show affected p b ⊆ numerators b from filter_subset _ _)).trans
      (num_card b)
  · simpa [affected,hd] using off_card (NeZero.pos p) b

end NTL157.Exceptional

#print axioms NTL157.Exceptional.mem_vectors
#print axioms NTL157.Exceptional.in_box
#print axioms NTL157.Exceptional.zero_card
#print axioms NTL157.Exceptional.project_bound
#print axioms NTL157.Exceptional.affected_bound
