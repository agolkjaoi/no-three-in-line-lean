import NTL157.Label
import NTL157.Phase
import Mathlib.Tactic.FieldSimp

/-! Exact expectations on the slope and phase grids in D4. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Distinct
open Label JointLift Finset
open scoped Classical

variable {M B p r k : ℕ} [Fact M.Prime] [NeZero B] [NeZero p]

omit [Fact M.Prime] [NeZero B] [NeZero p] in
private theorem window_iff [NeZero M] (U : ZMod (B*M*p)) (j : ZMod M)
    [NeZero (B*M*p)] :
    inWindow (B*p*k) (U + ((B*p*j.val:ℕ) : ZMod (B*M*p))) ↔
      ∃ m : ℤ, -(((B*p:ℕ):ℤ)*k) ≤ (U.val:ℤ) + ((B*p:ℕ):ℤ)*j.val - ((B*p:ℕ):ℤ)*M*m ∧
       (U.val:ℤ) + ((B*p:ℕ):ℤ)*j.val - ((B*p:ℕ):ℤ)*M*m < ((B*p:ℕ):ℤ)*k := by
  have he : U + ((B*p*j.val:ℕ) : ZMod (B*M*p)) =
      (((U.val:ℤ) + ((B*p:ℕ):ℤ)*j.val : ℤ) : ZMod (B*M*p)) := by simp
  rw [he]
  simp only [inWindow, Cyclic.ticks, mem_Ico, ZMod.intCast_eq_intCast_iff_dvd_sub, Nat.cast_mul]
  constructor
  · rintro ⟨x, ⟨hl, hr⟩, m, hm⟩
    refine ⟨m, ?_⟩
    constructor <;> linarith
  · rintro ⟨m, hl, hr⟩
    exact ⟨_, ⟨hl,hr⟩, m, by ring⟩

/-- A site of radius B p k sees exactly 2k passes under an arbitrary
translation of the M-grid. -/
theorem marginal (hu : IsUnit (p : ZMod M)) (U : ZMod (B*M*p))
    (h : r = B*p*k) (hk : 0 < k) (hs : 2*k ≤ M) (a : ℝ) :
    ∑ v : ZMod M, localMass B M p r a (U + lift B p hu v) = M*a := by
  have hb := NeZero.pos B
  have hp := NeZero.pos p
  have hm := NeZero.pos M
  have hc : Function.Bijective (coordinate hu) := by
    apply (Fintype.bijective_iff_injective_and_card _).mpr
    refine ⟨fun x y he => ?_, rfl⟩
    rw [← mul_coordinate hu x, ← mul_coordinate hu y, he]
  let f := fun j : ZMod M => localMass B M p (B*p*k) a
    (U + ((B*p*j.val:ℕ) : ZMod (B*M*p)))
  subst r
  change ∑ v : ZMod M, f (coordinate hu v) = _
  rw [Fintype.sum_bijective _ hc _ f (fun _ => rfl)]
  simp only [f,localMass,window_iff]
  rw [← sum_filter, sum_const, nsmul_eq_mul, Phase.window_card
    (show 0 < ((B*p:ℕ):ℤ) by positivity) U.val k hs]
  push_cast
  field_simp

omit [NeZero B] [NeZero p] in
/-- First take the common linear slope on the displacement, then
use the invertible two-row map on (slope, phase). -/
theorem plane_sum {D : ZMod M × ZMod M} {i b x y : ZMod M}
    (hD : D ≠ 0) (hm : b*x-i*y ≠ 0) (f g : ZMod M → ℝ) :
    (∑ θ : ZMod M, ∑ V : ZMod M × ZMod M,
        f (i*Slope.dot D V + x*θ) * g (b*Slope.dot D V + y*θ)) =
      (∑ v, f v)*(∑ v, g v)*M := by
  have hd : Slope.det (i,x) (b,y) ≠ 0 := by
    change i*y-x*b ≠ 0
    rw [mul_comm x, sub_ne_zero]
    exact (sub_ne_zero.mp hm).symm
  have he (θ : ZMod M) := Slope.single hD (fun v => f (i*v+x*θ)*g (b*v+y*θ))
  simp_rw [he, ZMod.card]
  rw [← sum_mul, sum_comm, ← Slope.factor hd f g, Fintype.sum_prod_type]
  rfl

end NTL157.Distinct

#print axioms NTL157.Distinct.marginal
#print axioms NTL157.Distinct.plane_sum
