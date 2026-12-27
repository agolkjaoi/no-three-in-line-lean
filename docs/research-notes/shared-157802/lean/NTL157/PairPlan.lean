import NTL157.PairRules
import NTL157.PairTrigger
import NTL157.BlockPlan

/-! A record for every ordered pair of distinct positive sites.
The first site is the root whose frozen credit must be covered. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def pairFee (ε t M : ℝ) (k : ℕ) :=
  Real.exp (96*(4/ε)*(k:ℝ)^2) * (M/t)^k

structure PairSetup (k : ℕ) (M : ℝ) : Prop where
  fit : a.Fit
  order : a.Ordered
  depth : 0 < k
  scale : 3*(k:ℝ)*a.b ≤ a.t
  size : 0 ≤ M
  start : ∀ v ∈ a.sites, ∀ w ∈ a.sites, v ≠ w →
    ∀ T : Finset J, v ∉ T → w ∉ T → T.card ≤ 3*k → a.pairPay v w T a.m a.m ≤ M

namespace PairSetup
variable {a} {k : ℕ} {M : ℝ} (r : a.PairSetup k M)
    {v w : J} {l : List (J × Bool)}

def plan (hv : v ∈ a.sites) (hw : w ∈ a.sites) (hne : v ≠ w) :
    a.BlockPlan v (PairBlock J) where
  fit := r.fit
  site := hv
  rule := a.pairRules v w hne
  k := k
  level := a.t
  M := M
  budget := 96*(4/a.ε)*(k:ℝ)^2
  pos := r.fit.pos
  size := r.size
  proper := fun _ _ _ g => ⟨g.sub,g.fresh,g.disj⟩
  start := by
    intro n U V g hn
    change a.PairGood v w n U V at g
    rw [pair_branch]
    exact r.start v hv w hw hne _ g.fresh g.other (g.card.trans (by omega))
  paid := by
    intro l q U V hg
    change a.PairGood v w k U V at hg
    exact q.cost_pair _ _ r.fit r.depth
      ((card_insert_le _ _).trans (Nat.succ_le_succ hg.card))

theorem covers (hv : v ∈ a.sites) (hw : w ∈ a.sites) (hne : v ≠ w)
    (q : a.Path l) (hend : (a.run l).live.card = 0)
    (hr : 2*a.t < (a.run l).Q v w) :
    (r.plan hv hw hne).tree.Covers l (a.m v) ((a.run l).credit v) := by
  apply (r.plan hv hw hne).covers q hend
  intro n U V hg hn
  change a.PairGood v w n U V at hg
  change n < k at hn
  change a.t ≤ (a.pairRules v w hne).branch _ _ _ _
  rw [pair_branch]
  exact q.pair_trigger r.fit r.order hne hg.sub
    (hg.card.trans (show 3*n ≤ 3*k by omega)) r.scale hr

end PairSetup

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.PairSetup.covers
