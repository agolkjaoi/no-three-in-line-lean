import NTL157.Normal
import NTL157.TickTest
import NTL157.Label

/-!
# The D3 tube from same-role pivot tests

All displacements use one and the same pivot tick. The slope coordinate
is rescaled once for a fixed primitive triple. The linear part of the
quadratic becomes a common translation of the slope grid, independent
of the slope draw. Signed lifts avoid any choice of fundamental interval
for this translated grid.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open JointLift

variable {p M B k : ℕ} {r : Vec} {σ : ZMod p} {α u t : ℝ}

/-- Signed integer representatives may differ across the coordinates.
Subtracting the common pivot residual costs at most one more radius. -/
theorem from_pass_int (hp : 0 < p) (hα : |α| ≤ t) (q : Vec)
    (hq : ∀ i, (q i : ZMod p) = σ * (r i : ZMod p)^2)
    (hit : ∀ i, ∃ m : ℤ, |α + u * r i - (q i : ℝ) / p - m| ≤ t) :
    ∃ s : Vec, Tube p r s σ u (2*(p : ℝ)*t) := by
  choose m hm using hit
  refine ⟨fun i => q i + p * m i, ?_, ?_⟩
  · intro i
    have h := (abs_sub (α + u * r i - (q i : ℝ) / p - m i) α).trans (add_le_add (hm i) hα)
    have h' : (p : ℝ)*u*r i - ((q i + p*m i : ℤ) : ℝ) =
        p*((α + u * r i - (q i : ℝ) / p - m i) - α) := by
      push_cast
      field_simp
      ring
    rw [h', abs_mul, abs_of_pos (by positivity : (0:ℝ) < p)]
    exact (mul_le_mul_of_nonneg_left h (Nat.cast_nonneg p)).trans_eq (by ring)
  · intro i
    simp [hq i]

/-- The normalized version with the standard representative modulo p.
The translation may depend on the form. -/
theorem from_pass (hp : 0 < p) (hα : |α| ≤ t) (v : ZMod M) (shift : ℝ)
    (hit : ∀ i, ∃ m : ℤ,
      |α + ((v.val:ℝ)/M + shift)*r i - ((σ*(r i:ZMod p)^2).val:ℝ)/p - m| ≤ t) :
    ∃ s : Vec, Tube p r s σ ((v.val:ℝ)/M + shift) (2*(p : ℝ)*t) := by
  letI : NeZero p := ⟨hp.ne'⟩
  apply from_pass_int hp hα (fun i => (σ*(r i:ZMod p)^2).val)
  · intro i
    simp
  · simpa only [Int.cast_natCast] using hit

variable [NeZero M]

/-- Normalize a signed intercept tick rather than its residue representative.
The period carry is absorbed in the integer witness for the half-open hit. -/
theorem signed_hit (hB : 0 < B) (hp : 0 < p) (hu : IsUnit (p:ZMod M))
    (x a : ℤ) (v : ZMod M)
    (hit : Cyclic.hit (B*M*p) (B*p*k)
      ((x : ZMod (B*M*p)) + lift B p hu ((a:ZMod M)*v))) :
    Covariance.hit a ((x:ℝ)/((B:ℝ)*M*p)) ((k:ℝ)/M) (coordinate hu v) := by
  have hM := NeZero.pos M
  letI : NeZero (B*M*p) := ⟨by positivity⟩
  let U := (x : ZMod (B*M*p))
  obtain ⟨m,h₁,h₂⟩ := (TickTest.hit_iff hB hp hu k U a v).mp hit
  have hU : ((U.val : ℤ) : ZMod (B*M*p)) = (x : ZMod (B*M*p)) := by
    rw [Int.cast_natCast, ZMod.natCast_zmod_val]
  obtain ⟨z,hz⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub _ _ _).mp hU
  have hz' : (x:ℝ) - U.val = (B:ℝ)*M*p*z := by exact_mod_cast hz
  have he : (x:ℝ)/((B:ℝ)*M*p) = (U.val:ℝ)/((B:ℝ)*M*p) + z := by
    field_simp
    linarith only [hz']
  refine ⟨m+z, ?_⟩
  rw [he, Int.cast_add]
  constructor <;> linarith only [h₁, h₂]

omit [NeZero M] in
/-- The pivot hit supplies a signed tick with exactly the same radius. -/
theorem pivot_bound (hB : 0 < B) (hM : 0 < M) (hp : 0 < p) {x : ℤ}
    (hx : x ∈ Cyclic.ticks (B*p*k)) :
    |(x:ℝ)/((B:ℝ)*M*p)| ≤ (k:ℝ)/M := by
  rw [Cyclic.ticks, Finset.mem_Ico] at hx
  have hx' : |(x:ℝ)| ≤ (B:ℝ)*p*k := by
    exact_mod_cast abs_le.mpr (And.intro hx.1 hx.2.le)
  rw [abs_div, abs_of_pos (by positivity : (0:ℝ) < (B:ℝ)*M*p)]
  apply (div_le_div_of_nonneg_right hx' (by positivity)).trans_eq
  field_simp

/-- Absorb the linear coefficient L into the translation while retaining
the original integer difference q of the two quadratic evaluations. -/
theorem normalized_hit (hB : 0 < B) (hp : 0 < p) (hu : IsUnit (p:ZMod M))
    (x a q L : ℤ) (v : ZMod M)
    (hit : Cyclic.hit (B*M*p) (B*p*k)
      (((x - (B:ℤ)*M*q : ℤ) : ZMod (B*M*p)) + lift B p hu ((a:ZMod M)*v))) :
    ∃ m : ℤ, |(x:ℝ)/((B:ℝ)*M*p) +
      ((coordinate hu v).val/(M:ℝ) + -(L:ℝ)/p)*a -
      ((q-L*a:ℤ):ℝ)/p - m| ≤ (k:ℝ)/M := by
  have hM := NeZero.pos M
  obtain ⟨m,hl,hr⟩ := signed_hit hB hp hu _ a v hit
  refine ⟨m, ?_⟩
  have he : (x:ℝ)/((B:ℝ)*M*p) + ((coordinate hu v).val/(M:ℝ) + -(L:ℝ)/p)*a -
      ((q-L*a:ℤ):ℝ)/p =
      a*((coordinate hu v).val:ℝ)/M + ((x-(B:ℤ)*M*q:ℤ):ℝ)/((B:ℝ)*M*p) := by
    push_cast
    field_simp
    ring
  rw [he]
  exact abs_le.mpr ⟨hl,hr.le⟩

/-- Three cyclic tests with a common signed pivot tick. Their quadratic
differences need satisfy the polynomial identities only modulo p. -/
theorem from_cyclic (hB : 0 < B) (hp : 0 < p) (hu : IsUnit (p:ZMod M))
    {x : ℤ} (hx : x ∈ Cyclic.ticks (B*p*k))
    (q : Vec) (L : ℤ) (v : ZMod M)
    (hq : ∀ i, (q i : ZMod p) = (L:ZMod p)*r i + σ*(r i:ZMod p)^2)
    (hit : ∀ i, Cyclic.hit (B*M*p) (B*p*k)
      (((x - (B:ℤ)*M*q i : ℤ) : ZMod (B*M*p)) + lift B p hu ((r i:ZMod M)*v))) :
    ∃ s : Vec, Tube p r s σ (((coordinate hu v).val:ℝ)/M + -(L:ℝ)/p)
      (2*(p:ℝ)*((k:ℝ)/M)) := by
  apply from_pass_int hp (pivot_bound hB (NeZero.pos M) hp hx) (fun i => q i - L*r i)
  · intro i
    rw [Int.cast_sub, Int.cast_mul, hq, add_sub_cancel_left]
  · exact fun i => normalized_hit hB hp hu _ _ _ _ v (hit i)

section SameRole
variable [Fact M.Prime]

/-- In a same-role predecessor test the phase terms cancel. The integer
g rescales the slope before reindexing. Both signs of r i are allowed. -/
theorem from_relative (hB : 0 < B) (hp : 0 < p) (hu : IsUnit (p:ZMod M))
    {x : ℤ} (hx : x ∈ Cyclic.ticks (B*p*k))
    (g c : ℕ) (D V : ZMod M × ZMod M) (θ : ZMod M)
    (Q₀ : ZMod p) (Q : Ix → ZMod p) (L : ℤ)
    (hq : ∀ i, Q i - Q₀ = (L:ZMod p)*r i + σ*(r i:ZMod p)^2)
    (hit : ∀ i, Label.inWindow (B*p*k)
      (Label.relativeResidual B hu c c
        ((g:ZMod M)*r i*D.1, (g:ZMod M)*r i*D.2)
        x Q₀ (Q i) θ V)) :
    ∃ s : Vec, Tube p r s σ
      (((coordinate hu ((g:ZMod M)*Slope.dot D V)).val:ℝ)/M + -(L:ℝ)/p)
      (2*(p:ℝ)*((k:ℝ)/M)) := by
  letI : NeZero p := ⟨hp.ne'⟩
  letI : NeZero B := ⟨hB.ne'⟩
  apply from_cyclic hB hp hu hx (fun i => ((Q i).val:ℤ) - Q₀.val) L
  · intro i
    simpa only [Int.cast_sub, Int.cast_natCast, ZMod.natCast_zmod_val] using hq i
  · intro i
    apply (Cyclic.hit_iff (dvd_refl (B*M*p)) _ _).mpr
    have he : Slope.dot ((g:ZMod M)*r i*D.1, (g:ZMod M)*r i*D.2) V =
        (r i:ZMod M)*((g:ZMod M)*Slope.dot D V) := by
      simp only [Slope.dot]
      ring
    have he' : ((x-(B:ℤ)*M*((Q i).val-Q₀.val):ℤ) : ZMod (B*M*p)) +
        lift B p hu ((r i:ZMod M)*((g:ZMod M)*Slope.dot D V)) =
        Label.relativeResidual B hu c c ((g:ZMod M)*r i*D.1,(g:ZMod M)*r i*D.2)
          x Q₀ (Q i) θ V := by
      rw [Label.relativeResidual, he, sub_self, zero_mul, add_zero, add_sub_cancel_right]
      simp only [Label.whole, Int.cast_sub, Int.cast_mul, Int.cast_natCast, Nat.cast_mul]
      ring
    obtain ⟨y,hy,hy'⟩ := hit i
    refine ⟨y,hy,?_⟩
    rw [he', hy']
    simp

end SameRole

section Form

open Excess

/-- The scaled direction used for the quadratic coefficient of the test. -/
def scaled (g : ℕ) (D : ZMod p × ZMod p) := ((g:ZMod p)*D.1, (g:ZMod p)*D.2)

theorem scaled_ne {g : ℕ} {D : ZMod p × ZMod p} (hg : IsUnit (g:ZMod p)) (hd : D ≠ 0) :
    scaled g D ≠ 0 := by
  intro h
  apply hd
  have h₁ : (g:ZMod p)*D.1 = 0 := congrArg Prod.fst h
  have h₂ : (g:ZMod p)*D.2 = 0 := congrArg Prod.snd h
  exact Prod.ext (hg.mul_left_cancel (h₁.trans (mul_zero _).symm))
    (hg.mul_left_cancel (h₂.trans (mul_zero _).symm))

variable [Fact p.Prime]

/-- The linear coefficient at the pivot, computed before drawing the slope. -/
def linearCoeff (Q : Form (ZMod p)) (z d : ZMod p × ZMod p) :=
  eval Q (z+d) - eval Q z - eval Q d

theorem line_eval (Q : Form (ZMod p)) (z d : ZMod p × ZMod p) (a : ℤ) :
    eval Q (z.1+a*d.1, z.2+a*d.2) - eval Q z =
      linearCoeff Q z d * a + eval Q d * (a:ZMod p)^2 := by
  simp only [linearCoeff, eval, Prod.fst_add, Prod.snd_add]
  ring

/-- This shift depends on the form but is constant over the slope grid. -/
def translation (Q : Form (ZMod p)) (z d : ZMod p × ZMod p) : ℝ :=
  -((linearCoeff Q z d).val:ℝ)/p

variable [Fact M.Prime]

/-- Same-role pivot tests with the actual polynomial evaluations. D and
D' are the reductions of the direction in the two fields. -/
def sameRole (B k : ℕ) (hu : IsUnit (p:ZMod M)) (x : ℤ) (g c : ℕ)
    (D : ZMod M × ZMod M) (θ : ZMod M) (Q : Form (ZMod p)) (z D' : ZMod p × ZMod p)
    (r : Vec) (V : ZMod M × ZMod M) : Prop :=
  ∀ i, Label.inWindow (B*p*k)
    (Label.relativeResidual B hu c c ((g:ZMod M)*r i*D.1,(g:ZMod M)*r i*D.2)
      x (eval Q z)
      (eval Q (z.1+r i*(scaled g D').1, z.2+r i*(scaled g D').2)) θ V)

/-- The exact shifted-grid tube for three same-role hits. The quadratic
residue is evaluated at the scaled direction so the existing anisotropic
count applies directly once scaled_ne has been checked. -/
theorem from_form {hu : IsUnit (p:ZMod M)} {x : ℤ} {g c : ℕ}
    {D V : ZMod M × ZMod M} {θ : ZMod M} {Q : Form (ZMod p)} {z D' : ZMod p × ZMod p}
    (hB : 0 < B) (hx : x ∈ Cyclic.ticks (B*p*k)) (hit : sameRole B k hu x g c D θ Q z D' r V) :
    ∃ s : Vec, Tube p r s (eval Q (scaled g D'))
      (((coordinate hu ((g:ZMod M)*Slope.dot D V)).val:ℝ)/M + translation Q z (scaled g D'))
      (2*((p:ℝ)*((k:ℝ)/M))) := by
  let d := scaled g D'
  have hq (i : Ix) : eval Q (z.1+r i*d.1,z.2+r i*d.2) - eval Q z =
      (((linearCoeff Q z d).val:ℤ):ZMod p)*r i + eval Q d*(r i:ZMod p)^2 := by
    rw [Int.cast_natCast, ZMod.natCast_zmod_val, line_eval]
  have h := from_relative hB (NeZero.pos p) hu hx g c D V θ (eval Q z)
    (fun i => eval Q (z.1+r i*d.1,z.2+r i*d.2)) (linearCoeff Q z d).val hq hit
  rw [Int.cast_natCast, mul_assoc] at h
  exact h

end Form

/-- Multiplication by g followed by division by p permutes the slope grid. -/
theorem slope_bijective (hu : IsUnit (p:ZMod M)) {g : ℕ} (hg : IsUnit (g:ZMod M)) :
    Function.Bijective (fun v : ZMod M => coordinate hu ((g:ZMod M)*v)) := by
  apply (Fintype.bijective_iff_injective_and_card _).mpr
  refine ⟨fun v w h => hg.mul_left_cancel ?_, rfl⟩
  change coordinate hu _ = coordinate hu _ at h
  rw [← mul_coordinate hu ((g:ZMod M)*v), h, mul_coordinate]

/-- The grid appearing in from_form is uniform under the original plane draw. -/
theorem slope_sum [Fact M.Prime] (hu : IsUnit (p:ZMod M)) {g : ℕ} (hg : IsUnit (g:ZMod M))
    {D : ZMod M × ZMod M} (hd : D ≠ 0) (f : ZMod M → ℝ) :
    (∑ V, f (coordinate hu ((g:ZMod M)*Slope.dot D V))) = (∑ v, f v) * M := by
  have hj : (∑ v, f (coordinate hu ((g:ZMod M)*v))) = ∑ v, f v :=
    Fintype.sum_bijective _ (slope_bijective hu hg) _ _ (fun _ => rfl)
  rw [Slope.single hd (fun v => f (coordinate hu ((g:ZMod M)*v))), hj, ZMod.card]

end NTL157.Four

#print axioms NTL157.Four.from_pass_int
#print axioms NTL157.Four.from_pass
#print axioms NTL157.Four.signed_hit
#print axioms NTL157.Four.pivot_bound
#print axioms NTL157.Four.normalized_hit
#print axioms NTL157.Four.from_cyclic
#print axioms NTL157.Four.from_relative
#print axioms NTL157.Four.scaled_ne
#print axioms NTL157.Four.line_eval
#print axioms NTL157.Four.from_form
#print axioms NTL157.Four.slope_bijective
#print axioms NTL157.Four.slope_sum
