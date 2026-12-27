import NTL157.KnotFields
import NTL157.AnglePlan

/-! Interpolation on the two triangles split at the increasing diagonal.
The coordinate keys are normalized to the unit square. Clock values stay
in ticks, a positive rescaling that preserves all order comparisons. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle GridLine.Design

def tickAt (f : List ℕ) (x y : ℕ) : ℝ :=
  (digit (2^49) (f.getD x 0) y : ℝ) - 2^48

def fieldKey (f : List ℕ) (i : Grid 160) (upper : Bool) : AffineKey :=
  let x := i.1.val
  let y := i.2.val
  let a := tickAt f x y
  let b := if upper then tickAt f x (y+1) else tickAt f (x+1) y
  let c := tickAt f (x+1) (y+1)
  let r := if upper then c-b else b-a
  let s := if upper then b-a else c-b
  ⟨160*r,160*s,a-r*x-s*y⟩

theorem field_upper (f : List ℕ) (i : Grid 160) (z : ℝ × ℝ) :
    let x := i.1.val
    let y := i.2.val
    let u := 160*z.1 - x
    let v := 160*z.2 - y
    evalKey (fieldKey f i true) z =
      (1-v)*tickAt f x y + (v-u)*tickAt f x (y+1) + u*tickAt f (x+1) (y+1) := by
  simp only [fieldKey,evalKey,if_true]
  ring

theorem field_lower (f : List ℕ) (i : Grid 160) (z : ℝ × ℝ) :
    let x := i.1.val
    let y := i.2.val
    let u := 160*z.1 - x
    let v := 160*z.2 - y
    evalKey (fieldKey f i false) z =
      (1-u)*tickAt f x y + (u-v)*tickAt f (x+1) y + v*tickAt f (x+1) (y+1) := by
  simp only [fieldKey,evalKey,Bool.false_eq_true,if_false]
  ring

def thresholds : List ℕ :=
  [12,14,15,16,28,30,31,32,42,44,45,46,58,60,61,62,76]

def distance (i : Grid 160) (upper : Bool) : ℕ :=
  let d := (i.1.val:ℤ)-i.2.val
  min d.natAbs (if upper then (d-1).natAbs else (d+1).natAbs)

def earlyRole (i : Grid 160) (upper : Bool) : Table.Role :=
  ⟨(thresholds.filter (fun a => decide (a ≤ distance i upper))).length,by
    apply lt_of_le_of_lt (List.length_filter_le _ _)
    decide⟩

def classOf (i : Grid 160) (upper : Bool) (j : Fin 4) : Table.Role :=
  if j.val = 0 then earlyRole i upper else ⟨17+j.val,by omega⟩

def phaseKey (j : Fin 4) : AffineKey := ⟨0,0,if j.val = 0 then 0 else 1⟩

def clockKey (F : Fields) (i : Grid 160) (upper : Bool) (j : Fin 4) : AffineKey :=
  fieldKey (if j.val = 0 then F.U else F.S) i upper

theorem stage_eval (j : Fin 4) (z : ℝ × ℝ) :
    evalKey (phaseKey j) z = if j.val = 0 then 0 else 1 := by
  simp [phaseKey,evalKey]

end NTL157.Knot

#print axioms NTL157.Knot.field_upper
#print axioms NTL157.Knot.field_lower
#print axioms NTL157.Knot.earlyRole
#print axioms NTL157.Knot.stage_eval
