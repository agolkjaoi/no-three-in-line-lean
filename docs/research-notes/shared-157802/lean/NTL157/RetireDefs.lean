import NTL157.SweepAccounts

/-! Ordered witnesses for the retirement of v. In a block (i,j),
j supplies an earlier success and i contributes its trial credit. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical
variable {J : Type} [DecidableEq J] (a : Params J)

def around (s : ℝ) (x : J) := a.net.lines.filter fun L => x ∈ L ∧ s < a.A L

def banned (T : Finset J) := T.biUnion fun x => insert ({x} : Finset J) (a.around a.t x)

def retEarly (v i : J) :=
  a.sites.filter fun j => a.rank j < a.rank i ∧ j ∈ a.net.link i v

def retPairs (v : J) :=
  (a.sites ×ˢ a.sites).filter fun z => a.rank z.2 < a.rank z.1 ∧
    a.rank z.1 < a.rank v ∧ z.2 ∈ a.net.link z.1 v

def options (v : J) (T : Finset J) :=
  (a.retPairs v).filter fun z => ∀ L ∈ a.banned T, z.1 ∉ L ∧ z.2 ∉ L

variable {a} {v i j : J}

theorem mem_retPairs :
    (i,j) ∈ a.retPairs v ↔ i ∈ a.sites ∧ j ∈ a.sites ∧
    a.rank j < a.rank i ∧ a.rank i < a.rank v ∧ j ∈ a.net.link i v := by
  simp only [retPairs,mem_filter,mem_product,and_assoc]

theorem ret_iff :
    (i,j) ∈ a.retPairs v ↔ i ∈ a.sites ∧ a.rank i < a.rank v ∧ j ∈ a.retEarly v i := by
  simp only [mem_retPairs,retEarly,mem_filter]
  tauto

theorem ret_sum (a : Params J) (v : J) (f : J → J → ℝ) :
    (∑ z ∈ a.retPairs v, f z.1 z.2) =
    ∑ i ∈ a.sites.filter (fun x => a.rank x < a.rank v), ∑ j ∈ a.retEarly v i, f i j := by
  rw [retPairs,sum_filter,sum_product,sum_filter]
  refine sum_congr rfl fun i _ => ?_
  rw [retEarly,sum_filter]
  by_cases h : a.rank i < a.rank v <;> simp [h]

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.mem_retPairs
#print axioms NTL157.Sweep.Params.ret_iff
#print axioms NTL157.Sweep.Params.ret_sum
