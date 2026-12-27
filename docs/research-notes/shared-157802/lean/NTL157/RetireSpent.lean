import NTL157.RetireOrder
import NTL157.Exclusion

/-! Excluding forbidden witnesses in the actual process. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

variable {a} {l : List (J × Bool)} {i v : J}
theorem Path.early_le (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hi : a.rank i < a.rank v) :
    ∑ j ∈ a.retEarly v i, a.trial l i * a.hit l j ≤ a.trial l i := by
  rw [← mul_sum]
  by_cases hz : a.trial l i = 0
  · simp [hz]
  apply mul_le_of_le_one_right (q.trial_nn h i)
  induction q with
  | nil => exact (hz rfl).elim
  | @step l x q hd X ih =>
    rw [trial_step] at hz
    have hr : a.rank i ≤ a.rank x := by
      by_cases e : i = x
      · exact le_of_eq (congrArg a.rank e)
      rw [if_neg e] at hz
      exact ((q.past h ord (.inr hz)).2 x hd.1).le
    have eq : ∑ j ∈ a.retEarly v i, a.hit ((x,X)::l) j =
        ∑ j ∈ a.retEarly v i, a.hit l j := by
      refine sum_congr rfl fun j hj => hit_other ?_ _
      exact fun e => (ne_of_lt ((mem_filter.mp hj).2.1.trans_le hr)) (congrArg a.rank e)
    rw [eq]
    by_cases e : i = x
    · subst x
      have sub : a.retEarly v i ⊆ a.net.link i v := fun _ hj => (mem_filter.mp hj).2.2
      obtain ⟨hl,hiL,_⟩ := a.net.joins i v (fun e => hi.ne (congrArg a.rank e))
      apply (sum_le_sum_of_subset_of_nonneg sub (fun j _ _ => a.hit_nn l j)).trans
      rw [hit_line]
      exact_mod_cast (q.valid h).free _ hl i hd.1 hiL
    · rw [if_neg e] at hz
      exact ih hz

theorem Path.trial_bound (q : a.Path l) (h : a.Fit) (x : J) :
    a.trial l x ≤ 2*(4/a.ε) := by
  have hK : 4 ≤ 4/a.ε := (le_div_iff₀ h.eps).mpr (by linarith [h.eps1])
  induction q with
  | nil => rw [trial]; linarith
  | step q hd X ih =>
    rw [trial]
    split
    · linarith only [((q.valid h).quiet _ hd.1).2.1,h.half,hK]
    · exact ih

theorem Path.spent_le (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    {d k : ℕ} {T : Finset J} (ht : T.card ≤ 2*k)
    (hd : ∀ x ∈ T, (a.around a.t x).card ≤ d) :
    a.spent v l ≤ (∑ z ∈ a.options v T, a.trial l z.1 * a.hit l z.2) +
      12*(4/a.ε)*k*(1+(d:ℝ)) := by
  apply a.exclusion_bound v T (a.trial l) (a.hit l) h.eps (q.trial_nn h)
      (q.trial_bound h) _ (a.hit_nn l) (a.hit_le_one l) _
      (fun _ _ hi => q.early_le h ord hi) ht hd
  · intro L hl
    rw [q.trial_line]
    exact ((q.limits h).2 _ hl).1
  · intro L hl
    rw [hit_line]
    exact_mod_cast (q.valid h).legal _ hl

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Path.early_le
#print axioms NTL157.Sweep.Params.Path.trial_bound
#print axioms NTL157.Sweep.Params.Path.spent_le
