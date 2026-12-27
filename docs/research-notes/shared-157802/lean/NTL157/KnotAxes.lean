import NTL157.TuneChords

/-! Axis chords before wall deletion. A half-open strip owns its
lower boundary, so at an internal edge exactly one strip contributes.
Outside the strips the total load vanishes. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

def Axes (a : Density) : Prop :=
  (∀ i, (∑ j, a.g (i,j)) ≤ 160*(2-1/10000)) ∧
  (∀ j, (∑ i, a.g (i,j)) ≤ 160*(2-1/10000))

private def strip (x : ℝ) (i : Fin 160) : Prop :=
  (i.val:ℝ) ≤ 160*x ∧ 160*x < (i.val:ℝ)+1

private def width (x : ℝ) (i : Fin 160) : ℝ :=
  if strip x i then 1/160 else 0

private theorem strip_unique {x : ℝ} {i j : Fin 160} (hi : strip x i)
    (hj : strip x j) : i = j := by
  have hl : i.val < j.val+1 := by exact_mod_cast hi.1.trans_lt hj.2
  have hr : j.val < i.val+1 := by exact_mod_cast hj.1.trans_lt hi.2
  exact Fin.ext (by omega)

private theorem width_nn (x : ℝ) (i : Fin 160) : 0 ≤ width x i := by
  unfold width
  split <;> norm_num

private theorem strip_sum (x : ℝ) (g : Fin 160 → Fin 160 → ℝ)
    (h : ∀ i, (∑ j, g i j) ≤ 160*(2-1/10000)) :
    (∑ i, ∑ j, width x i * g i j) ≤ 2-1/10000 := by
  simp only [← mul_sum]
  by_cases he : ∃ i, strip x i
  · obtain ⟨i,hi⟩ := he
    rw [sum_eq_single_of_mem i (mem_univ _)]
    · rw [width,if_pos hi]
      linarith only [h i]
    · intro j _ hj
      rw [width,if_neg (fun h' => hj (strip_unique h' hi)),zero_mul]
  · push Not at he
    simp only [width,if_neg (he _),zero_mul,sum_const_zero]
    norm_num

private theorem strip_span {m : ℤ} {x a b z : ℝ} (hm : 0 < m)
    (ha : z ≤ 160*(x+a*m)) (hb : 160*(x+b*m) < z+1) : b-a ≤ 1/160 := by
  have hp : (1:ℝ) ≤ m := by exact_mod_cast (show 1 ≤ m by omega)
  rcases le_total a b with he|he
  · linarith only [ha,hb,mul_le_mul_of_nonneg_left hp (sub_nonneg.mpr he)]
  · linarith only [he]

theorem axes (a : Density) (ha : Axes a) (d : Dir) (hd : d ∈ dirs 0 4)
    (h : d.1 = 0 ∨ d.2 = 0) (x y : ℝ) :
    ∃ v : Grid 160 → ℝ, (∀ i, spans x y d i (v i)) ∧ ∑ i, v i * a.g i ≤ 2 - 1/10000 := by
  have hp := (mem_dirs.mp hd).1.2
  rcases h with hx|hy
  · refine ⟨fun i => width x i.1,?_,?_⟩
    · intro i
      refine ⟨width_nn x i.1,?_⟩
      intro s t hs ht
      have hi : strip x i.1 := by
        simp only [inCell,hx,Int.cast_zero,mul_zero,add_zero] at hs
        exact ⟨hs.1,hs.2.1⟩
      change t-s ≤ width x i.1
      rw [width,if_pos hi]
      exact strip_span (by omega : 0 < d.2) hs.2.2.1 ht.2.2.2
    · rw [Fintype.sum_prod_type]
      exact strip_sum x (fun i j => a.g (i,j)) ha.1
  · refine ⟨fun i => width y i.2,?_,?_⟩
    · intro i
      refine ⟨width_nn y i.2,?_⟩
      intro s t hs ht
      have hi : strip y i.2 := by
        simp only [inCell,hy,Int.cast_zero,mul_zero,add_zero] at hs
        exact hs.2.2
      change t-s ≤ width y i.2
      rw [width,if_pos hi]
      exact strip_span (by omega : 0 < d.1) hs.1 ht.2.1
    · rw [Fintype.sum_prod_type,sum_comm]
      exact strip_sum y (fun j i => a.g (i,j)) ha.2

end NTL157.Knot

#print axioms NTL157.Knot.axes
