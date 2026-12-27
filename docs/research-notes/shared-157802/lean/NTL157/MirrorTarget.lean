import NTL157.MirrorScope
import NTL157.MirrorTree

/-! The four-child rule and literal root geometry supply coverage. The
input is a valid subdivision for each positive representative and its
leaf bounds, with the original role constraints. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

def Forest : Prop :=
  ∀ i s, InHalf i s → Covered i s (baseShape i s)

theorem half_of_forest (h : Forest) : Half fixed actual := by
  intro z hz hr hy
  obtain ⟨i,s,j,hp,hd,hw,hv⟩ := root_cover z hz hr hy
  exact covered_price (h i s hp) z hz hr hd j hw hv

theorem target_of_forest (h : Forest) : Target157802 :=
  target_of_half (half_of_forest h)

end NTL157.Mirror

#print axioms NTL157.Mirror.half_of_forest
#print axioms NTL157.Mirror.target_of_forest
