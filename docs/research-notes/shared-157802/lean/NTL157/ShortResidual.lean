import NTL157.Label
import NTL157.ShiftLaw
import NTL157.ShortDelete

/-!
# D4 support directly from the two original site masses

Projecting the common intercept to the period 2001 M removes all quadratic
terms. The same signed pivot representative works simultaneously for both
predecessors, even if the label primes differ.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Short

open NTL157.Label NTL157.JointLift Finset
variable {M P p q : ℕ} {E : Type}

private theorem projected {G P p : ℕ} [NeZero (G*P)] {x : ZMod (G*P)} {t : ℤ}
    (h : ((G*p : ℕ) : ℤ) ∣ (x.val:ℤ)-t) :
    (t : ZMod G) = ZMod.castHom (dvd_mul_right G P) (ZMod G) x := by
  rw [← Cyclic.projected_val, ZMod.intCast_eq_intCast_iff_dvd_sub]
  exact dvd_trans (by rw [Nat.cast_mul]; exact dvd_mul_right _ _) h

variable [Fact M.Prime] [NeZero P]

omit [NeZero P] in
private theorem base_lift (hP : IsUnit (P : ZMod M)) {t : ℤ} {v : ZMod M}
    (ht : (t : ZMod M) = v) :
    ZMod.castHom (dvd_mul_right (2001*M) P) (ZMod (2001*M)) (lift 2001 P hP v) =
      2001 * (t : ZMod (2001*M)) := by
  rw [project_base]
  have hd : (M:ℤ) ∣ t-(v.val:ℤ) := by
    rw [← ZMod.intCast_eq_intCast_iff_dvd_sub, Int.cast_natCast, ZMod.natCast_zmod_val]
    exact ht.symm
  rw [← Int.cast_natCast]
  rw [← show ((2001*t : ℤ) : ZMod (2001*M)) = 2001*(t : ZMod (2001*M)) by push_cast; rfl,
    ZMod.intCast_eq_intCast_iff_dvd_sub]
  push_cast
  rw [← mul_sub]
  exact mul_dvd_mul_left _ hd

theorem predecessor_tick (s : Data 2001 M P p E) (x : Data 2001 M P q E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window)
    (e : E) (L D : ZMod M × ZMod M) (i : ℤ)
    (hd : x.position - s.position = (i*D.1, i*D.2))
    (h : (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) ≠ 0) :
    ∃ v : ℤ, |v| ≤ x.radius ∧ (v : ZMod (2001*M)) =
      ((site s hP θ).signed u : ZMod (2001*M)) + M*((s.c : ZMod (2001*M))^2-x.c^2)
        + 2001*(i*(Slope.dot D L).val + ((s.c : ZMod (2001*M))-x.c)*(θ e).val) := by
  rw [Plane.Site.raw_formula, Plane.Site.relative] at h
  split at h
  case isFalse => exact (h rfl).elim
  case isTrue hp =>
    obtain ⟨v,hl,hr,hv⟩ := hp
    refine ⟨v,abs_le.mpr ⟨hl,hr.le⟩,?_⟩
    have h1 := projected (G := 2001*M) (P := P) (p := q) hv
    have h2 := projected (G := 2001*M) (P := P) (p := p)
      ((site s hP θ).signed_spec hu).2
    have h3 : Slope.dot (x.position - s.position) L = (i : ZMod M) * Slope.dot D L := by
      rw [hd]
      unfold Slope.dot
      dsimp
      ring
    have h4 (c : ℕ) : (((-(c:ℤ)*(θ e).val : ℤ) : ZMod M)) = -(c*(θ e)) := by
      simp
    have h5 : (((i * (Slope.dot D L).val : ℤ) : ZMod M)) = i * Slope.dot D L := by simp
    rw [h1]
    simp only [site, whole, map_add, map_sub, map_natCast, h3,
      base_lift hP (h4 x.c), base_lift hP (h4 s.c), base_lift hP h5, ← h2]
    push_cast
    have h0 : (2001 : ZMod (2001*M))*M = 0 := by
      simpa only [Nat.cast_mul, Nat.cast_ofNat] using ZMod.natCast_self (2001*M)
    rw [h0]
    ring

/-- Necessary condition for the physical pair at displacements iD, bD.
No size cutoff, coprimality, or anisotropy is needed for this implication. -/
theorem Triple.mass_support {r : ℕ} (d : Triple) (s : Data 2001 M P p E)
    (x : Data 2001 M P q E) (y : Data 2001 M P r E)
    (hc : d.c = s.c) (hx : d.x = x.c) (hy : d.y = y.c)
    (hr : x.radius ≤ d.W) (hr' : y.radius ≤ d.W)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window)
    (e : E) (L D : ZMod M × ZMod M) (b i : ℤ)
    (hb : 0 < b) (hi : |i| ≤ b)
    (hd : x.position - s.position = (i*D.1, i*D.2))
    (hd' : y.position - s.position = (b*D.1, b*D.2))
    (h : (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) *
      (site y hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) ≠ 0) :
    ∃ t : ℤ, |d.phase b i ((site s hP θ).signed u) (θ e) - 2001*M*t| ≤ 2*b*d.W := by
  obtain ⟨v,hv,hv'⟩ := predecessor_tick s x hP θ hu e L D i hd (left_ne_zero_of_mul h)
  obtain ⟨w,hw,hw'⟩ := predecessor_tick s y hP θ hu e L D b hd' (right_ne_zero_of_mul h)
  have eq : ((d.phase b i ((site s hP θ).signed u) (θ e) : ℤ) : ZMod (2001*M)) =
      ((b*v-i*w : ℤ) : ZMod (2001*M)) := by
    rw [phase, freq, offset, hc, hx, hy]
    push_cast
    rw [hv',hw']
    ring
  obtain ⟨t, ht⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp eq.symm
  push_cast at ht
  refine ⟨t, ?_⟩
  rw [show d.phase b i ((site s hP θ).signed u) (θ e) - 2001*M*t = b*v-i*w by omega]
  refine (abs_sub _ _).trans ?_
  rw [abs_mul, abs_mul, abs_of_pos hb]
  have h₁ := mul_le_mul_of_nonneg_left (hv.trans (Int.ofNat_le.mpr hr)) hb.le
  have h₂ := mul_le_mul hi (hw.trans (Int.ofNat_le.mpr hr')) (abs_nonneg _) hb.le
  linarith only [h₁,h₂]

section Deletion
variable {r : ℕ} (d : Triple) (s : Data 2001 M P p E)
    (x : Data 2001 M P q E) (y : Data 2001 M P r E)
    (hc : d.c = s.c) (hx : d.x = x.c) (hy : d.y = y.c)
    (hr : x.radius ≤ d.W) (hr' : y.radius ≤ d.W)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    {u : ZMod (2001*M*P)} (hu : u ∈ (site s hP θ).window)
    (e : E) (L D : ZMod M × ZMod M) (b i : ℤ)
    (hd : x.position - s.position = (i*D.1, i*D.2))
    (hd' : y.position - s.position = (b*D.1, b*D.2))

include hc hx hy hr hr' hu hd hd'

/-- Distinct-label resonance excludes the raw product even beyond the
short cutoff and without any exception concerning the label primes. -/
theorem Triple.resonant_mass_zero
    (h₀ : 1 ≤ d.c ∧ d.c ≤ 9) (h₁ : 1 ≤ d.x ∧ d.x ≤ 9) (h₂ : 1 ≤ d.y ∧ d.y ≤ 9)
    (hxy : d.x ≠ d.y) (hb : 0 < b) (hi : i ≠ 0) (hib : |i| ≤ b)
    (hg : IsCoprime b i) (hm : d.freq b i = 0) (hM : 18*(d.W+s.radius) < M) :
    (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) *
      (site y hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) = 0 := by
  by_contra h
  obtain ⟨t,ht⟩ := d.mass_support s x y hc hx hy hr hr' hP θ hu e L D b i hb hib hd hd' h
  have hz : |(site s hP θ).signed u| ≤ s.radius := by
    obtain ⟨hl,hu'⟩ := mem_Ico.mp ((site s hP θ).signed_spec hu).1
    exact abs_le.mpr ⟨hl,hu'.le⟩
  rw [Triple.phase,hm,mul_zero,zero_mul,add_zero] at ht
  exact resonance h₀ h₁ h₂ hxy hb hi hib hg hm hz hM ht

/-- Apply a clear sample to the raw product. Either predecessor may
have the pivot label but not both. -/
theorem Triple.clear_mass_zero (hp : Primitive d.J b i)
    (ho : ¬(d.x = d.y ∧ d.c = d.x))
    (hclear : d.Clear ((site s hP θ).signed u) (θ e)) :
    (site x hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) *
      (site y hP θ).mass (lift 2001 P hP)
      (((site s hP θ).atPivot (lift 2001 P hP)).symm (u,e,L)) = 0 := by
  by_contra h
  obtain ⟨t,ht⟩ := d.mass_support s x y hc hx hy hr hr' hP θ hu e L D b i
    hp.pos hp.bound hd hd' h
  apply hclear b i 1 0 t ⟨hp, fun hxy hcx => (ho ⟨hxy,hcx⟩).elim⟩
  simpa only [Triple.lifted,mul_zero,add_zero,one_mul,Nat.cast_mul,Nat.cast_ofNat] using ht

end Deletion

end NTL157.Short

#print axioms NTL157.Short.predecessor_tick
#print axioms NTL157.Short.Triple.mass_support
#print axioms NTL157.Short.Triple.resonant_mass_zero
#print axioms NTL157.Short.Triple.clear_mass_zero
