import NTL157.ShortCommonTick

/-!
# D4. All three labels agree

The quadratic term survives projection to period Gp. A nonzero product
would force support at the corresponding nonzero lift. This rules out the
actual product on a clear sample, before any mesh or residue averaging.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Short.Triple

open NTL157.Label NTL157.JointLift

variable {M P p : ℕ} {E : Type} [Fact M.Prime] [NeZero P] [Fact p.Prime]
    (d : Triple) (s x y : Data 2001 M P p E)
    (hc : d.c = s.c) (hx : d.x = x.c) (hy : d.y = y.c)
    (hr : x.radius ≤ d.W) (hr' : y.radius ≤ d.W)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window)
    (e : E) (L D : ZMod M × ZMod M) (b i : ℤ)
    (hd : x.position - s.position = (i*D.1, i*D.2))
    (hd' : y.position - s.position = (b*D.1, b*D.2))
    (ho : d.x = d.y ∧ d.c = d.x)

include hc hx hy hr hr' hu hd hd' ho

/-- For every pair of aligned sites, with no short cutoff or arithmetic
exceptions, a nonzero product forces this support condition. -/
theorem common_support (hb : 0 < b) (hi : |i| ≤ b)
    (h : (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) *
      (site y hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) ≠ 0) :
    ∃ t : ℤ, |d.lifted b i ((site s hP θ).signed u) (θ e) (quadDiff s x y e b i)
      - ((p*(2001*M):ℕ):ℤ)*t| ≤ 2*b*d.W := by
  obtain ⟨v,hv,hv'⟩ := common_tick s x (by omega) hP θ hu e L D i hd (left_ne_zero_of_mul h)
  obtain ⟨w,hw,hw'⟩ := common_tick s y (by omega) hP θ hu e L D b hd' (right_ne_zero_of_mul h)
  have eq : ((d.lifted b i ((site s hP θ).signed u) (θ e) (quadDiff s x y e b i) : ℤ) :
      ZMod (2001*M*p)) = ((b*v-i*w : ℤ) : ZMod (2001*M*p)) := by
    simp only [lifted, phase, freq, offset, ho.2, ho.1, quadDiff]
    push_cast
    rw [hv',hw']
    push_cast
    ring
  obtain ⟨t, ht⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp eq.symm
  refine ⟨t, ?_⟩
  rw [Nat.mul_comm p, show d.lifted b i ((site s hP θ).signed u) (θ e) (quadDiff s x y e b i)
    - ((2001*M*p:ℕ):ℤ)*t = b*v-i*w by omega]
  refine (abs_sub _ _).trans ?_
  rw [abs_mul, abs_mul, abs_of_pos hb]
  have h₁ := mul_le_mul_of_nonneg_left (hv.trans (Int.ofNat_le.mpr hr)) hb.le
  have h₂ := mul_le_mul hi (hw.trans (Int.ofNat_le.mpr hr')) (abs_nonneg _) hb.le
  linarith only [h₁,h₂]

variable (hp : Primitive d.J b i)
    (hclear : d.Clear ((site s hP θ).signed u) (θ e))
include hp hclear

/-- Only the combined quadratic difference modulo p matters. -/
theorem common_mass_zero (hQ : ¬ (p:ℤ) ∣ quadDiff s x y e b i) :
    (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) *
      (site y hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) = 0 := by
  by_contra h
  obtain ⟨t,ht⟩ := d.common_support s x y hc hx hy hr hr' hP θ hu e L D b i hd hd' ho
    hp.pos hp.bound h
  exact hclear b i p _ t ⟨hp,fun _ _ => hQ⟩ ht

/-- In the anisotropic draw the only extra checks are that W is nonzero
modulo p and that none of i,b,b-i is divisible by p. -/
theorem anisotropic_mass_zero {f : Excess.Form (ZMod p)} {Z W : ZMod p × ZMod p}
    (hline : OnLine s x y e b i f Z W) (hf : f ∈ Anisotropic.forms (ZMod p))
    (hW : W ≠ 0) (hcoeff : ¬ (p:ℤ) ∣ i*b*(b-i)) :
    (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) *
      (site y hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) = 0 :=
  d.common_mass_zero s x y hc hx hy hr hr' hP θ hu e L D b i hd hd' ho hp hclear
    (hline.nonzero hf hW hcoeff)

end NTL157.Short.Triple

#print axioms NTL157.Short.Triple.common_support
#print axioms NTL157.Short.Triple.common_mass_zero
#print axioms NTL157.Short.Triple.anisotropic_mass_zero
