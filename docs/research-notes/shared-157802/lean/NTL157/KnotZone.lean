import NTL157.AngleStatic

/-! On the unit square the lift at size one recovers the normalized
affine keys, including the coordinate tie breakers. This lets the
continuous zones use the same convexity argument as the sampled ones. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Knot
open Angle Tune Finset

variable {u : ℕ}

theorem zone_convex (P : Plan u) (z : ℝ × ℝ) (i : Fin u) : Convex ℝ (P.zone z i) := by
  let keys := (clockKeys (P.v.phase i) (P.v.value i)).map (liftKey 1)
  let times := [P.phase z,P.value z,z.1,z.2]
  have he : P.zone z i = {w : ℝ × ℝ |
      w.1 ∈ Set.Icc (0:ℝ) 1 ∧ w.2 ∈ Set.Icc (0:ℝ) 1 ∧
      (∀ f ∈ (liftPieces 1 P.v).sides i, cutFace 1 f w) ∧ cutPrior 1 w keys times} := by
    ext w
    have hn : 0 < (1:ℕ) := by decide
    simp only [Plan.zone,Set.mem_setOf_eq,lift_faces hn,keys,times,clockKeys,
      List.map_cons,List.map_nil,cutPrior,lift_eval hn,and_false,or_false]
    simp only [evalKey,zero_mul,one_mul,zero_add,add_zero]
  rw [he]
  intro x hx y hy a b ha hb hab
  have hc : Convex ℝ (Set.Icc (0:ℝ) 1) := convex_Icc _ _
  exact ⟨hc hx.1 hy.1 ha hb hab,hc hx.2.1 hy.2.1 ha hb hab,
    fun f hf => cutFace_convex 1 f (hx.2.2.1 f hf) (hy.2.2.1 f hf) ha hb hab,
    @cutPrior_convex 1 keys times x hx.2.2.2 y hy.2.2.2 a b ha hb hab⟩

/-- Summing the weighted chords by role recovers the total over pieces. -/
theorem role_total (P : Plan u) (a : Density) (z : ℝ × ℝ) (c : Chart) (t : ℝ) :
    ∑ r, P.J a z c r t = ∑ i, a.g (P.v.cell i) * spanLength z c (P.zone z i) t := by
  exact sum_fiberwise_of_maps_to (s := univ) (t := univ) (g := P.v.role)
    (fun _ _ => mem_univ _) (fun i => a.g (P.v.cell i) * spanLength z c (P.zone z i) t)

end NTL157.Knot

#print axioms NTL157.Knot.zone_convex
#print axioms NTL157.Knot.role_total
