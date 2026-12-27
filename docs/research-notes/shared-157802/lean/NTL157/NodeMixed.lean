import NTL157.NodeAggregate
import NTL157.NodeGroup

/-! Mixed enclosures for the fixed plan. In each direction chart the
explicit set S may depend on the pivot triangle and slope interval. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def roleHead (S : Finset (Fin Knot.count)) (E : Fin Knot.count → Sheet) (i : Table.Role) : Sheet :=
  weightedSheet ((univ.filter fun p => fixed.v.role p = i).filter fun p => p ∈ S)
    (fun p => actual.g (fixed.v.cell p)) E

def roleBulk (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ)
    (S : Finset (Fin Knot.count)) (P : Table.Role → Sheet) : Prop :=
  ∀ i, GroupBound D v c l r (univ.filter fun p => fixed.v.role p = i) S
    (fun p => actual.g (fixed.v.cell p)) (fun p z => fixed.zone z p) (P i)

def totalHead (S : Finset Tri) (E : Tri → Sheet) : Sheet :=
  weightedSheet (univ.filter fun q => q ∈ S) (fun q => actual.g q.1) E

def totalBulk (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ)
    (S : Finset Tri) (P : Sheet) : Prop :=
  GroupBound D v c l r univ S (fun q => actual.g q.1) (sharedZone v) P

variable {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {B : Vectors} {U : Ends}

theorem roles_mixed (S : Finset (Fin Knot.count)) (E : Fin Knot.count → Sheet)
    (P : Table.Role → Sheet)
    (h : ∀ p ∈ S, 0 < actual.g (fixed.v.cell p) → Box D v c l r (fun z => fixed.zone z p) (E p))
    (hb : roleBulk D v c l r S P)
    (hs : ∀ i a e, roleHead S E i a e + P i a e ≤ (B i a e : ℝ) / Fold.ticks) :
    Fold.Roles D v c l r B := by
  intro w z hp t hl hr i
  exact mixed_boxes (B := B i) (univ.filter fun p => fixed.v.role p = i) S
    (fun p => actual.g (fixed.v.cell p)) E (fun p z => fixed.zone z p) (P i)
    (fun p => actual.nonneg (fixed.v.cell p)) h (hb i) (hs i) w z hp t hl hr

theorem total_mixed (S : Finset Tri) (E : Tri → Sheet) (P : Sheet)
    (h : ∀ q ∈ S, 0 < actual.g q.1 → Box D v c l r (sharedZone v q) (E q))
    (hb : totalBulk D v c l r S P)
    (hs : ∀ a e, totalHead S E a e + P a e ≤ (U a e : ℝ) / Fold.ticks) :
    Fold.Total D v c l r U := by
  intro w z hp t hl hr
  exact (shared_sum z hp.role c t).trans_le
    (mixed_boxes (B := U) univ S (fun q => actual.g q.1) E (sharedZone v) P
      (fun q => actual.nonneg q.1) h hb hs w z hp t hl hr)

end NTL157.Node

#print axioms NTL157.Node.roles_mixed
#print axioms NTL157.Node.total_mixed
