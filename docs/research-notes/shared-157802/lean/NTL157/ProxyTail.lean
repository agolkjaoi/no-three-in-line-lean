import NTL157.ProxyAverage

/-! The remaining cost test involves only deterministic functions of
the signed pivot position and phase. There is no sum over quadratic
forms in this test. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}
variable {F : Type} (e : E ≃ ZMod M × F) (d : Short.Batch)

variable (b : Shift.Batch) (P : Proxy a.q M)

def tailAt (x : Grid n) (z : ℤ) (θ : ZMod M) :=
  if d.Clear z θ then max 0 (a.estimate x P z θ - b.cost z θ) else 0

def tailMean (x : Grid n) :=
  (∑ z ∈ Cyclic.ticks (a.site x).radius, ∑ θ, a.tailAt d b P x z θ) /
    (2*((a.site x).radius:ℝ)*M)

def proxyDebit (x : Grid n) (u : ZMod L) (t : E) :=
  a.tailAt d b P x ((a.site x).signed u) (e t).1 +
    (a.totalExcess e d x P u t + a.fee x u t)

theorem debit_nn (x : Grid n) (u : ZMod L) (t : E) : 0 ≤ a.proxyDebit e d b P x u t := by
  refine add_nonneg ?_ (add_nonneg
    (sum_nonneg fun j _ => a.excess_nn e d x P j u t) (a.fee_nonneg x u t))
  unfold tailAt
  split
  · exact le_max_left _ _
  · exact le_rfl

theorem to_shift (x : Grid n) (u : ZMod L) (t : E)
    (h : d.Clear ((a.site x).signed u) (e t).1) :
    a.plan.originalMean x u t ≤
      b.cost ((a.site x).signed u) (e t).1 + a.proxyDebit e d b P x u t := by
  rw [proxyDebit,tailAt,if_pos h]
  have hh := le_max_right (0:ℝ)
    (a.estimate x P ((a.site x).signed u) (e t).1 - b.cost ((a.site x).signed u) (e t).1)
  linarith only [hh,a.reduced_bound x u t,a.reduce_to_estimate e d x P u t h]

variable [Nonempty E] [Fintype F]

theorem debit_price (hn : 0 < n) (hl : (10:ℝ)^46 ≤ Real.log n)
    (hq : a.q = 21) (hp : ∀ j, (a.layout.p j).Prime) (hw : ∀ j, (10:ℝ)^46 ≤ a.layout.p j)
    (h : ∀ j ∈ a.groups x, a.LocalTest e d x P j) :
    a.payment (a.proxyDebit e d b P x) (Partner.margin n) x ≤
      a.tailMean d b P x / Partner.margin n + tol^2/288 := by
  have hl' : 1 ≤ Real.log n := le_trans (by norm_num) hl
  have hm := Partner.margin_pos hl'
  have hf := (div_le_div_of_nonneg_right (a.fee_avg x hp) hm.le).trans
    (Exceptional.rate hn hl hq _ hw)
  have he := a.total_avg e d hn hl' hq h
  have ht : Partner.avg (a.site x)
      (fun u t => a.tailAt d b P x ((a.site x).signed u) (e t).1) =
      a.tailMean d b P x := (a.site x).signed_law e _
  change Partner.avg (a.site x) (a.proxyDebit e d b P x) / Partner.margin n ≤ _
  unfold proxyDebit
  rw [Partner.avg_add,Partner.avg_add,ht,add_div,add_div]
  linarith only [he,hf]

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.debit_nn
#print axioms NTL157.GridLine.Design.to_shift
#print axioms NTL157.GridLine.Design.debit_price
