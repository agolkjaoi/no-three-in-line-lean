import NTL157.TickTest
import NTL157.Variance
import NTL157.Slope

/-!
Actual cyclic windows on the common slope plane. All shifts here can be
arbitrary functions of the offset, fixed before the slope draw.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.LineVariance
open Finset JointLift
open scoped Classical

variable {B p M N k : ℕ} [Fact M.Prime] [NeZero B] [NeZero p]
  {I : Finset ℤ} {d : ZMod M × ZMod M}

/-- One offset of a single role. The slope has not been reindexed here. -/
def pass (hu : IsUnit (p:ZMod M)) (k : ℕ) (U : ZMod (B*M*p)) (i : ℤ)
    (v : ZMod M) : ℝ :=
  if Cyclic.hit (B*M*p) (B*p*k) (U + lift B p hu ((i:ZMod M)*v)) then 1 else 0

def phase (U : ZMod (B*M*p)) : ℝ := U.val / ((B:ℝ)*M*p)

theorem grid (U : ℤ → ZMod (B*M*p)) (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N)
    (hk : 0 < k) (hfit : 2*k ≤ M) (hs : N < M) (h₁ : 8*N ≤ k) (h₂ : 8*N^2 ≤ M) :
    Variance.Grid M N (B*p) k I (fun i => phase (U i)) ((k:ℝ)/M) := by
  have hM : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  have hB := NeZero.pos B
  have hp := NeZero.pos p
  have hw : (k:ℝ) = M * ((k:ℝ)/M) := by field_simp
  refine ⟨hI, ?_, by positivity, by positivity, hw, hfit, hs, ?_, by exact_mod_cast h₂⟩
  · intro i _
    refine ⟨((U i).val : ℤ), ?_⟩
    unfold phase
    push_cast
    field_simp
  · rw [← hw]
    exact_mod_cast h₁

omit [NeZero B] [NeZero p] in
theorem reduce (hu : IsUnit (p:ZMod M)) (hd : d ≠ 0) (f : ZMod M → ℝ) :
    (∑ V, f (coordinate hu (Slope.dot d V))) / (M:ℝ)^2 =
    (∑ v, f v) / (M:ℝ) := by
  have he : Function.Bijective (coordinate hu) := by
    apply (Fintype.bijective_iff_injective_and_card _).mpr
    refine ⟨fun x y h => ?_,rfl⟩
    rw [← mul_coordinate hu x, ← mul_coordinate hu y, h]
  have hf := Slope.single hd fun v => f (coordinate hu v)
  have hc : ∑ v, f (coordinate hu v) = ∑ v, f v :=
    Fintype.sum_bijective _ he _ _ (fun _ => rfl)
  rw [hf, hc, ZMod.card]
  have hM : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  field_simp

theorem weighted (hu : IsUnit (p:ZMod M)) (hd : d ≠ 0)
    (U : ℤ → ZMod (B*M*p)) (hI : ∀ i ∈ I, 0 < i.natAbs ∧ i.natAbs ≤ N)
    (hk : 0 < k) (hfit : 2*k ≤ M) (hs : N < M) (h₁ : 8*N ≤ k) (h₂ : 8*N^2 ≤ M)
    (u : ℤ → ℝ) (hw : ∀ i ∈ I, 0 ≤ u i ∧ u i ≤ 1) :
    (∑ V, (∑ i ∈ I, u i *
      (pass hu k (U i) i (Slope.dot d V) - 2*((k:ℝ)/M)))^2) / (M:ℝ)^2 ≤
      4*((k:ℝ)/M) * (8*N*((Nat.log 2 N : ℝ) + 2)) := by
  let f := fun v : ZMod M =>
    (∑ i ∈ I, u i * (Covariance.ind i (phase (U i)) ((k:ℝ)/M) v - 2*((k:ℝ)/M)))^2
  apply le_trans _ (Variance.weighted (grid U hI hk hfit hs h₁ h₂) u hw)
  apply le_of_eq
  change _ = (∑ v, f v) / (M:ℝ)
  rw [← reduce hu hd f]
  have hh (i : ℤ) (v : ZMod M) :
      pass hu k (U i) i v =
      Covariance.ind i (phase (U i)) ((k:ℝ)/M) (coordinate hu v) := by
    exact if_congr (TickTest.hit_iff (NeZero.pos B) (NeZero.pos p) hu k (U i) i v) rfl rfl
  simp only [hh, f]

end NTL157.LineVariance

#print axioms NTL157.LineVariance.grid
#print axioms NTL157.LineVariance.reduce
#print axioms NTL157.LineVariance.weighted
