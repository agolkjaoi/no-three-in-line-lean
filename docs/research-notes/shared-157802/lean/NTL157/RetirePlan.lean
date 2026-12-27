import NTL157.HeavyGrowth
import NTL157.RetireSpent
import NTL157.RetireRules
import NTL157.BlockPlan

/-! One retirement tree rooted at each live site. The only numerical
inputs beyond the process are counts of incident lines, the ordered
risk and the positivity of a deterministic threshold. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def retLevel (ε b m : ℝ) (d e k : ℕ) :=
  (1-b)*(Real.log (b/m) - d*Real.log (4/ε)) - 12*(4/ε)*k*(1+(e:ℝ))

def retRate (ε b t m M : ℝ) (d e k : ℕ) :=
  Real.exp (96*(4/ε)*t*(k:ℝ)^2) * (M / retLevel ε b m d e k)^k

structure RetireSetup (d e k : ℕ) (M : J → ℝ) : Prop where
  fit : a.Fit
  order : a.Ordered
  depth : 0 < k
  heavy : ∀ x ∈ a.sites, (a.around (1/4) x).card ≤ d
  count : ∀ x ∈ a.sites, (a.around a.t x).card ≤ e
  risk : ∀ v ∈ a.sites, (∑ z ∈ a.retPairs v, a.m z.1 * a.m z.2) ≤ M v
  level : ∀ v ∈ a.sites, 0 < retLevel a.ε a.b (a.m v) d e k

namespace RetireSetup
variable {a} {d e k : ℕ} {M : J → ℝ} (r : a.RetireSetup d e k M)
    {v : J} {l : List (J × Bool)}

include r in
theorem positive {z : J × J} (hz : z ∈ a.retPairs v) :
    0 ≤ a.m z.1 * a.m z.2 := by
  obtain ⟨hi,hj⟩ := mem_product.mp (mem_filter.mp hz).1
  exact mul_nonneg (r.fit.bound _ hi).1.le (r.fit.bound _ hj).1.le

def plan (hv : v ∈ a.sites) : a.BlockPlan v (J × J) where
  fit := r.fit
  site := hv
  rule := a.retRules v
  k := k
  level := retLevel a.ε a.b (a.m v) d e k
  M := M v
  budget := 96*(4/a.ε)*a.t*(k:ℝ)^2
  pos := r.level _ hv
  size := (sum_nonneg (fun _ hz => r.positive hz)).trans (r.risk _ hv)
  proper := fun _ _ _ g => ⟨g.sub,g.fresh,g.disj⟩
  start := by
    intro n U V _ _
    rw [ret_branch]
    have sub : a.options v (insert v (U ∪ V)) ⊆ a.retPairs v := filter_subset _ _
    exact (sum_le_sum_of_subset_of_nonneg sub (fun _ hz _ => r.positive hz)).trans (r.risk _ hv)
  paid := by
    intro l q U V hg
    change a.RetGood v k U V at hg
    exact q.cost_retirement _ _ r.fit hg.light r.depth hg.card

theorem covers (hv : v ∈ a.sites) (q : a.Path l) (hend : (a.run l).live.card = 0)
    (hr : a.b ≤ (a.run l).credit v) :
    (r.plan hv).tree.Covers l (a.m v) ((a.run l).credit v) := by
  apply (r.plan hv).covers q hend
  intro n U V hg hn
  change a.RetGood v n U V at hg
  change n < k at hn
  change retLevel a.ε a.b (a.m v) d e k ≤ (a.retRules v).branch _ _ _ _
  rw [ret_branch,retLevel,sub_le_iff_le_add]
  have hT : (insert v (U ∪ V)).card ≤ 2*k := hg.card.trans (by omega)
  have sub := insert_subset hv hg.sub
  exact (q.retirement_spent r.fit r.order hv (r.heavy v hv) hr).trans
    (q.spent_le r.fit r.order hT (fun x hx => r.count x (sub hx)))

end RetireSetup

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.RetireSetup.positive
#print axioms NTL157.Sweep.Params.RetireSetup.covers
