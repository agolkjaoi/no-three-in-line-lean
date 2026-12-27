import NTL157.DistinctSite
import NTL157.PartnerBundle

/-! D4 distinct-label mean on the original sample space. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Distinct
open Label JointLift Finset
open scoped Classical

variable {M B P p q p₀ : ℕ} [Fact M.Prime] [NeZero B] [NeZero p] [NeZero q]
    [NeZero P] {E F : Type}
    (s : Data B M P p₀ E) (x : Data B M P p E) (y : Data B M P q E)
    (hP : IsUnit (P : ZMod M)) (θ : E → ZMod M)
    (u : ZMod (B*M*P))

/-- The product at one phase and slope, conditional on the pivot. -/
def raw (e : E) (V : ZMod M × ZMod M) :=
  (site x hP θ).mass (lift B P hP)
    (((site s hP θ).atPivot (lift B P hP)).symm (u,e,V)) *
  (site y hP θ).mass (lift B P hP)
    (((site s hP θ).atPivot (lift B P hP)).symm (u,e,V))

omit [NeZero p] [NeZero q] in
/-- Averaging over the full slope plane agrees with the line contribution
inside Plan.originalMean. The primitive line need not be the displacement
used in the determinant calculation. -/
theorem raw_along {D : ZMod M × ZMod M} {i b : ZMod M}
    (hD : D ≠ 0) (hd : x.position-s.position = (i*D.1,i*D.2))
    (he : y.position-s.position = (b*D.1,b*D.2)) (e : E) :
    (∑ V, raw s x y hP θ u e V)/(M:ℝ)^2 =
      Slope.avg (fun v =>
        (site s hP θ).along (lift B P hP) (site x hP θ) u e i v *
        (site s hP θ).along (lift B P hP) (site y hP θ) u e b v) := by
  let f := fun v =>
    (site s hP θ).along (lift B P hP) (site x hP θ) u e i v *
    (site s hP θ).along (lift B P hP) (site y hP θ) u e b v
  have hv (V : ZMod M × ZMod M) : raw s x y hP θ u e V = f (Slope.dot D V) := by
    unfold raw f
    rw [(site s hP θ).mass_along (lift B P hP) (site x hP θ) (d := D) (k := i) hd,
        (site s hP θ).mass_along (lift B P hP) (site y hP θ) (d := D) (k := b) he]
  change _ = Slope.avg f
  simp_rw [hv]
  rw [Slope.single hD f,Slope.avg,ZMod.card]
  have hm : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  field_simp

variable [Fintype E] [Fintype F] (a : E ≃ ZMod M × F)

structure Regular : Prop where
  first : B*p ∣ x.radius
  second : B*q ∣ y.radius
  phase : ∀ e, θ e = (a e).1
  left : ∀ t j, delta s x (a.symm (j,t)) = delta s x (a.symm (0,t))
  right : ∀ t j, delta s y (a.symm (j,t)) = delta s y (a.symm (0,t))
  det : ∃ (D : ZMod M × ZMod M) (i b : ZMod M), D ≠ 0 ∧
    x.position-s.position = (i*D.1,i*D.2) ∧ y.position-s.position = (b*D.1,b*D.2) ∧
    b*((s.c:ZMod M)-x.c)-i*((s.c:ZMod M)-y.c) ≠ 0

/-- The exact product identity at every intercept. -/
theorem raw_sum (h : Regular s x y θ a) :
    (∑ e : E, (∑ V, raw s x y hP θ u e V)/(M:ℝ)^2) =
    Fintype.card E * (x.mass*y.mass) := by
  obtain ⟨D,i,b,hD,hd,he,hm⟩ := h.det
  have hf (t : F) :
      (∑ j, ∑ V, raw s x y hP θ u (a.symm (j,t)) V) = (M:ℝ)^3*(x.mass*y.mass) :=
    fixed_sum s x y hP θ u hD hd he hm h.first h.second (fun j => a.symm (j,t))
      (fun j => by rw [h.phase,Equiv.apply_symm_apply]) (h.left t) (h.right t)
  have hp : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  rw [Fintype.sum_equiv a _ (fun pair => (∑ V, raw s x y hP θ u (a.symm pair) V)/(M:ℝ)^2)
    (fun e => by rw [Equiv.symm_apply_apply]), Fintype.sum_prod_type, sum_comm]
  simp only [div_eq_mul_inv,← sum_mul,hf,sum_const,nsmul_eq_mul,card_univ,
    Fintype.card_congr a,Fintype.card_prod,ZMod.card,Nat.cast_mul]
  field_simp

/-- The conditional average, normalized over the pivot window and external draw. -/
theorem raw_mean [Nonempty E] (h : Regular s x y θ a) :
    Partner.avg (site s hP θ) (fun w e => (∑ V, raw s x y hP θ w e V)/(M:ℝ)^2) =
      x.mass*y.mass := by
  have hw : 0 < ((site s hP θ).window.card:ℝ) := by
    apply lt_of_le_of_ne (Nat.cast_nonneg _)
    intro he
    have hh := (site s hP θ).window_gain
    rw [← he,zero_mul] at hh
    exact (Nat.cast_pos.mpr (Fintype.card_pos (α := ZMod (B*M*P))) : (0:ℝ) < _).ne hh
  have he : 0 < (Fintype.card E:ℝ) := Nat.cast_pos.mpr Fintype.card_pos
  unfold Partner.avg
  simp_rw [raw_sum s x y hP θ _ a h]
  rw [sum_const,nsmul_eq_mul]
  field_simp

end NTL157.Distinct

#print axioms NTL157.Distinct.raw_mean

#print axioms NTL157.Distinct.raw_along
#print axioms NTL157.Distinct.raw_sum
