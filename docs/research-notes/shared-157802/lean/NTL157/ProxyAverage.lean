import NTL157.ProxyGroup

/-! The displacement bound and the number of groups are consequences
of the grid. No list or budget for shared-form errors is an input. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}
variable {F : Type} (e : E ≃ ZMod M × F) (d : Short.Batch)

variable [Nonempty E] [Fintype F]

theorem excess_avg {P : Proxy a.q M} {j : Tag a.q}
    (h : a.LocalTest e d x P j) :
    Partner.avg (a.site x) (a.excessAt e d x P j) ≤
      324 * Exceptional.unit n * ((n/j.1:ℕ):ℝ)^2 * Partner.accuracy := by
  obtain ⟨f,hf,h⟩ := h
  have ht : (∀ u t, 0 ≤ f u t) ∧ Partner.avg (a.site x) f ≤
      324 * Exceptional.unit n * ((n/j.1:ℕ):ℝ)^2 * Partner.accuracy := by
    rcases hf with rfl|hc
    · refine ⟨fun _ _ => le_rfl,Partner.avg_le _ ?_ (fun _ _ _ => ?_)⟩ <;>
        simp only [Pi.zero_apply,Exceptional.unit,Partner.accuracy] <;> positivity
    · exact Partner.certified_bound _ e hc
  refine le_trans ?_ ht.2
  unfold Partner.avg
  refine div_le_div_of_nonneg_right (sum_le_sum fun u hu =>
    sum_le_sum fun t _ => ?_) (by positivity)
  unfold excessAt
  split
  · rename_i hc
    exact max_le (ht.1 u t) (sub_le_iff_le_add.mpr ((h u hu t hc).trans_eq (add_comm _ _)))
  · exact ht.1 u t

theorem total_avg {P : Proxy a.q M} (hn : 0 < n) (hl : 1 ≤ Real.log n)
    (hq : a.q = 21) (h : ∀ j ∈ a.groups x, a.LocalTest e d x P j) :
    Partner.avg (a.site x) (a.totalExcess e d x P) / Partner.margin n ≤ tol^2/432 := by
  have hk : a.keep x ⊆ a.codes x := fun _ hc => (a.kept hc).1
  have hb (j : Tag a.q) (hj : j ∈ a.groups x) : 1 ≤ j.1 ∧ j.1 ≤ n := by
    obtain ⟨c,hc,rfl⟩ := mem_image.mp hj
    exact (a.valid_code (hk hc)).1
  have hu (j : Tag a.q) (_ : j ∈ a.groups x) :
      Exceptional.unit n * (((n/j.1:ℕ):ℝ)*j.1)^2 ≤ 81 := by
    have he : ((n/j.1:ℕ):ℝ)*j.1 ≤ n := by exact_mod_cast Nat.div_mul_le_self n j.1
    unfold Exceptional.unit
    exact (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ (by positivity) he 2)
      (by positivity : (0:ℝ) ≤ 81/(n:ℝ)^2)).trans_eq (by field_simp)
  unfold totalExcess
  rw [Partner.avg_sum]
  have hh := Partner.sum_boxes (a.groups x) Prod.fst (fun _ => Exceptional.unit n)
    (fun j => n/j.1) (by norm_num : (0:ℝ) ≤ 81)
    (by unfold Partner.accuracy; positivity : 0 ≤ Partner.accuracy) hb hu
    (fun b _ => a.tag_count hk hq b)
  apply le_trans _ (Partner.price hn hl)
  refine div_le_div_of_nonneg_right ?_ (Partner.margin_pos hl).le
  push_cast at hh
  exact (sum_le_sum fun j hj => a.excess_avg e d (h j hj)).trans hh

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.excess_avg
#print axioms NTL157.GridLine.Design.total_avg
