import NTL157.ExceptionAvg
import NTL157.AtlasGroups

/-! # A single local comparison per actual role group

The comparison is made only on the complement of the short tests.
Only a positive excess there requires a box estimate. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Exceptional
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E : Type} [Fintype E] (a : Design n L M E)
    {x : Grid n} {c : Code} {r : Fin a.q → Table.Role}
variable {F : Type} (e : E ≃ ZMod M × F) (d : Short.Batch)

abbrev Proxy (q M : ℕ) := Tag q → ℤ → ZMod M → ℝ

def groups (x : Grid n) := a.tags x (a.keep x)

def portion (x : Grid n) (j : Tag a.q) (u : ZMod L) (t : E) :=
  ∑ W ∈ a.box x (a.keep x) j,
    max 0 (a.codeMean x u t (j.1,j.2.1,W) - Exceptional.unit n * (4/(n:ℝ)^8))

def excessAt (x : Grid n) (P : Proxy a.q M) (j : Tag a.q) (u : ZMod L) (t : E) :=
  if d.Clear ((a.site x).signed u) (e t).1 then
    max 0 (a.portion x j u t - P j ((a.site x).signed u) (e t).1)
  else 0

def totalExcess (x : Grid n) (P : Proxy a.q M) (u : ZMod L) (t : E) :=
  ∑ j ∈ a.groups x, a.excessAt e d x P j u t

def estimate (x : Grid n) (P : Proxy a.q M) (z : ℤ) (θ : ZMod M) :=
  ∑ j ∈ a.groups x, P j z θ

theorem excess_nn (x : Grid n) (P : Proxy a.q M) (j : Tag a.q) (u : ZMod L) (t : E) :
    0 ≤ a.excessAt e d x P j u t := by
  unfold excessAt
  split
  · exact le_max_left _ _
  · exact le_rfl

theorem portions (x : Grid n) (u : ZMod L) (t : E) :
    a.reduced x u t = ∑ j ∈ a.groups x, a.portion x j u t :=
  a.sum_boxes x (a.keep x) (fun c =>
    max 0 (a.codeMean x u t c - Exceptional.unit n * (4/(n:ℝ)^8)))

theorem reduce_to_estimate (x : Grid n) (P : Proxy a.q M) (u : ZMod L) (t : E)
    (h : d.Clear ((a.site x).signed u) (e t).1) :
    a.reduced x u t ≤
      a.estimate x P ((a.site x).signed u) (e t).1 + a.totalExcess e d x P u t := by
  rw [a.portions,estimate,totalExcess,← sum_add_distrib]
  refine sum_le_sum fun j _ => ?_
  rw [excessAt,if_pos h,add_comm]
  exact sub_le_iff_le_add.mp (le_max_right _ _)

def LocalTest (x : Grid n) (P : Proxy a.q M) (j : Tag a.q) : Prop :=
  ∃ f : ZMod L → E → ℝ,
    (f = 0 ∨ Partner.Certified (a.site x) e (n / j.1) (Exceptional.unit n)
      Partner.accuracy f) ∧
    ∀ u ∈ (a.site x).window, ∀ t, d.Clear ((a.site x).signed u) (e t).1 →
      a.portion x j u t ≤ P j ((a.site x).signed u) (e t).1 + f u t

theorem direct {P : Proxy a.q M} {j : Tag a.q}
    (h : ∀ u ∈ (a.site x).window, ∀ t, d.Clear ((a.site x).signed u) (e t).1 →
      a.portion x j u t ≤ P j ((a.site x).signed u) (e t).1) :
    a.LocalTest e d x P j := by
  refine ⟨0,Or.inl rfl,fun u hu t ht => ?_⟩
  simpa only [Pi.zero_apply,add_zero] using h u hu t ht

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.excess_nn
#print axioms NTL157.GridLine.Design.portions
#print axioms NTL157.GridLine.Design.reduce_to_estimate
#print axioms NTL157.GridLine.Design.direct
