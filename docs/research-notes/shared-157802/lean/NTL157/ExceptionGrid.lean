import NTL157.ExceptionWeight
import NTL157.AtlasMean
import NTL157.PartnerBudget

/-! Embed actual oriented pairs in the arithmetic envelope.
The mass bound uses the layout, including zero-weight sites. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}

theorem valid_code (hc : c ∈ a.codes x) : Valid n c := by
  obtain ⟨_,_,_,_,_,_,h⟩ := a.mem_codes.mp hc
  obtain ⟨hp,hs,hi,hb,hd,_⟩ := h.primitive
  have := abs_le.mp hb
  refine ⟨by omega,?_,mem_vectors.mpr ⟨h.nonzero,h.upper⟩⟩
  rw [numerators,mem_erase,Cyclic.ticks,mem_Ico]
  omega

theorem unit_bound (h : a.Parameters r) (y z : Grid n) :
    (a.site y).b * (a.site z).b ≤ Exceptional.unit n := by
  have hh := mul_le_mul (a.layout.weight y) (a.layout.weight z) (a.site z).nonneg
    ((a.site y).nonneg.trans (a.layout.weight y))
  rw [h.density] at hh
  exact hh.trans_eq (by unfold Exceptional.unit; ring)

variable [NeZero L] [Fintype E]

def eligible (x : Grid n) (j : Fin a.q) (c : Code) : Prop :=
  Bad (a.layout.p j) c ∧
    Partner.avg (a.site x) (fun u t => a.codeMean x u t c) ≤
      2 * (Exceptional.unit n * peak (a.layout.p j) c.1)

def paid (x : Grid n) (j : Fin a.q) :=
  (a.codes x).filter (a.eligible x j)

def keep (x : Grid n) :=
  (a.codes x).filter (fun c => ¬ ∃ j, a.eligible x j c)

theorem kept (hc : c ∈ a.keep x) :
    c ∈ a.codes x ∧ ∀ j, ¬ a.eligible x j c := by
  simpa only [keep,mem_filter,not_exists] using hc

theorem paid_bound (x : Grid n) (j : Fin a.q) (hp : (a.layout.p j).Prime) :
    (∑ c ∈ a.paid x j, Partner.avg (a.site x) (fun u t => a.codeMean x u t c)) ≤
      2 * bill n (a.layout.p j) := by
  let f := fun c => Partner.avg (a.site x) (fun u t => a.codeMean x u t c)
  have hj (c) (hc : c ∈ a.paid x j) := mem_filter.mp hc
  have hv := fun c hc => a.valid_code (hj c hc).1
  letI : Fact (a.layout.p j).Prime := ⟨hp⟩
  have hb := bad_sum hv (fun c hc => (hj c hc).2.1) (fun c => f c / 2)
    (fun c hc => (div_le_iff₀ (by norm_num : (0:ℝ) < 2)).mpr
      (by rw [mul_comm]; exact (hj c hc).2.2))
  simp only [div_eq_mul_inv] at hb
  rw [← sum_mul, ← div_eq_mul_inv] at hb
  rw [div_le_iff₀ (by norm_num : (0:ℝ) < 2),mul_comm] at hb
  exact hb

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.valid_code
#print axioms NTL157.GridLine.Design.unit_bound
#print axioms NTL157.GridLine.Design.kept
#print axioms NTL157.GridLine.Design.paid_bound
