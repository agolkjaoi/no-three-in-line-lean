import NTL157.MirrorPieces
import NTL157.MirrorBudget

/-! Apply the reflection theorem to the corrected density and clock.
The only assumed prices are at supported pivots strictly below the diagonal. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot GridLine.Design

def swapId : PieceId ≃ PieceId where
  toFun p := (p.1.swap,!p.2.1,p.2.2)
  invFun p := (p.1.swap,!p.2.1,p.2.2)
  left_inv p := by simp
  right_inv p := by simp

def index : Fin count ≃ Fin count := orderPieces.symm.trans (swapId.trans orderPieces)

theorem index_spec (r : Fin count) :
    orderPieces.symm (index r) =
      ((orderPieces.symm r).1.swap,!(orderPieces.symm r).2.1,(orderPieces.symm r).2.2) := by
  simp [index,swapId]

theorem fixed_sites (r : Fin count) (z : ℝ × ℝ) :
    estate fixed.v (index r) z.swap ↔ estate fixed.v r z := by
  simp only [estate_spec,index_spec,g_symm,tri_swap,field_swap fields.T (Or.inl rfl)]

def reflection : Reflects fixed actual where
  perm := index
  sites := fixed_sites
  labels r := by
    simp only [fixed,schedule,makePlan_v,pieces,index_spec,class_swap]
  weights r := by
    simp only [fixed,schedule,makePlan_v,pieces,index_spec,g_symm]
  stages r z := by
    simp only [fixed,schedule,makePlan_v,pieces,index_spec,stage_eval]
  times r z := by
    simp only [fixed,schedule,makePlan_v,pieces,index_spec,clock_swap]
  constant r w := by
    simp only [fixed,schedule,makePlan_v,pieces,stage_eval]
  active r := clock_nonflat (orderPieces.symm r).1 (orderPieces.symm r).2.1
    (orderPieces.symm r).2.2
  openSet := estate_open
  inside := estate_inside

theorem fixed_half (h : Half fixed actual) : fixed.priced actual :=
  priced_of_half reflection estate_ne h

theorem target_of_half (h : Half fixed actual) : Target157802 :=
  target_of_prices (fixed_half h)

end NTL157.Mirror

#print axioms NTL157.Mirror.index_spec
#print axioms NTL157.Mirror.fixed_sites
#print axioms NTL157.Mirror.fixed_half
#print axioms NTL157.Mirror.target_of_half
