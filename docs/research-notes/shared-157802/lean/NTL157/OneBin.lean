import NTL157.NormalPrice
import NTL157.NormalCount
import NTL157.BinCost
import Mathlib.Algebra.BigOperators.Group.Finset.Sigma

/-!
D3. Sum over short normals in one bin of fixed scale and exact height.
The same vector r may admit several normals. A union bound suffices.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset Excess Anisotropic
open scoped Classical

private def box (K : ℕ) : Finset Vec :=
  let J := Icc (-(K:ℤ)) (K:ℤ)
  (J ×ˢ J ×ˢ J).image fun y : ℤ × ℤ × ℤ => ![y.1, y.2.1, y.2.2]

private theorem box_mem {K : ℕ} {l : Vec} (h : ∀ i, (l i).natAbs ≤ K) :
    l ∈ box K := by
  have ht (i : Ix) : l i ∈ Icc (-(K:ℤ)) (K:ℤ) :=
    mem_Icc.mpr (by have := h i; omega)
  refine mem_image.mpr ⟨(l 0,l 1,l 2), mem_product.mpr ⟨ht 0,
    mem_product.mpr ⟨ht 1,ht 2⟩⟩, ?_⟩
  funext i
  fin_cases i <;> rfl

variable {p M n B : ℕ} [Fact p.Prime] [NeZero M] {R : ℝ} {d : Point p}

def price (p n : ℕ) (R : ℝ) :=
  1179648 * ((p:ℝ)*R + ((Nat.log 2 (4*n) : ℝ)+2)) / ((p:ℝ)/R)^3

theorem price_nonneg (p n : ℕ) {R : ℝ} (hr : 0 ≤ R) : 0 ≤ price p n R := by
  unfold price
  positivity

theorem bin_count (hp : 2 < p) (hB : 0 < B) (hn : B ≤ n)
    (hR : 0 < R) (h1 : R ≤ 1) (mesh : (p:ℝ)*B ≤ M*R)
    (hd : d ≠ 0) (u : Quad p → ℝ) (A : Finset Vec)
    (good : ∀ r ∈ A, Primitive.prim r ∧ Distinct p r ∧ Height r B)
    (E : Vec → Finset (Quad p × ZMod M))
    (lift : ∀ r ∈ A, ∀ o ∈ E r, o ∈ sample p M ∧
      ∃ s, Tube p r s (eval o.1 d) ((o.2.val:ℝ)/M + u o.1) (2*R)) :
    (∑ r ∈ A, ((E r).card:ℝ)) ≤ (sample p M).card * (price p n R * (B:ℝ)^2) := by
  let K : ℕ := ⌊4*(B:ℝ)*R⌋₊
  have hk : (K:ℝ) ≤ 4*(B:ℝ)*R := Nat.floor_le (by positivity)
  have hkn : K ≤ 4*n := by
    have hb : (B:ℝ) ≤ n := by exact_mod_cast hn
    have hm := mul_le_mul_of_nonneg_left h1 (show (0:ℝ) ≤ 4*B by positivity)
    have hl : (K:ℝ) ≤ 4*(n:ℝ) := by linarith only [hm,hb,hk]
    exact_mod_cast hl
  let T := (A ×ˢ box K).filter (fun q => Normal p B K q.1 q.2)
  let H (q : Vec × Vec) := (matchPairs M q.1 q.2 d u R).image
    (fun o => (⟨q.1,o⟩ : Σ _r : Vec, Quad p × ZMod M))
  have sub : A.sigma E ⊆ T.biUnion H := by
    rintro ⟨r,o⟩ h
    obtain ⟨ha, ho⟩ := mem_sigma.mp h
    obtain ⟨hs, s, hw⟩ := lift r ha o ho
    have hz := eval_ne_zero (mem_product.mp hs).1 hd
    have hN := normal (good r ha).2.1 (good r ha).2.2 hw hz (K := K) (by
      intro m hm
      apply Nat.le_floor
      linarith only [hm])
    have ht : (r,cross r s) ∈ T :=
      mem_filter.mpr ⟨mem_product.mpr ⟨ha,box_mem hN.short⟩,hN⟩
    exact mem_biUnion.mpr ⟨_, ht, mem_image.mpr ⟨o,
      mem_filter.mpr ⟨hs, mem_filter.mpr ⟨mem_univ _, s, hw, rfl⟩⟩,rfl⟩⟩
  have ht := normal_count (B := B) (K := K) hp T (fun _ h => (mem_filter.mp h).2)
  have hb : ∀ q ∈ T, ((H q).card:ℝ) ≤ (sample p M).card *
      (18*R/((p:ℝ)^2*B)) := by
    intro q h
    have ha := good q.1 (mem_product.mp (mem_filter.mp h).1).1
    apply le_trans _ (match_total ha.2.1 ha.1 ha.2.2 hd hB hR mesh q.2 u)
    exact Nat.cast_le.mpr card_image_le
  calc
    _ ≤ ∑ q ∈ T, ((H q).card:ℝ) := by
      have h := (card_le_card sub).trans card_biUnion_le
      rw [card_sigma] at h
      exact_mod_cast h
    _ ≤ ∑ _q ∈ T, (sample p M).card * (18*R/((p:ℝ)^2*B)) := sum_le_sum hb
    _ = (sample p M).card * (T.card * (18*R/((p:ℝ)^2*B))) := by
      rw [sum_const,nsmul_eq_mul,mul_left_comm]
    _ ≤ _ := by
      apply mul_le_mul_of_nonneg_left _ (Nat.cast_nonneg _)
      exact (mul_le_mul_of_nonneg_right ht (by positivity)).trans
        (bin_cost (by omega) hB hR hk hkn)

end NTL157.Four

#print axioms NTL157.Four.price_nonneg
#print axioms NTL157.Four.bin_count
