import NTL157.ExceptionBox

/-! D5. Count all nonzero displacement vectors, including nonprimitive
multiples and both orientations. The same bound holds after any restriction
of the displacement set. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Thin
open Finset GridLine Exceptional
open scoped Classical

theorem height_pos {W : Dir} (hW : W ≠ 0) : 0 < ht W := by
  unfold ht
  by_contra! h
  exact hW (Prod.ext (show W.1 = (0:ℤ) by omega) (show W.2 = (0:ℤ) by omega))

private theorem vector_count (h : ℕ) : (vectors h).card = 4*h*(h+1) := by
  have hc : (Icc (-(h:ℤ)) (h:ℤ)).card = 2*h+1 := by
    rw [Int.card_Icc]
    omega
  unfold vectors
  rw [card_erase_of_mem,card_product,hc]
  · rw [show (2*h+1)*(2*h+1) = 4*h*(h+1)+1 by ring]
    omega
  · exact mem_product.mpr ⟨mem_Icc.mpr (by change -(h:ℤ) ≤ 0 ∧ (0:ℤ) ≤ h; omega),
      mem_Icc.mpr (by change -(h:ℤ) ≤ 0 ∧ (0:ℤ) ≤ h; omega)⟩

theorem height_count (T : Finset Dir) {h : ℕ} (hh : 0 < h) :
    (T.filter fun W => ht W = h).card ≤ 8*h := by
  obtain ⟨k,rfl⟩ := Nat.exists_eq_succ_of_ne_zero hh.ne'
  have sub : vectors k ⊆ vectors (k+1) := by
    intro W hw
    obtain ⟨hne,hb⟩ := mem_vectors.mp hw
    exact mem_vectors.mpr ⟨hne,Nat.le_succ_of_le hb⟩
  have bound : (T.filter fun W => ht W = k+1) ⊆ vectors (k+1) \ vectors k := by
    intro W hw
    have he := (mem_filter.mp hw).2
    have hn : W ≠ 0 := by
      intro hz
      subst W
      simp [ht] at he
    rw [mem_sdiff,mem_vectors,mem_vectors,he]
    exact ⟨⟨hn,le_rfl⟩,fun h => Nat.not_succ_le_self _ h.2⟩
  apply (card_le_card bound).trans
  rw [card_sdiff_of_subset sub,vector_count,vector_count,
    show 4*(k+1)*(k+1+1) = 8*(k+1) + 4*k*(k+1) by ring]
  omega

theorem height_sum {n : ℕ} {T : Finset Dir} (hT : ∀ W ∈ T, W ≠ 0 ∧ ht W ≤ n) :
    (∑ W ∈ T, ((n / ht W : ℕ):ℝ)^2) ≤ 8*(n:ℝ)^2*Stride.harm n := by
  have he : ∀ W ∈ T, ht W ∈ Icc 1 n :=
    fun W hw => mem_Icc.mpr ⟨height_pos (hT W hw).1,(hT W hw).2⟩
  rw [← sum_fiberwise_of_maps_to he,Stride.harm,mul_sum]
  refine sum_le_sum fun h hh => ?_
  have hp : 0 < h := (mem_Icc.mp hh).1
  have hd : ((n / h : ℕ):ℝ) ≤ (n:ℝ)/h :=
    (le_div_iff₀ (by positivity : (0:ℝ)<h)).mpr (by exact_mod_cast Nat.div_mul_le_self n h)
  calc
    _ ≤ ∑ _ ∈ T.filter (fun W => ht W = h), ((n:ℝ)/h)^2 := by
      refine sum_le_sum fun W hw => ?_
      rw [(mem_filter.mp hw).2]
      exact pow_le_pow_left₀ (by positivity) hd 2
    _ ≤ 8*(h:ℝ) * ((n:ℝ)/h)^2 := by
      rw [sum_const,nsmul_eq_mul]
      exact mul_le_mul_of_nonneg_right (by exact_mod_cast height_count T hp) (by positivity)
    _ = _ := by field_simp

end NTL157.Thin

#print axioms NTL157.Thin.height_pos
#print axioms NTL157.Thin.height_count
#print axioms NTL157.Thin.height_sum
