import NTL157.Covariance
import NTL157.Cyclic
import NTL157.JointLift

/-!
# From the D1 cyclic test to the D3 normalized test

The label lift shifts the intercept by B*p ticks per unit of the
reduced coordinate. Both tests use a half-open window, including at
the endpoints, and the starting tick U can have any residue modulo B*p.
-/

set_option autoImplicit false

namespace NTL157.TickTest

variable {B M p : ℕ} [NeZero M]

private theorem lifted_window (hB : 0 < B) (hp : 0 < p) (k : ℕ)
    (U : ZMod (B*M*p)) (j : ZMod M) :
    Cyclic.hit (B*M*p) (B*p*k) (U + ((B*p*j.val : ℕ) : ZMod (B*M*p))) ↔
    Covariance.window (B*p) k (U.val : ℤ) j := by
  have hM := NeZero.pos M
  letI : NeZero (B*M*p) := ⟨by positivity⟩
  have h := Cyclic.hit_add_iff (dvd_refl (B*M*p)) (B*p*k) U ((B*p*j.val : ℕ) : ℤ)
  rw [Int.cast_natCast] at h
  rw [h]
  simp only [Covariance.window, Cyclic.ticks, Finset.mem_Ico, Nat.cast_mul]
  constructor
  · rintro ⟨x, ⟨hl, hr⟩, m, hm⟩
    refine ⟨m, ?_⟩
    constructor <;> linarith
  · rintro ⟨m, hl, hr⟩
    refine ⟨_, ⟨hl, hr⟩, m, ?_⟩
    ring

/-- The actual lifted tick test equals the covariance test with the
normalized offset, label coordinate, and width k/M for every signed stride. -/
theorem hit_iff (hB : 0 < B) (hp : 0 < p) (hu : IsUnit (p : ZMod M)) (k : ℕ)
    (U : ZMod (B*M*p)) (i : ℤ) (v : ZMod M) :
    Cyclic.hit (B*M*p) (B*p*k) (U + JointLift.lift B p hu ((i : ZMod M)*v)) ↔
    Covariance.hit i ((U.val : ℝ)/(B*M*p : ℝ)) ((k : ℝ)/M) (JointLift.coordinate hu v) := by
  have hM := NeZero.pos M
  have hU : ((U.val : ℤ) : ℝ) = ((B*p : ℕ) : ℝ)*M*((U.val : ℝ)/(B*M*p : ℝ)) := by
    push_cast
    field_simp
  have hk : (k : ℝ) = M * ((k : ℝ)/M) := by field_simp
  have he : JointLift.coordinate hu ((i : ZMod M)*v) =
      (i : ZMod M)*JointLift.coordinate hu v := by
    unfold JointLift.coordinate
    ring
  rw [Covariance.hit_iff (Nat.mul_pos hB hp) hU hk, JointLift.lift_apply, he, lifted_window hB hp]

#print axioms hit_iff

end NTL157.TickTest
