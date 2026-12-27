import NTL157.GridLine

/-!
# Counting integer directions at each height

The full square boundary already has only 8h points. Restricting to
primitive vectors and fixing their signs can only decrease the count.
-/

set_option autoImplicit false
namespace NTL157.GridLine
open Finset
open scoped Classical

private def box (h : ℕ) : Finset Dir :=
  Icc (-(h:ℤ)) (h:ℤ) ×ˢ Icc (-(h:ℤ)) (h:ℤ)

private theorem mem_box {h : ℕ} {d : Dir} : d ∈ box h ↔ ht d ≤ h := by
  simp only [box, mem_product, mem_Icc, ht]
  omega

private theorem box_card (h : ℕ) : (box h).card = (2*h+1)^2 := by
  have hc : (Icc (-(h:ℤ)) (h:ℤ)).card = 2*h+1 := by
    rw [Int.card_Icc]
    omega
  rw [box, card_product, hc, sq]

/-- The height-zero shell is empty. At positive height it is contained
in the difference of the two consecutive centered lattice squares. -/
theorem shell_card (h : ℕ) : (shell h).card ≤ 8*h := by
  cases h with
  | zero =>
    have he : shell 0 = ∅ := by
      apply eq_empty_iff_forall_notMem.mpr
      intro d hd
      obtain ⟨hg, hz⟩ := mem_shell.mp hd
      exact (ht_pos hg).ne' hz
    rw [he, card_empty, Nat.mul_zero]
  | succ h =>
    have sub : box h ⊆ box (h+1) := fun _ hd =>
      mem_box.mpr (Nat.le_succ_of_le (mem_box.mp hd))
    have bound : shell (h+1) ⊆ box (h+1) \ box h := by
      intro d hd
      have hh := (mem_shell.mp hd).2
      rw [mem_sdiff, mem_box, mem_box, hh]
      omega
    apply (card_le_card bound).trans
    rw [card_sdiff_of_subset sub, box_card, box_card]
    have he : (2*(h+1)+1)^2 = 8*(h+1)+(2*h+1)^2 := by ring
    omega

/-- Every selected family of eligible directions inherits the same bound
after restriction to one height, including heights outside the family. -/
theorem shell_union_card (H h : ℕ) (S : Finset Dir)
    (hS : ∀ d ∈ S, good d ∧ ht d ≤ H) :
    (S.filter fun d => ht d = h).card ≤ 8*h := by
  apply le_trans _ (shell_card h)
  apply card_le_card
  intro d hd
  obtain ⟨hs, he⟩ := mem_filter.mp hd
  exact mem_shell.mpr ⟨(hS d hs).1, he⟩

end NTL157.GridLine

#print axioms NTL157.GridLine.shell_card
#print axioms NTL157.GridLine.shell_union_card
