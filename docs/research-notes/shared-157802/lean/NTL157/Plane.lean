import Mathlib.Tactic.Abel
import NTL157.Intercept
import NTL157.Cyclic
import NTL157.Slope

/-!
One field and one cyclic intercept suffice for all sites in D1-D2.
The outer data E may encode the forms and the phase. Each site's offset
is allowed to depend on E. A change of variables at a single pivot never
changes the distribution of the samples used to draw the entire board.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Plane
open Finset Intercept
open scoped Classical

abbrev Draw (L : ℕ) (E K : Type) := ZMod L × E × K × K

structure Site (L : ℕ) (E K : Type) where
  period : ℕ
  radius : ℕ
  pos : K × K
  b : ℝ
  offset : E → ZMod L
  divides : period ∣ L
  positive : 0 < radius
  fits : 2*radius ≤ period
  nonneg : 0 ≤ b

variable {L : ℕ} [NeZero L] {E K : Type} [Field K]

namespace Site

variable (s : Site L E K) (lift : K →+ ZMod L)

def shift (z : E × K × K) := s.offset z.1 + lift (Slope.dot s.pos z.2)
def residual (o : Draw L E K) := o.1 + s.shift lift o.2
def atPivot := recenter (s.shift lift)
def window : Finset (ZMod L) := univ.filter (Cyclic.hit s.period s.radius)
def gain := (s.period : ℝ) / (2 * s.radius)
def mass (o : Draw L E K) := raw s.window (s.shift lift) s.b s.gain o

theorem raw_formula (o : Draw L E K) :
    s.mass lift o = if Cyclic.hit s.period s.radius (s.residual lift o)
      then s.b * s.gain else 0 := by
  simp only [mass, raw, window, mem_filter, mem_univ, true_and, residual, recenter_fst]
  split <;> rfl

omit [NeZero L] [Field K] in
theorem gain_nonneg : 0 ≤ s.gain := by
  have hr : (0:ℝ) < s.radius := by exact_mod_cast s.positive
  exact div_nonneg (Nat.cast_nonneg _) (mul_nonneg (by norm_num) hr.le)

omit [Field K] in
theorem window_gain :
    (s.window.card : ℝ) * s.gain = Fintype.card (ZMod L) := by
  have hq : 0 < s.period := lt_of_lt_of_le (Nat.mul_pos (by decide) s.positive) s.fits
  have h : s.window.card * s.period = L * (2*s.radius) :=
    Cyclic.hit_count hq s.divides s.fits
  have hh : (s.window.card : ℝ) * s.period = L * (2*(s.radius : ℝ)) := by exact_mod_cast h
  have hr : (0:ℝ) < s.radius := by exact_mod_cast s.positive
  rw [gain, ← mul_div_assoc, hh, mul_div_cancel_right₀ _ (mul_pos (by norm_num) hr).ne',
    ZMod.card]

theorem unbiased_mass [Fintype K] [Fintype E] [Nonempty E] :
    ∑ o : Draw L E K, uniform o * s.mass lift o = s.b :=
  unbiased s.window (s.shift lift) s.b s.gain s.window_gain

omit [NeZero L] in
/-- The predecessor's residual in the coordinates of the pivot. -/
theorem relative (t : Site L E K) (o : Draw L E K) :
    t.residual lift ((s.atPivot lift).symm o) =
      o.1 + (t.offset o.2.1 - s.offset o.2.1) +
      lift (Slope.dot (t.pos - s.pos) o.2.2) := by
  change o.1 - s.shift lift o.2 + t.shift lift o.2 = _
  have hd : Slope.dot (t.pos - s.pos) o.2.2 =
      Slope.dot t.pos o.2.2 - Slope.dot s.pos o.2.2 := by
    simp only [Slope.dot, Prod.fst_sub, Prod.snd_sub]
    ring
  rw [hd, map_sub, shift, shift]
  abel

/-- The common dependence of the predecessor test on the slope projection. -/
def along (t : Site L E K) (u : ZMod L) (e : E) (k v : K) : ℝ :=
  if Cyclic.hit t.period t.radius (u + (t.offset e - s.offset e) + lift (k*v))
  then t.b * t.gain else 0

theorem mass_along (t : Site L E K) {d : K × K} {k : K}
    (h : t.pos - s.pos = (k * d.1, k * d.2))
    (u : ZMod L) (e : E) (V : K × K) :
    t.mass lift ((s.atPivot lift).symm (u, e, V)) =
      s.along lift t u e k (Slope.dot d V) := by
  have hd : Slope.dot (t.pos - s.pos) V = k * Slope.dot d V := by
    rw [h]
    unfold Slope.dot
    dsimp
    ring
  rw [raw_formula, relative]
  simp only [hd, along]

end Site
end NTL157.Plane

#print axioms NTL157.Plane.Site.window_gain
#print axioms NTL157.Plane.Site.unbiased_mass
#print axioms NTL157.Plane.Site.relative
#print axioms NTL157.Plane.Site.mass_along
