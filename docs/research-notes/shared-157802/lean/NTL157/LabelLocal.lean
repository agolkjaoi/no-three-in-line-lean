import NTL157.LabelShared
import NTL157.ProxyActiveZero

/-! The short tests, the automatic arithmetic exclusion and the
two mesh comparisons exhaust all retained tags. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] [NeZero P] {E F : Type}
    {a : Design n (2001*M*P) M E} (l : Labels a)
    {x : Grid n} {k : Code} {role : Fin a.q → Table.Role}
variable (d : l.Phase F) {j : Tag a.q}

variable [Fintype E] [Nonempty E] [Fintype F]

theorem every_group (h : l.Ready d role) (b : Short.Batch) (hj : j ∈ a.groups x) :
    a.LocalTest d.split b x (l.prices x b) j := by
  by_cases hc : l.Covered x b j
  · exact l.covered_test d h hc
  by_cases he : l.c j.2.2.1 = l.c j.2.2.2
  · rcases l.shared_active_or_zero h.toParameters h.big h.mesh h.labels hj he
      ((h.periods _ _).mp he) (h.periods _ _).mp
      (l.formAt_of_everywhere d (h.formsAll _)) (h.wide _) with hon|hz
    · exact l.shared_local d h hj he hon (fun h' => (h'.resolve_left hc).2 hon)
    · exact local_portion_zero d.split b hz (fun z θ =>
        mul_nonneg (a.fullWeight_nn x j) (l.kernel_nn x b j z θ))
  · exact l.different_test d h (fun h' => he (h'.resolve_left hc).1) he

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.every_group
