import NTL157.GridLoads

/-! A single primitive direction bounds the whole baseline. The anchor
(i,i) is available for every fiber i of the second coordinate, including
when the support misses the entire row. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)

theorem rows_of_low (hu : 3 ≤ a.U)
    (low : ∀ x, ∀ i ∈ dirs 0 a.H, load x (fun z => (a.site z).b) i ≤ 2) :
    ∑ x ∈ a.sites, (a.site x).b ≤ 2 * (n : ℝ) := by
  have hd : (1,0) ∈ dirs 0 a.H := by
    have hh : 1 ≤ a.H := by
      have hb : (1:ℝ) ≤ a.H := by unfold H; linarith only [hu,(Four.floor_cut hu).2]
      exact_mod_cast hb
    exact mem_dirs.mpr ⟨⟨⟨1,0,by norm_num⟩,Or.inr ⟨rfl,one_pos⟩⟩,by decide,hh⟩
  rw [← sum_fiberwise_of_maps_to (t := (univ : Finset (Fin n))) (g := Prod.snd)
    (fun _ _ => mem_univ _)]
  apply le_trans _ (show ∑ _i : Fin n, (2:ℝ) ≤ 2 * (n:ℝ) by simp [mul_comm])
  refine sum_le_sum fun i _ => le_trans ?_ (low (i,i) (1,0) hd)
  refine sum_le_sum_of_subset_of_nonneg ?_ (fun x _ _ => (a.site x).nonneg)
  intro x hx
  have hi : x.2 = i := (mem_filter.mp hx).2
  exact mem_line.mpr ⟨(x.1.val:ℤ) - i.val,by simp [step,hi]⟩

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.rows_of_low
