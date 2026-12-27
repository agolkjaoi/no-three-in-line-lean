import Mathlib.Data.Int.Interval
import Mathlib.Data.Finset.Prod
import Mathlib.Tactic.Ring

/-!
# Part D5. A discrete bound on the translated boundary

Once the sign of the second coefficient has been fixed, the remaining
domain is a rectangle cut by the diagonal. Coordinate displacements of
at most E can cross the four sides by at most E and the diagonal by at
most 2E. The five integer strips give an exact bound including E = 0.
-/
set_option autoImplicit false
namespace NTL157.Shift
open Finset

def inside (l h a b : ℤ) (p : ℤ × ℤ) : Prop :=
  l ≤ p.1 ∧ p.1 ≤ h ∧ a ≤ p.2 ∧ p.2 ≤ b ∧ p.2 ≤ p.1

private def strip (N D : ℕ) (f : ℤ × ℤ → ℤ × ℤ) : Finset (ℤ × ℤ) :=
  ((Ioc (0:ℤ) D) ×ˢ (Icc (-(N:ℤ)) N)).image f

private theorem strip_size (N D : ℕ) (f : ℤ × ℤ → ℤ × ℤ) :
    (strip N D f).card ≤ D * (2*N+1) := by
  unfold strip
  apply card_image_le.trans
  rw [card_product, Int.card_Ioc, Int.card_Icc]
  exact Nat.mul_le_mul (by omega) (by omega)

private theorem strip_mem {N D : ℕ} {f : ℤ × ℤ → ℤ × ℤ} {p : ℤ × ℤ} (u v : ℤ)
    (hu : 0 < u ∧ u ≤ D) (hv : v.natAbs ≤ N) (h : f (u,v) = p) :
    p ∈ strip N D f :=
  mem_image.mpr ⟨(u,v), mem_product.mpr ⟨mem_Ioc.mpr hu, mem_Icc.mpr (by omega)⟩, h⟩

/-- Count the surplus of a sup-norm enlargement of the domain inside
the ambient box. No condition on the dimensions of the rectangle is
needed, including when an interval is empty or a singleton. -/
theorem edges (s : Finset (ℤ × ℤ)) {N E : ℕ} {l h a b : ℤ}
    (hb : ∀ p ∈ s, p.1.natAbs ≤ N ∧ p.2.natAbs ≤ N)
    (hs : ∀ p ∈ s, ¬inside l h a b p ∧ ∃ z : ℤ × ℤ, inside l h a b z ∧
      (p.1-z.1).natAbs ≤ E ∧ (p.2-z.2).natAbs ≤ E) :
    s.card ≤ 6*E*(2*N+1) := by
  let L := strip N E (fun t => (l-t.1,t.2))
  let H := strip N E (fun t => (h+t.1,t.2))
  let D := strip N E (fun t => (t.2,a-t.1))
  let U := strip N E (fun t => (t.2,b+t.1))
  let R := strip N (2*E) (fun t => (t.2,t.2+t.1))
  have sub : s ⊆ L ∪ (H ∪ (D ∪ (U ∪ R))) := by
    intro p hp
    obtain ⟨hn,z,hz,hx,hy⟩ := hs p hp
    obtain ⟨h1,h2⟩ := hb p hp
    unfold inside at hn hz
    simp only [mem_union]
    by_cases hl : p.1 < l
    · exact Or.inl (strip_mem (l-p.1) p.2 (by omega) h2 (by simp))
    refine Or.inr ?_
    by_cases hh : h < p.1
    · exact Or.inl (strip_mem (p.1-h) p.2 (by omega) h2 (by simp))
    refine Or.inr ?_
    by_cases ha : p.2 < a
    · exact Or.inl (strip_mem (a-p.2) p.1 (by omega) h1 (by simp))
    refine Or.inr ?_
    by_cases hu : b < p.2
    · exact Or.inl (strip_mem (p.2-b) p.1 (by omega) h1 (by simp))
    exact Or.inr (strip_mem (p.2-p.1) p.1 (by omega) h1 (by simp))
  calc
    s.card ≤ (L ∪ (H ∪ (D ∪ (U ∪ R)))).card := card_le_card sub
    _ ≤ E*(2*N+1) + (E*(2*N+1) + (E*(2*N+1) + (E*(2*N+1) + 2*E*(2*N+1)))) := by
      refine (card_union_le _ _).trans (Nat.add_le_add (strip_size _ _ _) ?_)
      refine (card_union_le _ _).trans (Nat.add_le_add (strip_size _ _ _) ?_)
      refine (card_union_le _ _).trans (Nat.add_le_add (strip_size _ _ _) ?_)
      exact (card_union_le _ _).trans (Nat.add_le_add (strip_size _ _ _) (strip_size _ _ _))
    _ = _ := by ring

end NTL157.Shift

#print axioms NTL157.Shift.edges
