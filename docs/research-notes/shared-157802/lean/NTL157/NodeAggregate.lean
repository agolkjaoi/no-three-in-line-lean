import NTL157.NodeSum

/-! Two applications of the sheet sum. The individual pass uses the actual
role partition. The total pass counts each triangle once across all bands. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

abbrev Tri := Grid 160 × Bool

def sharedZone (v : Table.Role) (q : Tri) (z : ℝ × ℝ) :=
  if v.val < 18 then smallZone fields q.1 q.2 (fixed.value z)
  else largeZone fields q.1 q.2 (fixed.value z)

def roleSum (E : Fin Knot.count → Sheet) (i : Table.Role) : Sheet :=
  weightedSheet (univ.filter fun p => fixed.v.role p = i) (fun p => actual.g (fixed.v.cell p)) E

def totalSum (E : Tri → Sheet) : Sheet :=
  weightedSheet univ (fun q => actual.g q.1) E

variable {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {B : Vectors} {U : Ends}

theorem roles_pos (E : Fin Knot.count → Sheet)
    (h : ∀ p, 0 < actual.g (fixed.v.cell p) → Box D v c l r (fun z => fixed.zone z p) (E p))
    (hs : ∀ i a e, roleSum E i a e ≤ (B i a e : ℝ) / Fold.ticks) :
    Fold.Roles D v c l r B := by
  intro w z hp t hl hr i
  exact weighted_boxes (univ.filter fun p => fixed.v.role p = i)
    (fun p => actual.g (fixed.v.cell p)) E (fun p z => fixed.zone z p)
    (fun _ => actual.nonneg _) (fun p _ => h p) (hs i) w z hp t hl hr

theorem roles_of_boxes (E : Fin Knot.count → Sheet)
    (h : ∀ p, Box D v c l r (fun z => fixed.zone z p) (E p))
    (hs : ∀ i a e, roleSum E i a e ≤ (B i a e : ℝ) / Fold.ticks) :
    Fold.Roles D v c l r B :=
  roles_pos E (fun p _ => h p) hs

theorem shared_sum (z : ℝ × ℝ) (hv : fixed.role z = v) (c : Chart) (t : ℝ) :
    Knot.shared z c t =
      ∑ q : Tri, actual.g q.1 * spanLength z c (sharedZone v q z) t := by
  rw [Knot.shared,hv,Fintype.sum_prod_type]
  by_cases he : v.val < 18
  · simp only [sharedZone,if_pos he,total]
  · simp only [sharedZone,if_neg he,total]

theorem total_pos (E : Tri → Sheet)
    (h : ∀ q, 0 < actual.g q.1 → Box D v c l r (sharedZone v q) (E q))
    (hs : ∀ a e, totalSum E a e ≤ (U a e : ℝ) / Fold.ticks) :
    Fold.Total D v c l r U := by
  intro w z hp t hl hr
  exact (shared_sum z hp.role c t).trans_le
    (weighted_boxes (B := U) (univ : Finset Tri) (fun q => actual.g q.1) E (sharedZone v)
      (fun q => actual.nonneg q.1) (fun q _ => h q) hs w z hp t hl hr)

theorem total_of_boxes (E : Tri → Sheet)
    (h : ∀ q, Box D v c l r (sharedZone v q) (E q))
    (hs : ∀ a e, totalSum E a e ≤ (U a e : ℝ) / Fold.ticks) :
    Fold.Total D v c l r U :=
  total_pos E (fun q _ => h q) hs

end NTL157.Node

#print axioms NTL157.Node.roles_pos
#print axioms NTL157.Node.roles_of_boxes
#print axioms NTL157.Node.shared_sum
#print axioms NTL157.Node.total_pos
#print axioms NTL157.Node.total_of_boxes
