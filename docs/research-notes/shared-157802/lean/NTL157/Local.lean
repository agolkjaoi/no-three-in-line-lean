import NTL157.Plane
import NTL157.Handoff

/-!
D2 to A. After recentering at a passed pivot, all local high-line
observables are functions of one projection of the common slope. This
file constructs the directional moment data rather than postulating it.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane
open Finset Intercept
open scoped Classical

variable {L : ℕ} [NeZero L] {E K I : Type} [Field K] [Fintype E] [Fintype K]

/-- A local experiment at one site. The direction function need only be
nondegenerate on the finite set here. The low alarm can use the entire draw. -/
structure Local (L : ℕ) (E K I : Type) where
  site : Site L E K
  dirs : Finset I
  d : I → K × K
  value : I → ZMod L → E → K → ℝ
  low : Draw L E K → Prop
  B : ℝ
  T : ℝ
  cap : ℝ

namespace Local
variable (a : Local L E K I) (ℓ : K →+ ZMod L)

def e (i : I) (u : ZMod L) (z : E) := Slope.avg (a.value i u z)
def center (u : ZMod L) (z : E) := ∑ i ∈ a.dirs, a.e i u z
def large (o : Draw L E K) : Prop := a.B + a.T < a.center o.1 o.2.1

def y (i : I) (o : Draw L E K) : ℝ :=
  a.value i (a.site.atPivot ℓ o).1 o.2.1 (Slope.dot (a.d i) o.2.2)

def avgY (i : I) (o : Draw L E K) : ℝ :=
  a.e i (a.site.atPivot ℓ o).1 o.2.1

def pivot (ε : ℝ) : Pivot (Draw L E K) where
  base := a.site.b
  raw := a.site.mass ℓ
  lowBad o := a.low (a.site.atPivot ℓ o)
  meanBad o := a.large (a.site.atPivot ℓ o)
  high o := ∑ i ∈ a.dirs, a.y ℓ i o
  center o := a.center (a.site.atPivot ℓ o).1 o.2.1
  B := a.B
  T := a.T
  lowCost := ε/6 * a.site.b
  meanCost := ε/6 * a.site.b
  squareCost := a.site.b * (a.cap * (a.B + a.T))

/-- A frequency on passing samples, with no division. -/
def rare (event : Draw L E K → Prop) (ε : ℝ) : Prop :=
  (∑ u ∈ a.site.window, ∑ r : E × K × K, if event (u,r) then (1:ℝ) else 0) ≤
    (a.site.window.card : ℝ) * Fintype.card (E × K × K) * (ε/6)

structure Bounds (ε : ℝ) : Prop where
  gap : 0 < a.T
  risk : 0 ≤ a.B
  cap_nonneg : 0 ≤ a.cap
  single : ∀ i ∈ a.dirs, a.d i ≠ 0
  pair : ∀ i ∈ a.dirs, ∀ j ∈ a.dirs, i ≠ j → Slope.det (a.d i) (a.d j) ≠ 0
  bound : ∀ i ∈ a.dirs, ∀ u z x, 0 ≤ a.value i u z x ∧ a.value i u z x ≤ a.cap
  line : a.rare a.low ε
  tail : a.rare a.large ε
  tolerance : a.cap * (a.B + a.T) ≤ ε/6 * a.T^2



def fixedWeight (u : ZMod L) (z : E) : ℝ :=
  if a.large (u,z,0) then 0 else
    (1 / ((Fintype.card (ZMod L) : ℝ) * Fintype.card (E × K × K))) *
    (if u ∈ a.site.window then a.site.b * a.site.gain else 0)

/-- Pivot passage and the good-mean restriction preserve every zero
slope sum. The low alarm need not be constant on the slope fibres. -/
theorem lift_zero (ε : ℝ) (f : ZMod L → E → K × K → ℝ)
    (zero : ∀ u z, ∑ V, f u z V = 0) :
    ∑ o : Draw L E K, (a.pivot ℓ ε).goodWeight uniform o *
      f (a.site.atPivot ℓ o).1 o.2.1 o.2.2 = 0 := by
  let g (o : Draw L E K) := a.fixedWeight o.1 o.2.1 * f o.1 o.2.1 o.2.2
  calc
    _ = ∑ o : Draw L E K, g (a.site.atPivot ℓ o) := by
      refine sum_congr rfl fun o _ => ?_
      simp only [g, fixedWeight, Pivot.goodWeight, pivot, large, Site.atPivot,
        recenter_snd, recenter_fst, Site.mass, raw, uniform]
      split
      · rfl
      · split <;> rfl
    _ = ∑ o : Draw L E K, g o := Equiv.sum_comp _ _
    _ = 0 := by
      rw [Fintype.sum_prod_type]
      apply sum_eq_zero
      intro u _
      rw [Fintype.sum_prod_type]
      apply sum_eq_zero
      intro z _
      change ∑ V, a.fixedWeight u z * f u z V = 0
      rw [← mul_sum, zero, mul_zero]

theorem centered (ε : ℝ) {i : I} (hd : a.d i ≠ 0) :
    ∑ o : Draw L E K, (a.pivot ℓ ε).goodWeight uniform o *
      ((a.cap - 2*a.avgY ℓ i o) * (a.y ℓ i o - a.avgY ℓ i o)) = 0 := by
  refine a.lift_zero ℓ ε (fun u z V =>
    (a.cap - 2*a.e i u z) * (a.value i u z (Slope.dot (a.d i) V) - a.e i u z)) ?_
  intro u z
  rw [← mul_sum, e, Slope.centered hd, mul_zero]

theorem cross (ε : ℝ) {i j : I} (hd : Slope.det (a.d i) (a.d j) ≠ 0) :
    ∑ o : Draw L E K, (a.pivot ℓ ε).goodWeight uniform o *
      ((a.y ℓ i o - a.avgY ℓ i o) * (a.y ℓ j o - a.avgY ℓ j o)) = 0 := by
  refine a.lift_zero ℓ ε (fun u z V =>
    (a.value i u z (Slope.dot (a.d i) V) - a.e i u z) *
    (a.value j u z (Slope.dot (a.d j) V) - a.e j u z)) ?_
  exact fun u z => Slope.cross hd _ _

theorem directions [Nonempty E] {ε : ℝ} (h : a.Bounds ε) :
    (a.pivot ℓ ε).Directions univ uniform a.dirs (a.y ℓ) (a.avgY ℓ) a.cap := by
  refine ⟨h.gap, h.risk, h.cap_nonneg, fun o _ => raw_nonneg
    (A := a.site.window) (off := a.site.shift ℓ) a.site.nonneg a.site.gain_nonneg o,
    a.site.unbiased_mass ℓ, ?_, ?_, ?_, fun _ _ => rfl, fun _ _ => rfl,
    fun i hi o _ => h.bound i hi _ _ _, fun i hi => (a.centered ℓ ε (h.single i hi)).le,
    fun i hi j hj he => (a.cross ℓ ε (h.pair i hi j hj he)).le, le_rfl⟩
  · exact charge a.site.window (a.site.shift ℓ) a.site.nonneg a.site.gain_nonneg
      a.site.window_gain a.low h.line
  · exact charge a.site.window (a.site.shift ℓ) a.site.nonneg a.site.gain_nonneg
      a.site.window_gain a.large h.tail
  · intro o _ hn
    exact le_of_not_gt hn

end Local
end NTL157.Plane

#print axioms NTL157.Plane.Local.lift_zero
#print axioms NTL157.Plane.Local.centered
#print axioms NTL157.Plane.Local.cross
#print axioms NTL157.Plane.Local.directions
