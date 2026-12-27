import NTL157.Normal
import NTL157.Primitive
import NTL157.HeightSum
import Mathlib.Data.Finset.Max

/-!
# From primitive height bins to all signed triples

A displacement with three nonzero, distinct residues admits a positive
scale and a primitive direction. Within each scale, division by the
scale is injective on the corresponding displacements. For the sum
across bins, coverage and nonnegative weights suffice.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Four

open Finset
open scoped Classical

private def direction (g : ℕ) (d : Vec) : Vec := fun i => d i / (g : ℤ)

private def belongs (p g B : ℕ) (d : Vec) : Prop :=
  ¬ p ∣ g ∧ Primitive.prim (direction g d) ∧ Distinct p (direction g d) ∧
  Height (direction g d) B ∧ (fun i => (g : ℤ)*direction g d i) = d

private theorem covers {p N : ℕ} {d : Vec} (hd : Distinct p d)
    (hN : ∀ i, (d i).natAbs ≤ N) :
    ∃ g ∈ Icc 1 N, ∃ B ∈ Icc 1 (N/g), belongs p g B d := by
  obtain ⟨g, r, hg, hr, he, hpg, hn, hi⟩ := Primitive.factor_residues hd.nz
    (fun i j h => Classical.byContradiction fun hne => hd.ne i j hne h)
  obtain ⟨j, _, hj⟩ := exists_max_image (univ : Finset Ix) (fun i => (r i).natAbs) univ_nonempty
  have hB : 0 < (r j).natAbs := Int.natAbs_pos.mpr (by
    intro hz
    exact hn j (by rw [hz, Int.cast_zero]))
  have hprod : (r j).natAbs * g ≤ N := by
    have h := hN j
    rwa [he j, Int.natAbs_mul, Int.natAbs_natCast, mul_comm] at h
  have hgN : g ≤ N := (Nat.le_mul_of_pos_left _ hB).trans hprod
  have hdir : direction g d = r := by
    funext i
    unfold direction
    rw [he i, Int.mul_ediv_cancel_left _ (show (g : ℤ) ≠ 0 by positivity)]
  refine ⟨g, mem_Icc.mpr ⟨hg, hgN⟩, (r j).natAbs,
    mem_Icc.mpr ⟨hB, (Nat.le_div_iff_mul_le hg).mpr hprod⟩, ?_⟩
  rw [belongs, hdir]
  exact ⟨hpg, hr, ⟨hn, fun _ _ hne h => hne (hi h)⟩,
    ⟨fun i => hj i (mem_univ i), j, rfl⟩, (funext he).symm⟩

/-- Convert a bound C B² in each primitive bin into 2 C N³ for any
finite set of good signed displacements. The bin estimate only needs
directions that rescale to a displacement in the original set. -/
theorem group_count {p N : ℕ} (S : Finset Vec) (w : Vec → ℝ) {C : ℝ} (hC : 0 ≤ C)
    (hd : ∀ d ∈ S, Distinct p d) (hN : ∀ d ∈ S, ∀ i, (d i).natAbs ≤ N)
    (hw : ∀ d ∈ S, 0 ≤ w d)
    (bins : ∀ g ∈ Icc 1 N, ¬ p ∣ g → ∀ B ∈ Icc 1 (N/g), ∀ A : Finset Vec,
      (∀ r ∈ A, Primitive.prim r ∧ Distinct p r ∧ Height r B ∧ (fun i => (g:ℤ)*r i) ∈ S) →
      (∑ r ∈ A, w (fun i => (g:ℤ)*r i)) ≤ C*(B:ℝ)^2) :
    (∑ d ∈ S, w d) ≤ 2*C*(N:ℝ)^3 := by
  let X (g B : ℕ) := ∑ d ∈ S, if belongs p g B d then w d else 0
  have hx (g : ℕ) (hg : g ∈ Icc 1 N) (B : ℕ) (hB : B ∈ Icc 1 (N/g)) :
      X g B ≤ C*(B:ℝ)^2 := by
    by_cases hp : p ∣ g
    · have hn (d : Vec) : ¬ belongs p g B d := fun h => h.1 hp
      simp only [X, if_neg (hn _), sum_const_zero]
      positivity
    let D := S.filter (belongs p g B)
    have he (d : Vec) (hd' : d ∈ D) : (fun i => (g : ℤ)*direction g d i) = d :=
      (mem_filter.mp hd').2.2.2.2.2
    have hinj : Set.InjOn (direction g) D := by
      intro d h₁ e h₂ h
      exact (he d h₁).symm.trans ((congrArg (fun r : Vec => fun i => (g:ℤ)*r i) h).trans (he e h₂))
    have ha : ∀ r ∈ D.image (direction g), Primitive.prim r ∧ Distinct p r ∧ Height r B ∧
        (fun i => (g:ℤ)*r i) ∈ S := by
      intro r hr
      obtain ⟨d, hd', rfl⟩ := mem_image.mp hr
      obtain ⟨hS, _, hprim, hdis, hht, heq⟩ := mem_filter.mp hd'
      exact ⟨hprim, hdis, hht, heq.symm ▸ hS⟩
    have hu := bins g hg hp B hB _ ha
    rw [sum_image hinj] at hu
    unfold X
    rw [← sum_filter]
    apply le_trans _ hu
    exact le_of_eq (sum_congr rfl fun d hd' => congrArg w (he d hd').symm)
  apply le_trans _ (HeightSum.witnesses N X hC hx)
  unfold X
  simp_rw [sum_comm (s := Icc 1 (N / _)) (t := S)]
  rw [sum_comm]
  refine sum_le_sum fun d hds => ?_
  obtain ⟨g,hg,B,hB,hyes⟩ := covers (hd d hds) (hN d hds)
  have hnn (g B : ℕ) : 0 ≤ if belongs p g B d then w d else 0 := by
    split
    · exact hw d hds
    · exact le_rfl
  apply le_trans _ (single_le_sum (fun j _ => sum_nonneg (fun k _ => hnn j k)) hg)
  apply le_trans _ (single_le_sum (fun k _ => hnn g k) hB)
  exact (if_pos hyes).symm.le

#print axioms group_count

end NTL157.Four
