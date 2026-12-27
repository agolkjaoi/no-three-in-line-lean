import NTL157.NormalPrice
import NTL157.FromPass
import NTL157.Doubled

/-!
# D3. Same-role tests on a high line

The field value of a displacement modulo p determines the entire
intercept shift. Pairs in one residue class therefore have identical
shifts even when neither site belongs to the pivot class.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open JointLift Excess

variable {p M : ℕ} [Fact p.Prime] [Fact M.Prime]

/-- The exact window test for one signed displacement in the pivot role. -/
def roleHit (B k : ℕ) (hu : IsUnit (p:ZMod M)) (x : ℤ) (c : ℕ)
    (D : Point M) (θ : ZMod M) (Q : Quad p) (z D' : Point p)
    (j : ℤ) (V : Point M) : Prop :=
  Label.inWindow (B*p*k)
    (Label.relativeResidual B hu c c ((j:ZMod M)*D.1,(j:ZMod M)*D.2)
      x (eval Q z) (eval Q (z.1+j*D'.1, z.2+j*D'.2)) θ V)

variable {B k c : ℕ} {hu : IsUnit (p:ZMod M)} {x : ℤ}
    {D V : Point M} {θ : ZMod M} {Q : Quad p} {z D' : Point p} {r : Vec}

/-- A triple at stride g is exactly three single-site tests on the line. -/
theorem sameRole_scaled_iff {g : ℕ} :
    sameRole B k hu x g c D θ Q z D' r V ↔
      ∀ i, roleHit B k hu x c D θ Q z D' ((g:ℤ)*r i) V := by
  simp only [sameRole, roleHit, scaled, Int.cast_mul, Int.cast_natCast,
    mul_left_comm, mul_comm]

theorem sameRole_iff_roleHit :
    sameRole B k hu x 1 c D θ Q z D' r V ↔
      ∀ i, roleHit B k hu x c D θ Q z D' (r i) V := by
  rw [sameRole_scaled_iff]
  simp only [Nat.cast_one, one_mul]

/-- The signed tick is indexed by the residue alone, before the slope draw. -/
def roleTick (B M : ℕ) (x : ℤ) (Q : Quad p) (z D' : Point p) (j : ZMod p) : ℤ :=
  x - (B:ℤ)*M*(((eval Q (z.1+j*D'.1, z.2+j*D'.2)).val:ℤ) - (eval Q z).val)

/-- Reindex the exact test on the common normalized slope grid. -/
theorem roleHit_signed (hB : 0 < B) {j : ℤ}
    (hit : roleHit B k hu x c D θ Q z D' j V) :
    Covariance.hit j ((roleTick B M x Q z D' j:ℝ)/((B:ℝ)*M*p))
      ((k:ℝ)/M) (coordinate hu (Slope.dot D V)) := by
  letI : NeZero B := ⟨hB.ne'⟩
  apply signed_hit hB (NeZero.pos p) hu
  apply (Cyclic.hit_iff (dvd_refl (B*M*p)) _ _).mpr
  have he : Slope.dot ((j:ZMod M)*D.1, (j:ZMod M)*D.2) V =
      (j:ZMod M)*Slope.dot D V := by
    simp only [Slope.dot]
    ring
  have ht : ((roleTick B M x Q z D' j:ℤ) : ZMod (B*M*p)) +
      lift B p hu ((j:ZMod M)*Slope.dot D V) =
      Label.relativeResidual B hu c c ((j:ZMod M)*D.1,(j:ZMod M)*D.2)
        x (eval Q z) (eval Q (z.1+j*D'.1, z.2+j*D'.2)) θ V := by
    rw [Label.relativeResidual, he, sub_self, zero_mul, add_zero, add_sub_cancel_right]
    simp only [roleTick, Label.whole, Int.cast_sub, Int.cast_mul,
      Int.cast_natCast, Nat.cast_mul]
    ring
  obtain ⟨y,hy,hy'⟩ := hit
  refine ⟨y,hy,?_⟩
  rw [ht, hy']
  simp

/-- S may be any subset of the passing sites. Only the difference
range I must be fixed when applying the doubled-window variance bound. -/
theorem role_slice {S I : Finset ℤ} (hB : 0 < B)
    (hit : ∀ j ∈ S, roleHit B k hu x c D θ Q z D' j V)
    (range : ∀ i ∈ S, ∀ j ∈ S, i ≠ j → (i:ZMod p) = (j:ZMod p) →
      ∃ d ∈ I, i-j = (p:ℤ)*d) :
    Doubled.Slice S I (fun j => (j:ZMod p)) (p:ℤ) ((k:ℝ)/M) (Slope.dot D V) := by
  refine ⟨coordinate hu (Slope.dot D V),
    fun j => (roleTick B M x Q z D' j:ℝ)/((B:ℝ)*M*p), ?_,
    fun j hj => roleHit_signed hB (hit j hj), ?_⟩
  · rw [Int.cast_natCast, mul_coordinate]
  · intro i hi j hj heq hne
    refine ⟨⟨0, ?_⟩, range i hi j hj hne heq⟩
    simp only [heq, sub_self, Int.cast_zero]

/-- A line of span N needs the full nonzero signed range through N/p,
independently of the pivot position and the choice of residue class. -/
theorem role_range {S I : Finset ℤ} {N : ℕ}
    (span : ∀ i ∈ S, ∀ j ∈ S, (i-j).natAbs ≤ N)
    (full : ∀ d : ℤ, 0 < d.natAbs → d.natAbs ≤ N/p → d ∈ I) :
    ∀ i ∈ S, ∀ j ∈ S, i ≠ j → (i:ZMod p) = (j:ZMod p) →
      ∃ d ∈ I, i-j = (p:ℤ)*d := by
  intro i hi j hj hne heq
  obtain ⟨d, hd⟩ := (ZMod.intCast_eq_intCast_iff_dvd_sub j i p).mp heq.symm
  refine ⟨d, full d ?_ ?_, hd⟩
  · apply Int.natAbs_pos.mpr
    intro hz
    rw [hz, mul_zero] at hd
    exact hne (sub_eq_zero.mp hd)
  · have hs := span i hi j hj
    rw [hd, Int.natAbs_mul, Int.natAbs_natCast, Nat.mul_comm] at hs
    exact (Nat.le_div_iff_mul_le (NeZero.pos p)).mpr hs

end NTL157.Four

#print axioms NTL157.Four.sameRole_scaled_iff
#print axioms NTL157.Four.sameRole_iff_roleHit
#print axioms NTL157.Four.roleHit_signed
#print axioms NTL157.Four.role_slice
#print axioms NTL157.Four.role_range
