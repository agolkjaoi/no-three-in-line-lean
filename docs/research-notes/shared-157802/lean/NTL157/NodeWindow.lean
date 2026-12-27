import NTL157.NodeWall

/-! The transverse coordinate at a given slab position is affine separately
in the pivot, slope and slab coordinate. Keep their signs in the formula
for the slope. The two grid indices are always unsigned. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

def major (c : Chart) (x : ℝ × ℝ) := if c.1 then x.1 else x.2
def minor (c : Chart) (x : ℝ × ℝ) := if c.1 then x.2 else x.1
def majorIndex (c : Chart) (i : Grid 160) := if c.1 then i.1 else i.2
def minorIndex (c : Chart) (i : Grid 160) := if c.1 then i.2 else i.1

def slabEdge (j : Fin 160) (e : Bool) : ℝ :=
  if e then ((j.val:ℝ)+1)/160 else (j.val:ℝ)/160

def transverse (c : Chart) (z : ℝ × ℝ) (t x : ℝ) : ℝ :=
  minor c z + (if c.2 then -1 else 1) * t * (x-major c z)

def windowValue (D : Shape) (c : Chart) (l r : ℝ) (i : Grid 160)
    (a : Fin 3) (e d : Bool) :=
  transverse c (D.vertex a) (if e then r else l) (slabEdge (majorIndex c i) d)

/-- The interval of the twelve extremal candidates must meet the open
minor-coordinate pixel. The two witnesses may be different. -/
def Hit (D : Shape) (c : Chart) (l r : ℝ) (i : Grid 160) : Prop :=
  (∃ a e d, windowValue D c l r i a e d < slabEdge (minorIndex c i) true) ∧
  (∃ a e d, slabEdge (minorIndex c i) false < windowValue D c l r i a e d)

theorem transverse_ray (c : Chart) (z : ℝ × ℝ) (t s : ℝ) :
    transverse c z t (major c (rayAt z c t s)) = minor c (rayAt z c t s) := by
  rcases c with ⟨a,b⟩
  cases a <;> cases b <;> norm_num [transverse,major,minor,rayAt] <;> ring

theorem shared_edges {v : Table.Role} {q : Tri} {z x : ℝ × ℝ}
    (c : Chart) (hx : x ∈ sharedZone v q z) :
    (slabEdge (majorIndex c q.1) false < major c x ∧ major c x < slabEdge (majorIndex c q.1) true) ∧
    (slabEdge (minorIndex c q.1) false < minor c x ∧ minor c x < slabEdge (minorIndex c q.1) true) := by
  have ht : holds (triFaces q.1 q.2) x := by
    unfold sharedZone at hx
    split at hx <;> exact hx.2.2.1
  obtain ⟨h₁,h₂,h₃,h₄,_⟩ := (tri_spec _ _ _).mp ht
  rcases c with ⟨a,b⟩
  cases a <;> norm_num [major,minor,majorIndex,minorIndex,slabEdge] <;>
    constructor <;> constructor <;> linarith only [h₁,h₂,h₃,h₄]

def transverseKey (c : Chart) (t x : ℝ) : AffineKey :=
  let m := (if c.2 then -1 else 1)*t
  if c.1 then ⟨-m,1,m*x⟩ else ⟨1,-m,m*x⟩

theorem transverse_key (c : Chart) (z : ℝ × ℝ) (t x : ℝ) :
    evalKey (transverseKey c t x) z = transverse c z t x := by
  rcases c with ⟨a,b⟩
  cases a <;> cases b <;> norm_num [transverseKey,evalKey,transverse,major,minor] <;> ring

theorem transverse_blend {D : Shape} {w : Wts} {z : ℝ × ℝ}
    (hw : Simplex w) (he : D.atW w = z) (c : Chart) (t x : ℝ) :
    transverse c z t x = ∑ a, w a * transverse c (D.vertex a) t x := by
  simpa only [he,transverse_key] using eval_atW D (transverseKey c t x) w hw.2

end NTL157.Node

#print axioms NTL157.Node.transverse_ray
#print axioms NTL157.Node.shared_edges
#print axioms NTL157.Node.transverse_key
#print axioms NTL157.Node.transverse_blend
