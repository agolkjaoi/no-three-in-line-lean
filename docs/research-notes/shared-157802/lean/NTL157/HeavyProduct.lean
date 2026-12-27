import NTL157.SweepAccounts

/-!
# Part E. The heavy-line contribution to retirement

At a live site a single trial can change only one incident product.
The product over all heavy lines absorbs that entire update, even if
the trial kills the site. It stays bounded on arbitrary histories,
including after the site freezes.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Sweep.Params
open Finset
open scoped Classical

variable {J : Type} [DecidableEq J] (a : Params J)

def heavyLines (v : J) := a.net.lines.filter fun L => v ∈ L ∧ 1/4 < a.A L

def heavyProduct (s : State J) (v : J) := ∏ L ∈ a.heavyLines v, s.F L

theorem heavyProduct_start (v : J) : a.heavyProduct a.start v = 1 := by
  simp [heavyProduct,start]

variable {a} {i v : J} {l : List (J × Bool)} {d : ℕ}

theorem heavyProduct_step (a : Params J) (s : State J) (hne : i ≠ v) (X : Bool) :
    a.heavyProduct (a.advance s i X) v = a.heavyProduct s v *
      (if 1/4 < a.A (a.net.link i v) then a.update s i X (a.net.link i v) else 1) := by
  obtain ⟨hl,hi,hv⟩ := a.net.joins i v hne
  have eq : ∀ L ∈ a.heavyLines v, (a.advance s i X).F L =
      s.F L * (if L = a.net.link i v then a.update s i X L else 1) := by
    intro L hm
    obtain ⟨hL,hvL,_⟩ := mem_filter.mp hm
    by_cases hiL : i ∈ L
    · simp [advance,attempt,hiL,a.net.unique hL hiL hvL hne]
    · have hneL : L ≠ a.net.link i v := fun h => hiL (h ▸ hi)
      simp [advance,attempt,hiL,hneL]
  unfold heavyProduct
  rw [prod_congr rfl eq,prod_mul_distrib,prod_ite_eq']
  simp [heavyLines,hl,hv]

theorem Path.heavyProduct_bounds (q : a.Path l) (h : a.Fit)
    (hd : (a.heavyLines v).card ≤ d) :
    0 ≤ a.heavyProduct (a.run l) v ∧ a.heavyProduct (a.run l) v ≤ (4/a.ε)^d := by
  have lower : ∀ L ∈ a.heavyLines v, 0 ≤ (a.run l).F L :=
    fun L hm => ((q.accounts h).line L (mem_filter.mp hm).1).balance.1
  have up : 1 ≤ 4/a.ε := (le_div_iff₀ h.eps).mpr (by linarith only [h.eps1])
  refine ⟨prod_nonneg lower,?_⟩
  calc
    _ ≤ ∏ _ ∈ a.heavyLines v, (4/a.ε) := by
      apply prod_le_prod lower
      intro L hm
      have hl := (mem_filter.mp hm).1
      have u := (q.accounts h).line L hl
      have hh := (q.valid h).legal L hl
      by_cases he : (a.run l).hits L ≤ 1
      · exact (u.bounds (h.line hl) he).2
      rw [u.saturated (h.line hl) (by omega)]
      exact zero_le_one.trans up
    _ = (4/a.ε)^(a.heavyLines v).card := prod_const _
    _ ≤ (4/a.ε)^d := pow_le_pow_right₀ up hd

end NTL157.Sweep.Params

#print axioms NTL157.Sweep.Params.heavyProduct_start
#print axioms NTL157.Sweep.Params.heavyProduct_step
#print axioms NTL157.Sweep.Params.Path.heavyProduct_bounds
