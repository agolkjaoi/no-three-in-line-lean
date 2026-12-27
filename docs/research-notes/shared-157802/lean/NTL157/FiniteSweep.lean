import NTL157.ThreeParts
import NTL157.NetOutput

/-!
# A finite no-three sweep on any linear space

Line, retirement and pair penalties may have independent positive
integer depths h, k and j. The tests refer only to the starting data.
No realization of a history or auxiliary certificate is an input.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

theorem finite_sweep {s R m loss : ℝ} {d e g h k j : ℕ} {M : J → ℝ}
    (u : a.LineSetup h) (r : a.RetireSetup d e k M)
    (p : a.PairLimits s R m g j)
    (budget : ∀ x ∈ a.sites, a.totalRate M s R m d e g h k j x ≤ loss) :
    ∃ S : Finset J, S ⊆ a.sites ∧ (∀ L ∈ a.net.lines, (S ∩ L).card ≤ 2) ∧
      (1-loss)*a.mass ≤ (S.card:ℝ) := by
  obtain ⟨_,_,w⟩ := all_penalties u r p budget
  exact w.output u.fit

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.finite_sweep
