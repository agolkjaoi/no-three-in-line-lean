import NTL157.MirrorTarget
import NTL157.KnotBins
import NTL157.AngleBlend

/-! Common conventions for integer endpoint enclosures. A node gives two
samples at each of three spatial vertices. Slopes run from left to right. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Fold
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror GridLine.Design

abbrev Ends := Fin 3 → Fin 2 → ℕ
abbrev Rows := Fin 3 → Fin 3 → ℕ
abbrev Wts := Fin 3 → ℝ
abbrev Vectors := Table.Role → Ends

def mix (u x y : ℝ) := (1-u)*x+u*y

def row (G : Rows) (g : ℕ) (a i : Fin 3) : ℝ := (G a i : ℝ)/g

def lerp (u : ℝ) (E : Ends) (i : Fin 3) : ℝ := mix u (E i 0) (E i 1)

def fine (w : Wts) (u : ℝ) (E : Ends) := blend w (lerp u E)

def coarse (w : Wts) (G : Rows) (g : ℕ) (u : ℝ) (E : Ends) :=
  blend w (fun a => blend (row G g a) (lerp u E))

def pos (k m : ℕ) : ℝ := (k:ℝ)/m
def subpos (k m : ℕ) (u : ℝ) := mix u (pos k m) (pos (k+1) m)

def ticks : ℕ := 10^6
def scale : ℕ := 2^24

def up (x d : ℕ) := (x+d-1)/d

def carry (G : Rows) (g : ℕ) (E : Ends) (a : Fin 3) (e : Fin 2) :=
  up (∑ i, G a i * E i e) g

def piece (G : Rows) (g m k : ℕ) (E : Ends) (a : Fin 3) :=
  up ((m-k)*carry G g E a 0 + k*carry G g E a 1) m

def assemble (G : Rows) (g m k eta : ℕ) (E U : Ends) : Ends := fun a e =>
  up (piece G g m (k+e.val) E a + eta*U a e) scale

def bill (l r : ℝ) (E : Ends) (i : Fin 3) :=
  squareCost l r ((E i 0:ℝ)/ticks) ((E i 1:ℝ)/ticks)

theorem scale_pos : 0 < scale := by decide
theorem ticks_pos : 0 < ticks := by decide

end NTL157.Fold

#print axioms NTL157.Fold.scale_pos
#print axioms NTL157.Fold.ticks_pos
