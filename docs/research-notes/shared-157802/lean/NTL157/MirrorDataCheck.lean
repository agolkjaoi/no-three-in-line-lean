import NTL157.KnotCornerTest
import NTL157.KnotTarget

/-! Kernel checks for transposition of the corrected arrays and strict
variation between the two endpoints of every increasing cell diagonal.
Both source triangles contain that diagonal in their closure. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Knot NoThreeLine Angle

def symmetricDigits (n b : ℕ) (f : List ℕ) : Bool :=
  allBelow n fun x => allBelow n fun y =>
    digit b (f.getD y 0) x == digit b (f.getD x 0) y

def varyingDigits (f : List ℕ) : Bool :=
  allBelow 160 fun x => allBelow 160 fun y =>
    !(sampleTick f x y == sampleTick f (x+1) (y+1))

def clockChecks (f : List ℕ) : Bool :=
  symmetricDigits 161 (2^49) f && varyingDigits f

set_option maxRecDepth 5000 in
set_option maxHeartbeats 6000000 in
theorem density_check : symmetricDigits 160 low words = true := by decide +kernel

set_option maxRecDepth 5000 in
set_option maxHeartbeats 6000000 in
theorem t_check : clockChecks fields.T = true := by decide +kernel

set_option maxRecDepth 5000 in
set_option maxHeartbeats 6000000 in
theorem u_check : clockChecks fields.U = true := by decide +kernel

set_option maxRecDepth 5000 in
set_option maxHeartbeats 6000000 in
theorem s_check : clockChecks fields.S = true := by decide +kernel

end NTL157.Mirror

#print axioms NTL157.Mirror.density_check
#print axioms NTL157.Mirror.t_check
#print axioms NTL157.Mirror.u_check
#print axioms NTL157.Mirror.s_check
