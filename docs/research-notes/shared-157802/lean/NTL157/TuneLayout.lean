import NTL157.TuneInput

/-! D1 and D3. A common auxiliary draw supplies every site. Projection
of the same lift to the divisor of a role gives its local lift exactly.
All radii use the integer tick counts in the supplied setup. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune
open NoThreeLine GridLine

variable {n M P : ℕ} {F : Type} {s : Setup n M}

theorem Setup.half (s : Setup n M) (v : Table.Role) : 2*s.k v ≤ M := by
  have h := (s.gain v).fits
  omega

theorem Setup.fits (s : Setup n M) (v : Table.Role) :
    2*(2001*s.p v*s.k v) ≤ 2001*M*s.p v := by
  calc
    _ = 2001*s.p v*(2*s.k v) := by ring
    _ ≤ 2001*s.p v*M := Nat.mul_le_mul_left _ (s.half v)
    _ = _ := by ring

namespace Sample
variable (e : Sample s P F) (b : Raw n)

def point (x : Grid n) : Label.Data 2001 M P (s.p (b.role x)) (ZMod M × F) where
  divides := e.divides (b.role x)
  c := Table.group (b.role x) + 1
  position := pos M x
  quad t := e.quad x t.2
  radius := 2001*s.p (b.role x)*s.k (b.role x)
  positive := Nat.mul_pos (Nat.mul_pos (by decide) (s.pos _)) (s.ticks _)
  fits := s.fits (b.role x)
  mass := b.b x
  nonneg := b.nonneg x

variable [Fact M.Prime]

def site (x : Grid n) : Plane.Site (2001*M*P) (ZMod M × F) (ZMod M) :=
  Label.site (e.point b x) e.unit Prod.fst

theorem offset (x : Grid n) (t : ZMod M × F) :
    (e.site b x).offset t =
      JointLift.lift 2001 P e.unit (-(((Table.group (b.role x)+1:ℕ) : ZMod M)*t.1)) -
      ((M*(Table.group (b.role x)+1)^2:ℕ) : ZMod (2001*M*P)) -
      Label.whole (2001*M) (e.quad x t.2) := rfl

def layout : LowRole.Layout (e.site b) (JointLift.lift 2001 P e.unit)
    n 21 9 (2048*s.U^112) where
  B := 2001
  p := s.p
  k := s.k
  role := b.role
  base := by decide
  pos := s.pos
  unit r := JointLift.divisor_unit e.unit (e.divides r)
  ticks := s.ticks
  fits := s.half
  mesh := s.long
  proj r := Nat.mul_dvd_mul_left (2001*M) (e.divides r)
  lift r y := JointLift.project_lift 2001 e.unit (e.divides r) y
  per _ := rfl
  rad _ := rfl
  weight := b.weight
  width := s.cap

end Sample

end NTL157.Tune

#print axioms NTL157.Tune.Setup.half
#print axioms NTL157.Tune.Setup.fits
#print axioms NTL157.Tune.Sample.offset
#print axioms NTL157.Tune.Sample.layout
