import NTL157.HeavyCredit
import NTL157.RetireOrder

/-!
# Part E. Realized pairs pay for light-line growth

A live trial at i following a hit at j on iv creates the term
p_i X_j with j strictly before i and i strictly before v.
All other terms are monotone. This gives the retirement test on
the realized pair sum at every prefix.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] {a : Params J}
    {i v : J} {l : List (J × Bool)}

theorem Path.trial_hit_mono (q : a.Path l) (h : a.Fit)
    (hd : a.due (a.run l) i) (X : Bool) (x y : J) :
    a.trial l x * a.hit l y ≤ a.trial ((i,X)::l) x * a.hit ((i,X)::l) y :=
  mul_le_mul (q.trial_mono h hd X _) (q.hit_mono h hd X _)
    (a.hit_nn _ _) ((q.step hd X).trial_nn h _)

theorem Path.spent_inc (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hd : a.due (a.run l) i) (X : Bool) (hi : i ≠ v) (hv : v ∈ (a.run l).live)
    (hh : 0 < (a.run l).hits (a.net.link i v)) :
    a.spent v l + (a.run l).credit i ≤ a.spent v ((i,X)::l) := by
  obtain ⟨j,hj⟩ := card_pos.mp hh
  obtain ⟨hjout,hjL⟩ := mem_inter.mp hj
  obtain ⟨hjs,before⟩ := q.past h ord (.inl hjout)
  have hji := before i hd.1
  have mem : (i,j) ∈ a.retPairs v :=
    mem_retPairs.mpr ⟨(q.valid h).sub hd.1,hjs,hji,q.strict h ord hd hv hi,hjL⟩
  let Δ (z : J × J) := a.trial ((i,X)::l) z.1 * a.hit ((i,X)::l) z.2 -
    a.trial l z.1 * a.hit l z.2
  have gain : Δ (i,j) = (a.run l).credit i := by
    have ne : j ≠ i := fun he => hji.ne (congrArg _ he)
    simp only [Δ,trial_step,hit_other ne,trial_live hd.1]
    simp [hit,hjout]
  rw [add_comm,← le_sub_iff_add_le,spent,spent,← sum_sub_distrib]
  exact gain.ge.trans (single_le_sum (f := Δ)
    (fun z _ => sub_nonneg.mpr (q.trial_hit_mono h hd X z.1 z.2)) mem)

theorem spent_growth (h : a.Fit) (ord : a.Ordered) (v : J) :
    a.RetirementGrowth v (a.spent v) := by
  constructor
  · simp [spent,trial]
  · intro l q i hd X
    exact sum_le_sum fun z _ => q.trial_hit_mono h hd X z.1 z.2
  · intro l q i hd X hi hv _ hh
    exact q.spent_inc h ord hd X hi hv hh

theorem Path.retirement_spent (q : a.Path l) (h : a.Fit) (ord : a.Ordered)
    (hv : v ∈ a.sites) {d : ℕ} (hd : (a.around (1/4) v).card ≤ d)
    (hr : a.b ≤ (a.run l).credit v) :
    (1-a.b)*(Real.log (a.b/a.m v) - d*Real.log (4/a.ε)) ≤ a.spent v l :=
  q.retirement_le h hv (spent_growth h ord v) hd hr

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.Path.trial_hit_mono
#print axioms NTL157.Sweep.Params.Path.spent_inc
#print axioms NTL157.Sweep.Params.spent_growth
#print axioms NTL157.Sweep.Params.Path.retirement_spent
