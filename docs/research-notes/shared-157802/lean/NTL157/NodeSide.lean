import NTL157.NodeSlope
import NTL157.NodeWall

/-! A certificate for one side of a radial section, with either sign.
A valid wall need not be the most restrictive one. The six returned
integers measure signed distances in units 1/τ. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

abbrev Moving := ℝ × ℝ → Set (ℝ × ℝ)

structure Side (D : Shape) (v : Table.Role) (c : Chart) (l r : ℝ) (U : Moving)
    (τ sign : ℝ) (E : Signed) where
  f : AffineKey
  cap : AffineKey
  wall : Wall D v U f cap
  a : ℝ
  b : ℝ
  k : ℝ
  p : Wts
  left : 0 ≤ a
  right : 0 ≤ b
  sum : 0 < a+b
  factor : 0 < k
  start : a = k * (sign * gradient f c l)
  stop : b = k * (sign * gradient f c r)
  high : ∀ i, (k*τ)*slack D f cap i ≤ p i
  row : ∀ i, Roof a b (p i) (E i 0) (E i 1)

variable {D : Shape} {v : Table.Role} {c : Chart} {l r t sign τ : ℝ} {U : Moving}
    {E : Signed} {w : Wts} {z : ℝ × ℝ}

theorem side_bound (S : Side D v c l r U τ sign E) (ht : 0 < τ) (hsgn : sign*sign = 1)
    (hp : Fold.Pivot D v w z) (hl : l < t) (hr : t < r) (s : ℝ)
    (h : rayAt z c t s ∈ U z) :
    sign*s ≤ surface w (unitAt l r t) (unscale E τ) := by
  rw [surface_unscale]
  obtain ⟨hu,hu'⟩ := strict_unit hl hr
  exact roof_cap (E := fun i e => (E i e:ℝ)) hp.simple hu hu' S.left S.right S.sum
    S.factor ht hsgn S.start S.stop S.high S.row
    (face_bound hp.simple hp.point S.f S.cap c hl hr s (S.wall w z hp _ h))

def fromRows (f cap : AffineKey) (hw : Wall D v U f cap) (a b K : ℤ)
    (p : Fin 3 → ℤ) (k : ℝ) (hk : 0 < k)
    (ha : 0 ≤ a) (hb : 0 ≤ b) (hs : 0 < a+b) (hK : 0 ≤ K)
    (h₀ : (a:ℝ) = k * (sign * gradient f c l))
    (h₁ : (b:ℝ) = k * (sign * gradient f c r))
    (high : ∀ i, (k*τ)*slack D f cap i ≤ (p i:ℝ))
    (hpos : ∀ i, 0 < p i → 0 < a ∧ 0 < b)
    (he : ∀ i, evalnode (p i) a b K = (E i 0,E i 1)) :
    Side D v c l r U τ sign E :=
  ⟨f,cap,hw,a,b,k,(fun i => (p i:ℝ)),by exact_mod_cast ha,by exact_mod_cast hb,
    by exact_mod_cast hs,hk,h₀,h₁,high,
    fun i => evalnode_roof ha hb hs hK (hpos i) (he i)⟩

end NTL157.Node

#print axioms NTL157.Node.side_bound
#print axioms NTL157.Node.fromRows
