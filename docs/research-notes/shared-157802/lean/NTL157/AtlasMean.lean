import NTL157.AtlasCodes

/-! # D4. Equality with the sum of raw products on the common draw

First undo the one-dimensional slope projection at each primitive
direction. At a fixed slope vector, sum the raw products exactly once
per code. Each summand may then use its own nonprimitive displacement
for the scalar slope average.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design
open Finset NoThreeLine Plane
open scoped Classical
variable {n L M : ℕ} [Fact M.Prime] {E : Type} (a : Design n L M E)
    {x : Grid n} {d : Dir} {c : Code}

variable [NeZero L]

def rawAt (x : Grid n) (u : ZMod L) (e : E)
    (V : ZMod M × ZMod M) (y : Grid n) :=
  (a.site y).mass a.lift (((a.site x).atPivot a.lift).symm (u,e,V))

def codeMean (x : Grid n) (u : ZMod L) (e : E) (c : Code) :=
  (∑ V, a.rawAt x u e V (first x c) * a.rawAt x u e V (last x c)) / (M:ℝ)^2

theorem rawAt_nonneg (x : Grid n) (u : ZMod L) (e : E)
    (V : ZMod M × ZMod M) (y : Grid n) :
    0 ≤ a.rawAt x u e V y := by
  rw [rawAt,Site.raw_formula]
  split
  · exact mul_nonneg (a.site y).nonneg (a.site y).gain_nonneg
  · exact le_rfl

theorem codeMean_nonneg (x : Grid n) (u : ZMod L) (e : E) (c : Code) :
    0 ≤ a.codeMean x u e c :=
  div_nonneg (sum_nonneg fun V _ => mul_nonneg (a.rawAt_nonneg x u e V _)
    (a.rawAt_nonneg x u e V _)) (sq_nonneg _)

theorem ray_mean (hd : d ∈ dirs a.H n) (x : Grid n) (u : ZMod L) (e : E) :
    Slope.avg ((a.plan.ray x d).unmarked (a.site x) a.lift a.site u e) =
      (∑ V, Pairs.risk (a.prev x d) (a.rawAt x u e V)) / (M:ℝ)^2 := by
  let r := a.plan.ray x d
  have hr : r.aligned (a.site x) a.site := by
    intro y hy
    change (a.site y).pos - (a.site x).pos =
      ((idx x d y : ZMod M)*(vec M d).1, (idx x d y : ZMod M)*(vec M d).2)
    rw [a.positions, a.positions]
    exact displacement M (spec (a.mem_prev.mp hy).1)
  let g := r.unmarked (a.site x) a.lift a.site u e
  have h (V : ZMod M × ZMod M) :
      Pairs.risk (a.prev x d) (a.rawAt x u e V) = g (Slope.dot (vec M d) V) := by
    have hh := r.identify (a.site x) a.lift a.site hr (((a.site x).atPivot a.lift).symm (u,e,V))
    rw [Equiv.apply_symm_apply] at hh
    exact hh
  change Slope.avg g = _
  simp_rw [h]
  rw [Slope.single (vec_ne (M := M) (mem_dirs.mp hd).1) g,Slope.avg,ZMod.card]
  have hm : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  field_simp

theorem originalMean_codes (x : Grid n) (u : ZMod L) (e : E) :
    a.plan.originalMean x u e = ∑ c ∈ a.codes x, a.codeMean x u e c := by
  have h : a.plan.originalMean x u e =
      ∑ d ∈ dirs a.H n, (∑ V, Pairs.risk (a.prev x d) (a.rawAt x u e V)) / (M:ℝ)^2 :=
    sum_congr rfl fun d hd => a.ray_mean hd x u e
  rw [h]
  have hf (V : ZMod M × ZMod M) :
      (∑ d ∈ dirs a.H n, Pairs.risk (a.prev x d) (a.rawAt x u e V)) =
      ∑ c ∈ a.codes x, a.rawAt x u e V (first x c) * a.rawAt x u e V (last x c) :=
    a.high_risk_codes _ _
  simp only [codeMean,div_eq_mul_inv,← sum_mul]
  rw [sum_comm (s := dirs a.H n),sum_comm (s := a.codes x)]
  exact congrArg (· * _) (sum_congr rfl fun V _ => hf V)

theorem codeMean_along (hc : c ∈ a.codes x) (hm : n < M) (u : ZMod L) (e : E) :
    a.codeMean x u e c = Slope.avg (fun v =>
      (a.site x).along a.lift (a.site (first x c)) u e c.2.1 v *
      (a.site x).along a.lift (a.site (last x c)) u e c.1 v) := by
  obtain ⟨_,_,_,_,_,_,h⟩ := a.mem_codes.mp hc
  let f := fun v =>
    (a.site x).along a.lift (a.site (first x c)) u e c.2.1 v *
    (a.site x).along a.lift (a.site (last x c)) u e c.1 v
  have he (V : ZMod M × ZMod M) :
      a.rawAt x u e V (first x c) * a.rawAt x u e V (last x c) =
      f (Slope.dot (vec M c.2.2) V) := by
    unfold rawAt f
    rw [(a.site x).mass_along a.lift (a.site (first x c)) (d := vec M c.2.2) (k := c.2.1)
      (by rw [a.positions,a.positions]; exact displacement M h.near),
      (a.site x).mass_along a.lift (a.site (last x c)) (d := vec M c.2.2) (k := c.1)
      (by rw [a.positions,a.positions]; simpa only [Int.cast_natCast] using displacement M h.far)]
  change a.codeMean x u e c = Slope.avg f
  simp_rw [codeMean,he]
  rw [Slope.single (h.field hm) f,Slope.avg,ZMod.card]
  have hp : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  field_simp

end NTL157.GridLine.Design

#print axioms NTL157.GridLine.Design.rawAt_nonneg
#print axioms NTL157.GridLine.Design.codeMean_nonneg
#print axioms NTL157.GridLine.Design.ray_mean
#print axioms NTL157.GridLine.Design.originalMean_codes
#print axioms NTL157.GridLine.Design.codeMean_along
