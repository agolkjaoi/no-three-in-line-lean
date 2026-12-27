import NTL157.Normal
import NTL157.Crowding
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-!
# A fixed index set for the ordered witnesses on a high line

Keep the signed range I fixed while the selected set S varies. The pivot
is at zero and its residue is excluded whether or not zero belongs to S.
The order of the three offsets is retained throughout.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Four

open Finset

private abbrev Index := Σ _ : ℤ, Σ _ : ℤ, ℤ

private def indices (p : ℕ) (I : Finset ℤ) : Finset Index :=
  let c := fun i : ℤ => (i : ZMod p)
  let T := Crowding.other I c 0
  T.sigma fun x => (Crowding.other T c x).sigma fun y =>
    Crowding.other (Crowding.other T c x) c y

private def vector (t : Index) : Vec := ![t.1, t.2.1, t.2.2]

private theorem inj : Function.Injective vector := by
  rintro ⟨x,y,z⟩ ⟨u,v,w⟩ he
  have hx : x = u := congrFun he 0
  have hy : y = v := congrFun he 1
  have hz : z = w := congrFun he 2
  subst u v w
  rfl

/-- All ordered offsets whose three residues and zero are pairwise distinct. -/
def triples (p : ℕ) (I : Finset ℤ) : Finset Vec := (indices p I).image vector

theorem mem_triples {p : ℕ} {I : Finset ℤ} {r : Vec} :
    r ∈ triples p I ↔ (∀ i, r i ∈ I) ∧ Distinct p r := by
  rw [triples, mem_image]
  constructor
  · rintro ⟨⟨x,y,z⟩, ht, rfl⟩
    simp only [indices, mem_sigma, Crowding.other, mem_filter, Int.cast_zero] at ht
    obtain ⟨⟨hx, hx₀⟩, ⟨⟨hy, hy₀⟩, hyx⟩, ⟨⟨hz, hz₀⟩, hzx⟩, hzy⟩ := ht
    refine ⟨?_, ⟨?_, ?_⟩⟩
    · intro i
      fin_cases i
      · exact hx
      · exact hy
      · exact hz
    · intro i
      fin_cases i
      · exact hx₀
      · exact hy₀
      · exact hz₀
    · intro i j hij
      fin_cases i <;> fin_cases j
      · exact False.elim (hij rfl)
      · exact hyx.symm
      · exact hzx.symm
      · exact hyx
      · exact False.elim (hij rfl)
      · exact hzy.symm
      · exact hzx
      · exact hzy
      · exact False.elim (hij rfl)
  · rintro ⟨hI, h⟩
    refine ⟨⟨r 0, r 1, r 2⟩, ?_, ?_⟩
    · simp only [indices, mem_sigma, Crowding.other, mem_filter, Int.cast_zero]
      exact ⟨⟨hI 0, h.nz 0⟩, ⟨⟨hI 1, h.nz 1⟩, h.ne 1 0 (by decide)⟩,
        ⟨⟨hI 2, h.nz 2⟩, h.ne 2 0 (by decide)⟩, h.ne 2 1 (by decide)⟩
    · funext i
      fin_cases i <;> rfl

/-- The count of the witnesses in S is a sum of joint membership
indicators over the deterministic triples in I. -/
theorem witness_sum {p : ℕ} [NeZero p] {I S : Finset ℤ} (h : S ⊆ I) :
    (Crowding.witnesses S (fun i => (i : ZMod p)) 0 : ℝ) =
      ∑ r ∈ triples p I, if ∀ i, r i ∈ S then (1 : ℝ) else 0 := by
  have he : (triples p I).filter (fun r => ∀ i, r i ∈ S) = triples p S := by
    ext r
    rw [mem_filter, mem_triples, mem_triples]
    exact ⟨fun ⟨⟨_, hd⟩, hs⟩ => ⟨hs, hd⟩,
      fun ⟨hs, hd⟩ => ⟨⟨fun i => h (hs i), hd⟩, hs⟩⟩
  rw [← sum_filter, he, sum_const, nsmul_eq_mul, mul_one, triples,
    card_image_of_injective _ inj]
  simp only [indices, card_sigma, Crowding.witnesses]

#print axioms mem_triples
#print axioms witness_sum

end NTL157.Four
