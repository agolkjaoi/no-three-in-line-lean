import NTL157.MeshLiftTick
import NTL157.PartnerKernel

/-! D4. For two sites using one predecessor prime, the integer shift
is shared by their whole displacement group. Only the quadratic
evaluation on the displacement remains inside the lifted kernel. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mesh
open Label JointLift Finset
open scoped Classical

private theorem whole_step {p : ℕ} (G : ℕ) (F : ℤ) {Q T : ℤ}
    (h : (Q:ZMod p) = (T:ZMod p)) :
    ((F+Q*G:ℤ):ZMod (G*p)) = ((F+T*G:ℤ):ZMod (G*p)) := by
  rw [ZMod.intCast_eq_intCast_iff_dvd_sub] at h ⊢
  rw [Nat.cast_mul,show F+T*G-(F+Q*G) = G*(T-Q) by ring]
  exact mul_dvd_mul_left _ h

private theorem share {G p : ℕ} {X U F T : ℤ} (hG : 0 < G)
    (hx : (X:ZMod (G*p)) = ((F+T*G:ℤ):ZMod (G*p)))
    (hu : (X:ZMod G) = (U:ZMod G)) :
    F = U + G*((F-U)/G) := by
  have h := congrArg (ZMod.castHom (dvd_mul_right G p) (ZMod G)) hx
  rw [map_intCast,map_intCast,Int.cast_add,Int.cast_mul,Int.cast_natCast,
    ZMod.natCast_self,mul_zero,add_zero] at h
  obtain ⟨k,hk⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp (hu.symm.trans h)
  rw [hk,Int.mul_ediv_cancel_left _ (by positivity : (G:ℤ) ≠ 0)]
  omega

variable {M P p p₀ : ℕ} [Fact M.Prime] [NeZero P] [Fact p.Prime] {E : Type}
    (d : Short.Triple) (s : Data 2001 M P p₀ E) (x y : Data 2001 M P p E)
    (hc : d.c = s.c) (hx : d.x = x.c) (hy : d.y = y.c)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window) (e : E) (b i : ℤ)
    {f : Excess.Form (ZMod p)} {Z W : ZMod p × ZMod p}
    (h₀ : ZMod.castHom x.divides (ZMod p) (s.quad e) = Excess.eval f Z)
    (h₁ : ZMod.castHom x.divides (ZMod p) (x.quad e) = Excess.eval f (Short.point Z W i))
    (h₂ : ZMod.castHom y.divides (ZMod p) (y.quad e) = Excess.eval f (Short.point Z W b))

include hc hx hy h₀ h₁ h₂

/-- The pivot is evaluated at the same prime as the two predecessors,
irrespective of the prime used by its own test. -/
theorem lift_pair (u : ZMod (2001*M*P)) :
    ((b*offset s x hP θ u e - i*offset s y hP θ u e:ℤ):ZMod (2001*M*p)) =
    ((fixedPair p d b i u.val (θ e) + (i*b*(b-i)*(Excess.eval f W).val)*(2001*M:ℕ)
      : ℤ):ZMod (2001*M*p)) := by
  let Q := i*qdiff y.divides (y.quad e) (s.quad e) - b*qdiff x.divides (x.quad e) (s.quad e)
  have hQ : (Q:ZMod p) = ((i*b*(b-i)*(Excess.eval f W).val:ℤ):ZMod p) := by
    unfold Q
    rw [Int.cast_sub,Int.cast_mul,Int.cast_mul,qdiff_mod,qdiff_mod,h₁,h₂,h₀]
    push_cast
    simp only [ZMod.natCast_zmod_val]
    exact Short.line_difference f Z W b i
  rw [← whole_step (2001*M) _ hQ,Int.cast_sub,Int.cast_mul,Int.cast_mul,
    offset_full s x hP θ u e,offset_full s y hP θ u e]
  unfold Q fixedPair
  rw [hc,hx,hy]
  push_cast
  ring

omit h₀ h₁ h₂
include hu

/-- The shift of the common phase uses only the labels, the two
indices, the intercept and its signed tick, and the external phase.
This identity has no short-index restriction. -/
theorem kernel_lift (R S : ℕ)
    (A : ZMod.castHom x.divides (ZMod p) (s.quad e) = Excess.eval f Z)
    (B : ZMod.castHom x.divides (ZMod p) (x.quad e) = Excess.eval f (Short.point Z W i))
    (C : ZMod.castHom y.divides (ZMod p) (y.quad e) = Excess.eval f (Short.point Z W b)) :
    Kernel.D (2001*M*p) R S (b*offset s x hP θ u e - i*offset s y hP θ u e) =
    Partner.liftKernel (2001*M) R S
      (d.phase b i ((site s hP θ).signed u) (θ e) +
        ((2001*M:ℕ):ℤ)*carry p d b i u.val ((site s hP θ).signed u) (θ e))
      (i*b*(b-i)) (Excess.eval f W) := by
  have h := lift_pair d s x y hc hx hy hP θ e b i A B C u
  have hF := share (NeZero.pos (2001*M)) h (offset_pair d s x y hc hx hy hP θ hu e b i)
  unfold Partner.liftKernel carry
  rw [← hF,Nat.mul_comm p]
  exact Kernel.periodic ((ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp h.symm) R S

end NTL157.Mesh

#print axioms NTL157.Mesh.lift_pair
#print axioms NTL157.Mesh.kernel_lift
