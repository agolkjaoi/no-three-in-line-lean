import NTL157.LabelRange

/-! One sufficient condition for the entire high-line remainder.
Cover the main terms by shifted domains. Charge all omitted ranges by
their total original mass, without scanning the phase grid. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable (d : l.Phase F) {j : Tag a.q}

variable (b : Short.Batch) (s : Shift.Batch)

structure Domains (x : Grid n) (I : Finset Code) : Prop where
  sub : I ⊆ a.codes x
  safe : ∀ c ∈ I, 8 < c.1 ∨ l.Covered x b (a.tag x c)
  main : ∀ z ∈ Cyclic.ticks (a.site x).radius, ∀ θ,
    (∑ c ∈ a.codes x \ I, l.term b x c z θ) ≤ s.cost z θ

omit [NeZero P] in
theorem gap_le {I : Finset Code} (h : l.Domains b s x I)
    {z : ℤ} (hz : z ∈ Cyclic.ticks (a.site x).radius) (θ : ZMod M) :
    l.gapCost b s x z θ ≤ ∑ c ∈ I, l.term b x c z θ := by
  refine max_le (sum_nonneg fun c _ => l.term_nn b x c z θ) (sub_le_iff_le_add.mpr ?_)
  change (∑ c ∈ a.codes x, l.term b x c z θ) ≤ _
  rw [← sum_sdiff h.sub,add_comm]
  exact add_le_add le_rfl (h.main z hz θ)

omit [NeZero P] in
theorem remainder_le {I : Finset Code} (hc : ∀ r, 1 ≤ l.c r ∧ l.c r ≤ 9)
    (h : l.Domains b s x I) :
    l.remainderMean b s x ≤ 11 * ∑ c ∈ I, a.pairWeight x c := by
  have hv := (a.site x).positive
  have hm := NeZero.pos M
  unfold remainderMean
  rw [div_le_iff₀ (by positivity)]
  apply le_trans (sum_le_sum fun z hz => sum_le_sum fun θ _ => l.gap_le b s h hz θ)
  simp_rw [sum_comm (t := I)]
  exact (sum_le_sum fun c hc' => l.term_average b hc (h.sub hc') (h.safe c hc')).trans_eq (by
    rw [← sum_mul]; ring)

omit [NeZero P] in
theorem domains_tail (h : l.Ready d role)
    (hl : 1 ≤ Real.log n) (b : Grid n → Short.Batch) (s : Grid n → Shift.Batch)
    (I : Grid n → Finset Code)
    (hs : ∀ x ∈ a.sites, l.Domains (b x) (s x) x (I x))
    (hw : (∑ x ∈ a.sites, (a.site x).b *
      ((11 * ∑ c ∈ I x, a.pairWeight x c) / Partner.margin n)) ≤ tol^2/96*n) :
    (∑ x ∈ a.sites, (a.site x).b *
      (l.remainderMean (b x) (s x) x / Partner.margin n)) ≤ tol^2/96*n := by
  exact le_trans (sum_le_sum fun x hx => mul_le_mul_of_nonneg_left
    (div_le_div_of_nonneg_right (l.remainder_le (b x) (s x) h.labels (hs x hx))
      (Partner.margin_pos hl).le) (a.site x).nonneg) hw

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.gap_le
#print axioms NTL157.GridLine.Design.Labels.remainder_le
#print axioms NTL157.GridLine.Design.Labels.domains_tail
