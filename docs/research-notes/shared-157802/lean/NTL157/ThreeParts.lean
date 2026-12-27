import NTL157.PairPart
import NTL157.PairUpper
import NTL157.AllLines

/-! Combine the three explicit record families. Input consists of
the initial masses, ranks, loads, risk bounds and scalar parameters. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

structure PairLimits (s R m : ℝ) (g j : ℕ) : Prop where
  depth : 0 < j
  scale : 3*(j:ℝ)*a.b ≤ a.t
  pos : 0 < s
  small : s ≤ 1/4
  peak_nn : 0 ≤ m
  risk_nn : 0 ≤ R
  count : ∀ x ∈ a.sites, (a.around s x).card ≤ g
  peak : ∀ x ∈ a.sites, a.m x ≤ m
  risk : ∀ x ∈ a.sites, a.retRisk x ≤ R

variable {a} {s R m loss : ℝ} {d e g k h j : ℕ} {M : J → ℝ}

theorem PairLimits.setup (p : a.PairLimits s R m g j) (u : a.LineSetup h)
    (r : a.RetireSetup d e k M) : a.PairSetup j (pairPrice s R m d g j) := by
  refine ⟨u.fit,r.order,p.depth,p.scale,?_,?_⟩
  · have hm := p.peak_nn
    have hr := p.risk_nn
    have hs := p.pos
    unfold pairPrice
    positivity
  · intro v hv w hw hne T fv fw hc
    exact pair_upper u.fit hne hv hw fv fw hc p.pos p.small
      r.heavy p.count p.risk p.peak u.zero

def totalRate (a : Params J) (M : J → ℝ) (s R m : ℝ)
    (d e g h k j : ℕ) (x : J) :=
  a.allRate h x +
  (retRate a.ε a.b a.t (a.m x) (M x) d e k +
    a.sites.card * pairFee a.ε a.t (pairPrice s R m d g j) j)

theorem all_penalties (u : a.LineSetup h) (r : a.RetireSetup d e k M)
    (p : a.PairLimits s R m g j)
    (budget : ∀ x ∈ a.sites, a.totalRate M s R m d e g h k j x ≤ loss) :
    ∃ (I : Type) (P : Records J I), a.Certificate loss P := by
  have q := p.setup u r
  exact ⟨_,_,u.certificate (r.part.add q.part) budget⟩

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.PairLimits.setup
#print axioms NTL157.Sweep.Params.all_penalties
