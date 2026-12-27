import NTL157.RetireOrder

/-! One unmarked trial before two distinct centers, off their line.
An undesignated center requires one earlier success. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def pairDomain (v w : J) := a.sites.filter fun i =>
  a.rank i < a.rank v ∧ a.rank i < a.rank w ∧ i ∉ a.net.link v w

def designated (v : J) (T : Finset J) (i : J) : Prop :=
  1/4 < a.A (a.net.link i v) ∨ ∃ x ∈ T, x ∈ a.net.link i v

def pick (v : J) (T : Finset J) (i : J) : Finset (Option J) :=
  if a.designated v T i then {none} else (a.retEarly v i).image some

def witnessMass (v : J) (T : Finset J) (i : J) (g : J → ℝ) :=
  if a.designated v T i then (1:ℝ) else ∑ j ∈ a.retEarly v i, g j

def pairPay (v w : J) (T : Finset J) (f g : J → ℝ) :=
  ∑ i ∈ a.pairDomain v w \ T, f i * a.witnessMass v T i g * a.witnessMass w T i g

def retRisk (v : J) := ∑ z ∈ a.retPairs v, a.m z.1 * a.m z.2

variable {a} {v w i : J}

theorem mem_pairDomain :
    i ∈ a.pairDomain v w ↔ i ∈ a.sites ∧
      a.rank i < a.rank v ∧ a.rank i < a.rank w ∧ i ∉ a.net.link v w := mem_filter

theorem Net_swap (a : Params J) (v w : J) : a.net.link v w = a.net.link w v := by
  by_cases e : v = w
  · rw [e]
  obtain ⟨hl,hw,hv⟩ := a.net.joins w v (Ne.symm e)
  exact a.net.unique hl hv hw e

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.mem_pairDomain
#print axioms NTL157.Sweep.Params.Net_swap
