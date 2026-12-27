import NTL157.Label

/-!
# D2. The intercept after conditioning on a pivot hit

Use the pivot residual as intercept, so passing is an unshifted window.
A signed tick in that window determines the entire pivot projection.
The difference from the tick has zero fractional part and zero pivot
shift. All other label shifts remain independent and uniform.
-/

set_option autoImplicit false
noncomputable section

namespace NTL157.Fibre
open Finset JointLift
open scoped Classical

variable {ι : Type} (p : ι → ℕ) (i₀ : ι)

/-- Integer shifts for all labels other than the pivot label. -/
abbrev Free := (i : {i : ι // i ≠ i₀}) → ZMod (p i.val)

variable [DecidableEq ι]

/-- Filling in the single forced zero does not consume a random coordinate. -/
def extend (j : Free p i₀) (i : ι) : ZMod (p i) :=
  if h : i ≠ i₀ then j ⟨i,h⟩ else 0

@[simp] theorem extend_pivot (j : Free p i₀) : extend p i₀ j i₀ = 0 := by
  simp [extend]

theorem extend_other (j : Free p i₀) (i : ι) (h : i ≠ i₀) :
    extend p i₀ j i = j ⟨i,h⟩ := by
  simp [extend, h]

theorem extend_injective : Function.Injective (extend p i₀) := by
  intro j k h
  funext i
  simpa only [extend_other p i₀ _ i.val i.property] using congrFun h i.val

theorem extend_zero (j : (i : ι) → ZMod (p i)) (hj : j i₀ = 0) :
    extend p i₀ (fun i => j i.val) = j := by
  funext i
  by_cases h : i = i₀
  · subst i
    rw [extend_pivot, hj]
  · rw [extend_other p i₀ _ _ h]

variable [Fintype ι] (G : ℕ) (hp : ∀ i, (p i).Prime)
    (hinj : Function.Injective p)

/-- The signed tick must be added in the group. Using its representative
modulo G instead would lose a carry when it is negative or at least G. -/
def decode (s : ℤ) (j : Free p i₀) : ZMod (G * ∏ i, p i) :=
  s + joint G p hp hinj (0, extend p i₀ j)

/-- Each projected intercept is the same signed tick plus a whole shift. -/
theorem project_decode (s : ℤ) (j : Free p i₀) (i : ι) :
    Label.project G (label_dvd p i) (decode p i₀ G hp hinj s j) =
      (s : ZMod (G * p i)) + Label.whole G (extend p i₀ j i) := by
  unfold decode Label.project
  rw [map_add, map_intCast, project_joint]
  simp [combine, Label.whole]

theorem project_pivot (s : ℤ) (j : Free p i₀) :
    Label.project G (label_dvd p i₀) (decode p i₀ G hp hinj s j) =
      (s : ZMod (G * p i₀)) := by
  rw [project_decode, extend_pivot]
  simp [Label.whole]

variable [NeZero G] [NeZero (∏ i, p i)] (r : ℕ)

def passing : Finset (ZMod (G * ∏ i, p i)) :=
  univ.filter (Cyclic.hit (G * p i₀) r)

/-- Encode into the actual window in the common cyclic group. -/
def encode (x : ↥(Cyclic.ticks r) × Free p i₀) : ↥(passing p i₀ G r) :=
  ⟨decode p i₀ G hp hinj x.1.val x.2, by
    apply mem_filter.mpr
    refine ⟨mem_univ _, ?_⟩
    apply (Cyclic.hit_iff (Nat.mul_dvd_mul_left G (label_dvd p i₀)) r _).mpr
    exact ⟨x.1.val, x.1.property, (project_pivot p i₀ G hp hinj _ _).symm⟩⟩

/-- No two coordinates represent the same window element. This includes
the case in which the window covers the full pivot period. -/
theorem encode_injective (hr : 2*r ≤ G * p i₀) :
    Function.Injective (encode p i₀ G hp hinj r) := by
  rintro ⟨s,j⟩ ⟨t,k⟩ h
  have he : decode p i₀ G hp hinj s.val j = decode p i₀ G hp hinj t.val k :=
    congrArg Subtype.val h
  have ht := congrArg (Label.project G (label_dvd p i₀)) he
  rw [project_pivot, project_pivot] at ht
  have hst : s = t := Subtype.ext (Cyclic.ticks_inj hr s.property t.property ht)
  subst t
  unfold decode at he
  have hj := (joint_bijective G p hp hinj (NeZero.ne G)).injective (add_left_cancel he)
  exact Prod.ext rfl (extend_injective p i₀ (congrArg Prod.snd hj))

/-- Every window element is recovered by subtracting its signed tick
and applying the two unconditioned bijections to the difference. -/
theorem encode_surjective : Function.Surjective (encode p i₀ G hp hinj r) := by
  rintro ⟨U,hU⟩
  have hh := (mem_filter.mp hU).2
  obtain ⟨s,hs,he⟩ := (Cyclic.hit_iff
    (Nat.mul_dvd_mul_left G (label_dvd p i₀)) r U).mp hh
  obtain ⟨⟨u,j⟩,hj⟩ := (joint_bijective G p hp hinj (NeZero.ne G)).surjective (U - s)
  have hz := congrArg (ZMod.castHom (Nat.mul_dvd_mul_left G (label_dvd p i₀))
    (ZMod (G * p i₀))) hj
  rw [project_joint, map_sub, map_intCast, ← he, sub_self] at hz
  have hzero := (combine_bijective G (p i₀) (NeZero.ne G) (hp i₀).ne_zero).injective
    (show combine G (p i₀) (u,j i₀) = combine G (p i₀) (0,0) by rw [hz]; simp [combine])
  obtain ⟨hu,hj₀⟩ := Prod.mk.inj hzero
  subst u
  refine ⟨(⟨s,hs⟩,fun i => j i.val), Subtype.ext ?_⟩
  change decode p i₀ G hp hinj s (fun i => j i.val) = U
  rw [decode, extend_zero p i₀ j hj₀, hj, add_sub_cancel]

theorem encode_bijective (hr : 2*r ≤ G * p i₀) :
    Function.Bijective (encode p i₀ G hp hinj r) :=
  ⟨encode_injective p i₀ G hp hinj r hr, encode_surjective p i₀ G hp hinj r⟩

variable [∀ i, NeZero (p i)]

/-- All joint observables have this same product-sum representation. No
independence of predecessor tests sharing a label is assumed. -/
theorem sum_passing (hr : 2*r ≤ G * p i₀) {A : Type*} [AddCommMonoid A]
    (f : ZMod (G * ∏ i, p i) → A) :
    (∑ u ∈ passing p i₀ G r, f u) =
      ∑ s ∈ Cyclic.ticks r, ∑ j : Free p i₀, f (decode p i₀ G hp hinj s j) := by
  let g (u : ↥(passing p i₀ G r)) := f u.val
  calc
    _ = ∑ u, g u := (sum_attach (passing p i₀ G r) f).symm
    _ = ∑ x, g (encode p i₀ G hp hinj r x) :=
      (Fintype.sum_bijective _ (encode_bijective p i₀ G hp hinj r hr) _ _ (fun _ => rfl)).symm
    _ = _ := by
      rw [Fintype.sum_prod_type]
      exact sum_attach (Cyclic.ticks r)
        (fun s => ∑ j : Free p i₀, f (decode p i₀ G hp hinj s j))

include hp hinj in
theorem card_passing (hr : 2*r ≤ G * p i₀) :
    (passing p i₀ G r).card = 2*r * Fintype.card (Free p i₀) := by
  have h := sum_passing p i₀ G hp hinj r hr (fun _ => (1 : ℕ))
  simpa only [sum_const, card_univ, smul_eq_mul, mul_one, Cyclic.card_ticks] using h

section Site
open Label Plane

variable {B M : ℕ} {E : Type} [Fact M.Prime] [NeZero B]
  (a : Data B M (∏ k, p k) (p i₀) E)
  (hP : IsUnit ((∏ k, p k : ℕ) : ZMod M)) (θ : E → ZMod M)

/-- Conditional version of the raw predecessor formula in D2. The shift
at label i is shared across all predecessors with that label. -/
theorem raw_conditional (i : ι) (b : Data B M (∏ k, p k) (p i) E)
    (s : ℤ) (j : Free p i₀) (e : E) (V : ZMod M × ZMod M) :
    (site b hP θ).mass (lift B _ hP)
      (((site a hP θ).atPivot (lift B _ hP)).symm
        (decode p i₀ (B*M) hp hinj s j,e,V)) =
      localMass B M (p i) b.radius b.mass
        (relativeResidual B (divisor_unit hP (label_dvd p i)) a.c b.c
          (b.position - a.position) (s + whole (B*M) (extend p i₀ j i))
          (residues p (a.quad e) i) (residues p (b.quad e) i) (θ e) V) := by
  rw [raw_relative, project_decode]
  rfl

/-- Weighting by the pivot mass gives its deterministic mass times the
uniform product average over signed ticks, free shifts and untouched data.
The observable sees the original draw, including the original intercept. -/
theorem conditional_average [Fintype E] [Nonempty E]
    (f : Draw (B*M*(∏ k, p k)) E (ZMod M) → ℝ) :
    (∑ o, Intercept.uniform o * (site a hP θ).mass (lift B _ hP) o * f o) =
      a.mass / (2 * (a.radius : ℝ) * Fintype.card (Free p i₀) *
        Fintype.card (E × ZMod M × ZMod M)) *
      ∑ s ∈ Cyclic.ticks a.radius, ∑ j : Free p i₀, ∑ z : E × ZMod M × ZMod M,
        f (((site a hP θ).atPivot (lift B _ hP)).symm
          (decode p i₀ (B*M) hp hinj s j,z)) := by
  let S := site a hP θ
  let U := ZMod (B*M*(∏ k, p k))
  let R := E × ZMod M × ZMod M
  let g := fun x => f ((S.atPivot (lift B _ hP)).symm x)
  have h := Intercept.reweight S.window (S.shift (lift B _ hP)) S.b S.gain g
  change (∑ o, Intercept.uniform o * S.mass (lift B _ hP) o *
    g (S.atPivot (lift B _ hP) o)) = _ at h
  have hg : ∀ o, g (S.atPivot (lift B _ hP) o) = f o :=
    fun o => congrArg f ((S.atPivot (lift B _ hP)).symm_apply_apply o)
  simp only [hg] at h
  have hw : S.window = passing p i₀ (B*M) a.radius := rfl
  have hc : (S.window.card : ℝ) = 2 * (a.radius : ℝ) * Fintype.card (Free p i₀) := by
    rw [hw, card_passing p i₀ (B*M) hp hinj a.radius a.fits]
    push_cast
    rfl
  have hu : 0 < (Fintype.card U : ℝ) := by exact_mod_cast Fintype.card_pos
  have hr : 0 < (Fintype.card R : ℝ) := by exact_mod_cast Fintype.card_pos
  have hwpos : (S.window.card : ℝ) ≠ 0 := by
    intro h0
    apply hu.ne'
    rw [show (Fintype.card U : ℝ) = _ from S.window_gain.symm, h0, zero_mul]
  have hfactor :
      1 / ((Fintype.card U : ℝ) * Fintype.card R) * (S.b * S.gain) =
        S.b / ((S.window.card : ℝ) * Fintype.card R) := by
    field_simp
    rw [show (Fintype.card U : ℝ) = _ from S.window_gain.symm]
    ring
  rw [hc] at hfactor
  rw [hfactor, hw, sum_passing p i₀ (B*M) hp hinj a.radius a.fits] at h
  exact h

end Site
end NTL157.Fibre

#print axioms NTL157.Fibre.project_decode
#print axioms NTL157.Fibre.project_pivot
#print axioms NTL157.Fibre.encode_bijective
#print axioms NTL157.Fibre.sum_passing
#print axioms NTL157.Fibre.card_passing
#print axioms NTL157.Fibre.raw_conditional
#print axioms NTL157.Fibre.conditional_average
