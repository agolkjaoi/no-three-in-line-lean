import Mathlib.Data.ZMod.Basic
import Mathlib.Data.Nat.ChineseRemainder
import Mathlib.Data.Fintype.EquivFin
import Mathlib.Data.Fintype.BigOperators
import Mathlib.Tactic.Ring

/-!
# A single additive lift and a joint intercept for D1--D2

The common field has modulus M. We measure residuals in ticks, so the
period for label p is B * M * p. A single additive map into the common
period B * M * P gives exactly the single-label lifts on projection.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.JointLift

/-- A representative modulo M may be multiplied by D and then read modulo
D*M. There is no coprimality assumption on D. -/
theorem scale_eq (D : ℕ) {M a b : ℕ} (h : (a : ZMod M) = b) :
    ((D*a : ℕ) : ZMod (D*M)) = ((D*b : ℕ) : ZMod (D*M)) := by
  rw [ZMod.natCast_eq_natCast_iff]
  exact ((ZMod.natCast_eq_natCast_iff a b M).mp h).mul_left' D

private theorem scale_eq' (B P : ℕ) {M a b : ℕ} (h : (a : ZMod M) = b) :
    ((B*P*a : ℕ) : ZMod (B*M*P)) = ((B*P*b : ℕ) : ZMod (B*M*P)) := by
  rw [Nat.mul_right_comm B M P]
  exact scale_eq (B*P) h

variable {M : ℕ}

/-- Multiply by the inverse of the specified unit, even for composite M. -/
def coordinate {P : ℕ} (hP : IsUnit (P : ZMod M)) (X : ZMod M) : ZMod M :=
  (↑(hP.unit⁻¹) : ZMod M) * X

lemma mul_coordinate {P : ℕ} (hP : IsUnit (P : ZMod M)) (X : ZMod M) :
    (P : ZMod M) * coordinate hP X = X := by
  rw [coordinate, ← mul_assoc]
  have h : (P : ZMod M) * (↑(hP.unit⁻¹) : ZMod M) = 1 := hP.unit.mul_inv
  rw [h, one_mul]

variable [NeZero M]

def lift (B P : ℕ) {M : ℕ} [NeZero M] (hP : IsUnit (P : ZMod M)) :
    ZMod M →+ ZMod (B*M*P) where
  toFun X := ((B*P*(coordinate hP X).val : ℕ) : ZMod (B*M*P))
  map_zero' := by simp [coordinate]
  map_add' X Y := by
    rw [← Nat.cast_add, ← Nat.mul_add]
    apply scale_eq' B P
    rw [Nat.cast_add, ZMod.natCast_zmod_val, ZMod.natCast_zmod_val,
      ZMod.natCast_zmod_val, coordinate, mul_add]
    rfl

theorem lift_apply (B P : ℕ) (hP : IsUnit (P : ZMod M)) (X : ZMod M) :
    lift B P hP X = ((B*P*(coordinate hP X).val : ℕ) : ZMod (B*M*P)) := rfl

/-- Common residue modulo B*M across every label. -/
theorem project_base (B P : ℕ) (hP : IsUnit (P : ZMod M)) (X : ZMod M) :
    ZMod.castHom (dvd_mul_right (B*M) P) (ZMod (B*M)) (lift B P hP X) =
      ((B * X.val : ℕ) : ZMod (B*M)) := by
  rw [lift_apply, map_natCast, Nat.mul_assoc B P]
  apply scale_eq B
  rw [Nat.cast_mul, ZMod.natCast_zmod_val, ZMod.natCast_zmod_val, mul_coordinate]

omit [NeZero M] in
lemma divisor_unit {p P : ℕ} (hP : IsUnit (P : ZMod M)) (hp : p ∣ P) :
    IsUnit (p : ZMod M) :=
  (ZMod.isUnit_iff_coprime p M).mpr (((ZMod.isUnit_iff_coprime P M).mp hP).of_dvd_left hp)

/-- A projection to an arbitrary divisor p of P is the lift using p alone. -/
theorem project_lift (B : ℕ) {P p : ℕ} (hP : IsUnit (P : ZMod M)) (hp : p ∣ P)
    (X : ZMod M) :
    ZMod.castHom (Nat.mul_dvd_mul_left (B*M) hp) (ZMod (B*M*p)) (lift B P hP X) =
      lift B p (divisor_unit hP hp) X := by
  obtain ⟨r,rfl⟩ := hp
  rw [lift_apply, map_natCast, lift_apply, ← Nat.mul_assoc B p r,
    Nat.mul_assoc (B*p) r]
  apply scale_eq' B p
  apply (divisor_unit hP (dvd_mul_right p r)).mul_left_cancel
  rw [Nat.cast_mul, ZMod.natCast_zmod_val, ZMod.natCast_zmod_val, ← mul_assoc,
    ← Nat.cast_mul, mul_coordinate, mul_coordinate]

theorem lift_injective (B P : ℕ) (hB : 0 < B) (hP : IsUnit (P : ZMod M)) :
    Function.Injective (lift B P hP) := by
  intro X Y h
  have h' := congrArg (ZMod.castHom (dvd_mul_right (B*M) P) (ZMod (B*M))) h
  rw [project_base, project_base, ZMod.natCast_eq_natCast_iff] at h'
  have hxy := (ZMod.natCast_eq_natCast_iff _ _ _).mpr
    (Nat.ModEq.mul_left_cancel' hB.ne' h')
  simpa using hxy

theorem lift_add (B P : ℕ) (hP : IsUnit (P : ZMod M)) (X Y : ZMod M) :
    lift B P hP (X + Y) = lift B P hP X + lift B P hP Y := map_add _ _ _

theorem project_explicit (B : ℕ) {P p : ℕ} (hP : IsUnit (P : ZMod M)) (hp : p ∣ P)
    (X : ZMod M) :
    ZMod.castHom (Nat.mul_dvd_mul_left (B*M) hp) (ZMod (B*M*p)) (lift B P hP X) =
      ((B*p*((↑((divisor_unit hP hp).unit⁻¹) : ZMod M) * X).val : ℕ) :
        ZMod (B*M*p)) := project_lift B hP hp X

/-! ## Simultaneous interpolation of label residues -/

section CRT

open Finset
variable {ι : Type*} [Fintype ι] (p : ι → ℕ)

theorem label_dvd (i : ι) : p i ∣ ∏ j, p j := dvd_prod_of_mem p (mem_univ i)

def residues (X : ZMod (∏ j, p j)) (i : ι) : ZMod (p i) :=
  ZMod.castHom (label_dvd p i) (ZMod (p i)) X

theorem prime_product_ne (hp : ∀ i, (p i).Prime) : (∏ j, p j) ≠ 0 :=
  prod_ne_zero_iff.mpr fun i _ => (hp i).ne_zero

/-- Distinct primes make a common intercept coordinate modulo P equivalent
to the tuple of individual integer intercepts. -/
theorem residues_bijective (hp : ∀ i, (p i).Prime) (hinj : Function.Injective p) :
    Function.Bijective (residues p) := by
  classical
  letI : ∀ i, NeZero (p i) := fun i => ⟨(hp i).ne_zero⟩
  letI : NeZero (∏ j, p j) := ⟨prime_product_ne p hp⟩
  refine (Fintype.bijective_iff_surjective_and_card (residues p)).mpr ⟨?_, ?_⟩
  · intro y
    let k := Nat.chineseRemainderOfFinset (fun i => (y i).val) p univ
      (fun i _ => (hp i).ne_zero)
      (fun i _ j _ hij => (hp i).coprime_iff_not_dvd.mpr fun h =>
        hij (hinj ((Nat.prime_dvd_prime_iff_eq (hp i) (hp j)).mp h)))
    refine ⟨(k.val : ZMod (∏ j, p j)), ?_⟩
    funext i
    rw [residues, map_natCast]
    exact ((ZMod.natCast_eq_natCast_iff _ _ _).mpr
      (k.property i (mem_univ _))).trans (ZMod.natCast_zmod_val _)
  · simp only [Fintype.card_pi, ZMod.card]

def crt (hp : ∀ i, (p i).Prime) (hinj : Function.Injective p) :
    ZMod (∏ j, p j) ≃ ((i : ι) → ZMod (p i)) :=
  Equiv.ofBijective (residues p) (residues_bijective p hp hinj)

/-- One global binary quadratic polynomial has all prescribed label
polynomials as its reductions, simultaneously at every pair of integers. -/
theorem quadratic_assembly (hp : ∀ i, (p i).Prime) (hinj : Function.Injective p)
    (a b c : (i : ι) → ZMod (p i)) :
    ∃ A B C : ZMod (∏ j, p j), ∀ (i : ι) (x y : ℤ),
      residues p (A*x^2 + B*x*y + C*y^2) i =
        a i*x^2 + b i*x*y + c i*y^2 := by
  have hs := (residues_bijective p hp hinj).surjective
  obtain ⟨A,hA⟩ := hs a
  obtain ⟨B,hB⟩ := hs b
  obtain ⟨C,hC⟩ := hs c
  refine ⟨A,B,C,fun i x y => ?_⟩
  rw [← hA, ← hB, ← hC]
  simp only [residues, map_add, map_mul, map_pow, map_intCast]

end CRT

/-! ## One uniform intercept in place of a common tick and a tuple -/

/-- The first coordinate is the residue below G, the second the quotient.
This bijection of sets does not require G and P to be coprime. -/
def combine (G P : ℕ) (x : ZMod G × ZMod P) : ZMod (G*P) :=
  ((x.1.val + G*x.2.val : ℕ) : ZMod (G*P))

theorem combine_bijective (G P : ℕ) (hG : G ≠ 0) (hP : P ≠ 0) :
    Function.Bijective (combine G P) := by
  letI : NeZero G := ⟨hG⟩
  letI : NeZero P := ⟨hP⟩
  refine (Fintype.bijective_iff_surjective_and_card _).mpr ⟨?_, ?_⟩
  · intro X
    refine ⟨((X.val : ZMod G), (X.val / G : ℕ)), ?_⟩
    have hl : X.val / G < P := (Nat.div_lt_iff_lt_mul (Nat.pos_of_ne_zero hG)).mpr
      (by rw [mul_comm P G]; exact ZMod.val_lt _)
    simp only [combine, ZMod.val_natCast, Nat.mod_eq_of_lt hl, Nat.mod_add_div,
      ZMod.natCast_zmod_val]
  · simp only [Fintype.card_prod, ZMod.card]

theorem project_combine (G : ℕ) {P p : ℕ} (hP : P ≠ 0) (hp : p ∣ P)
    (hp0 : p ≠ 0) (u : ZMod G) (j : ZMod P) :
    ZMod.castHom (Nat.mul_dvd_mul_left G hp) (ZMod (G*p)) (combine G P (u,j)) =
      combine G p (u, ZMod.castHom hp (ZMod p) j) := by
  letI : NeZero P := ⟨hP⟩
  letI : NeZero p := ⟨hp0⟩
  simp only [combine, map_add, map_natCast, Nat.cast_add]
  congr 1
  apply scale_eq G
  rw [ZMod.natCast_zmod_val, ← map_natCast (ZMod.castHom hp (ZMod p)), ZMod.natCast_zmod_val]

section Joint

variable {ι : Type*} [Fintype ι] (G : ℕ) (p : ι → ℕ)
    (hp : ∀ i, (p i).Prime) (hinj : Function.Injective p)

/-- Encode independent uniform coordinates by a single uniform residue. -/
def joint (x : ZMod G × ((i : ι) → ZMod (p i))) : ZMod (G * ∏ j, p j) :=
  combine G _ (x.1, (crt p hp hinj).symm x.2)

theorem joint_bijective (hG : G ≠ 0) :
    Function.Bijective (joint G p hp hinj) :=
  (combine_bijective G _ hG (prime_product_ne p hp)).comp
    (Equiv.prodCongr (Equiv.refl (ZMod G)) (crt p hp hinj).symm).bijective

/-- The label projection of the joint intercept is exactly the common
residue plus G times the independently specified label intercept. -/
theorem project_joint (u : ZMod G) (j : (i : ι) → ZMod (p i)) (i : ι) :
    ZMod.castHom (Nat.mul_dvd_mul_left G (label_dvd p i)) (ZMod (G * p i))
      (joint G p hp hinj (u,j)) = combine G (p i) (u, j i) := by
  rw [joint, project_combine G (prime_product_ne p hp) (label_dvd p i) (hp i).ne_zero]
  exact congrArg (fun z => combine G (p i) (u,z))
    (congrFun ((crt p hp hinj).apply_symm_apply j) i)

end Joint

end NTL157.JointLift

#print axioms NTL157.JointLift.lift
#print axioms NTL157.JointLift.project_base
#print axioms NTL157.JointLift.project_lift
#print axioms NTL157.JointLift.lift_injective
#print axioms NTL157.JointLift.lift_add
#print axioms NTL157.JointLift.project_explicit
#print axioms NTL157.JointLift.residues_bijective
#print axioms NTL157.JointLift.quadratic_assembly
#print axioms NTL157.JointLift.combine_bijective
#print axioms NTL157.JointLift.project_combine
#print axioms NTL157.JointLift.joint_bijective
#print axioms NTL157.JointLift.project_joint
