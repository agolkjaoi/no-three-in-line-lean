import NTL157.FromPass
import NTL157.NormalPrice

/-!
# From three same-role passes to the tube event

The source draw consists of a uniform anisotropic form and a uniform
slope plane. After conditioning on the signed pivot tick we can bound
the three-pass frequency using one scalar slope coordinate per form.
-/

set_option autoImplicit false
noncomputable section
namespace NTL157.Four
open Finset Excess Anisotropic JointLift
open scoped Classical

variable {p : ℕ} [Fact p.Prime]

/-- Tube membership is tested jointly with the anisotropic draw, allowing
the translation to depend on that draw. -/
def event (M : ℕ) [NeZero M] (r : Vec) (d : Point p) (u : Quad p → ℝ) (R : ℝ) :=
  (sample p M).filter fun o => ∃ s, Tube p r s (eval o.1 d) ((o.2.val:ℝ)/M+u o.1) (2*R)

variable {M : ℕ} [Fact M.Prime]

/-- Frequency of the original three signed offsets at a fixed pivot tick. -/
def roleFreq (B k : ℕ) (hu : IsUnit (p:ZMod M)) (x : ℤ) (c : ℕ)
    (D : Point M) (θ : ZMod M) (z D' : Point p) (r : Vec) : ℝ :=
  (∑ Q ∈ forms (ZMod p), ∑ V : Point M,
    if sameRole B k hu x 1 c D θ Q z D' r V then (1:ℝ) else 0) /
    ((forms (ZMod p)).card * (M:ℝ)^2)

theorem roleFreq_nonneg (B k : ℕ) (hu : IsUnit (p:ZMod M)) (x : ℤ) (c : ℕ)
    (D : Point M) (θ : ZMod M) (z D' : Point p) (r : Vec) :
    0 ≤ roleFreq B k hu x c D θ z D' r := by
  apply div_nonneg _ (by positivity)
  refine sum_nonneg fun Q _ => sum_nonneg fun V _ => ?_
  split <;> norm_num

/-- Counting by indicators makes the order of the two averages explicit. -/
theorem event_card (r : Vec) (d : Point p) (u : Quad p → ℝ) (R : ℝ) :
    ((event M r d u R).card:ℝ) =
      ∑ Q ∈ forms (ZMod p), ∑ v : ZMod M,
        if ∃ s, Tube p r s (eval Q d) ((v.val:ℝ)/M+u Q) (2*R) then (1:ℝ) else 0 := by
  calc
    _ = ∑ _ ∈ event M r d u R, (1:ℝ) := by simp
    _ = _ := by rw [event, sum_filter, sample, sum_product]

variable {B k g c : ℕ} {hu : IsUnit (p:ZMod M)} {x : ℤ} {D : Point M}
    {θ : ZMod M} {z D' : Point p} {r : Vec}

/-- Factor g out of the signed offsets before applying the common-pivot
formula. This is a direct identity on each draw. -/
theorem sameRole_scale (Q : Quad p) (V : Point M) :
    sameRole B k hu x 1 c D θ Q z D' (fun i => (g:ℤ)*r i) V ↔
    sameRole B k hu x g c D θ Q z D' r V := by
  have hv (i : Ix) (t : ZMod p) : (g:ZMod p)*r i*t = r i*((g:ZMod p)*t) := by ring
  simp only [sameRole, scaled, Int.cast_mul, Int.cast_natCast, Nat.cast_one, one_mul, hv]

/-- Sum over the original slope plane for a fixed form. The cost of
changing to one scalar grid coordinate is exactly M. -/
theorem role_plane_le (hB : 0 < B) (hx : x ∈ Cyclic.ticks (B*p*k))
    (hd : D ≠ 0) (hg : IsUnit (g:ZMod M))
    (hu : IsUnit (p:ZMod M)) (c : ℕ) (θ : ZMod M) (z D' : Point p)
    (r : Vec) (Q : Quad p) :
    (∑ V : Point M,
      if sameRole B k hu x 1 c D θ Q z D' (fun i => (g:ℤ)*r i) V then (1:ℝ) else 0) ≤
      (∑ v : ZMod M, if ∃ s, Tube p r s (eval Q (scaled g D'))
        ((v.val:ℝ)/M + translation Q z (scaled g D')) (2*((p:ℝ)*((k:ℝ)/M)))
        then (1:ℝ) else 0) * (M:ℝ) := by
  let f := fun v : ZMod M => if ∃ s, Tube p r s (eval Q (scaled g D'))
    ((v.val:ℝ)/M + translation Q z (scaled g D')) (2*((p:ℝ)*((k:ℝ)/M)))
    then (1:ℝ) else 0
  refine le_trans ?_ (slope_sum hu hg hd f).le
  refine sum_le_sum fun V _ => ?_
  rw [sameRole_scale]
  unfold f
  split
  · rename_i h
    rw [if_pos (from_form hB hx h)]
  · split <;> norm_num

/-- The input frequency on the original plane is at most the fraction
of the joint scalar sample lying in a tube. Only the slope reindexing
needs a unit here. The nonzero quadratic direction is used later. -/
theorem roleFreq_le (hB : 0 < B) (hx : x ∈ Cyclic.ticks (B*p*k))
    (hd : D ≠ 0) (hg : IsUnit (g:ZMod M))
    (hu : IsUnit (p:ZMod M)) (c : ℕ) (θ : ZMod M) (z D' : Point p) (r : Vec) :
    roleFreq B k hu x c D θ z D' (fun i => (g:ℤ)*r i) ≤
      ((event M r (scaled g D') (fun Q => translation Q z (scaled g D'))
        ((p:ℝ)*((k:ℝ)/M))).card:ℝ) / ((sample p M).card:ℝ) := by
  have hm : (M:ℝ) ≠ 0 := by exact_mod_cast NeZero.ne M
  rw [roleFreq, sample_card, Nat.cast_mul, pow_two, ← mul_assoc,
    ← mul_div_mul_right _ (((forms (ZMod p)).card:ℝ)*M) hm, event_card, sum_mul]
  apply div_le_div_of_nonneg_right _ (by positivity)
  exact sum_le_sum fun q _ => role_plane_le hB hx hd hg hu c θ z D' r q

end NTL157.Four

#print axioms NTL157.Four.roleFreq_nonneg
#print axioms NTL157.Four.event_card
#print axioms NTL157.Four.sameRole_scale
#print axioms NTL157.Four.role_plane_le
#print axioms NTL157.Four.roleFreq_le
