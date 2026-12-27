import NTL157.NodeWhole
import NTL157.NodeMixed

/-! Prepare a partition of the actual sources. A source is either treated
separately or covered by a selected whole pixel. Overcoverage is harmless.
No binwise chord inequality is assumed for the whole-pixel group. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

inductive Individual (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (B : Vectors) : Prop
  | prove (J : Finset (Fin Knot.count)) (E : Fin Knot.count → Sheet)
      (S : Table.Role → Finset (Grid 160)) (P : Table.Role → Sheet)
      (head : ∀ p ∈ J, 0 < actual.g (fixed.v.cell p) →
        Single D v c l r (fun z => fixed.zone z p) (E p))
      (cover : ∀ p ∉ J, 0 < actual.g (fixed.v.cell p) → fixed.v.cell p ∈ S (fixed.v.role p))
      (rest : ∀ i, Whole D v c l r (S i) (P i))
      (score : ∀ i a e, roleHead J E i a e + P i a e ≤ (B i a e : ℝ) / Fold.ticks)

inductive Common (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (B : Ends) : Prop
  | prove (J : Finset Tri) (E : Tri → Sheet) (S : Finset (Grid 160)) (P : Sheet)
      (head : ∀ q ∈ J, 0 < actual.g q.1 → Single D v c l r (sharedZone v q) (E q))
      (cover : ∀ q ∉ J, 0 < actual.g q.1 → q.1 ∈ S)
      (rest : Whole D v c l r S P)
      (score : ∀ a e, totalHead J E a e + P a e ≤ (B a e : ℝ) / Fold.ticks)

variable {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ}

theorem individual_roles {B : Vectors} (h : Individual D v c l r B) :
    Fold.Roles D v c l r B := by
  cases h with
  | prove J E S P head cover rest score =>
    refine roles_mixed J E P (fun p hp hg => single_box (head p hp hg)) ?_ score
    intro i w z hp t hl hr
    refine le_trans ?_ (whole_bound (rest i) w z hp t hl hr)
    apply role_cells
    intro p hp hg
    obtain ⟨hi,hn⟩ := mem_filter.mp hp
    rw [← (mem_filter.mp hi).2]
    exact cover p hn hg

private theorem cover_filter {I J : Finset Tri} {S : Finset (Grid 160)}
    (h : ∀ p ∉ J, 0 < actual.g p.1 → p.1 ∈ S) :
    ∀ p ∈ I.filter (fun p => p ∉ J), 0 < actual.g p.1 → p.1 ∈ S :=
  fun p hm => h p (mem_filter.mp hm).2

theorem common_total {B : Ends} (h : Common D v c l r B) : Fold.Total D v c l r B :=
  match h with
  | .prove J E S P head cover rest score =>
    total_mixed J E P (fun p hp hg => single_box (head p hp hg))
      (fun w z hp t hl hr =>
        (total_cells v (univ.filter fun p => p ∉ J) S
          (cover_filter cover) z c t).trans
          (whole_bound rest w z hp t hl hr)) score

end NTL157.Node

#print axioms NTL157.Node.individual_roles
#print axioms NTL157.Node.common_total
