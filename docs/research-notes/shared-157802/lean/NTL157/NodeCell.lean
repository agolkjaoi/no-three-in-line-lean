import NTL157.NodeAggregate

/-! Replace selected predecessor pieces by full half-open pixels. A pixel
can contain several pieces, so compare the sum along each fibre using
disjoint convex spans before applying the density weight. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def pixel (i : Grid 160) := {q : ℝ × ℝ | inCell i q.1 q.2}

theorem pixel_boxed (i : Grid 160) : boxed (pixel i) := by
  intro z hz
  obtain ⟨hx,hx',hy,hy'⟩ := hz
  have inside (j : Fin 160) (x : ℝ) (h : (j.val:ℝ) ≤ 160*x) (g : 160*x < (j.val:ℝ)+1) :
      x ∈ Set.Icc (0:ℝ) 1 := by
    have he : (j.val:ℝ)+1 ≤ 160 := by exact_mod_cast j.isLt
    constructor <;> linarith only [h,g,he,Nat.cast_nonneg (α := ℝ) j.val]
  exact ⟨inside _ _ hx hx',inside _ _ hy hy'⟩

variable {ι : Type} (z : ℝ × ℝ) (c : Chart) (t : ℝ)

theorem fibre_span (J : Finset ι) (i : Grid 160) (P Q : ι → Set (ℝ × ℝ))
    (hsub : ∀ j, P j ⊆ Q j) (hc : ∀ j, Convex ℝ (Q j))
    (hs : ∀ j ∈ J, Q j ⊆ pixel i)
    (hu : ∀ j k p, p ∈ Q j → p ∈ Q k → j = k) :
    ∑ j ∈ J, spanLength z c (P j) t ≤ spanLength z c (pixel i) t := by
  calc
    _ ≤ ∑ j ∈ J, spanLength z c (Q j) t := by
      refine sum_le_sum fun j hj => span_subset z c t ?_ (hsub j)
      exact fun p hp => pixel_boxed i p (hs j hj hp)
    _ = ∑ j : ↥J, spanLength z c (Q j.val) t :=
      (sum_attach J (fun j => spanLength z c (Q j) t)).symm
    _ ≤ _ := sum_span z c t (fun j : ↥J => Q j.val) _ (pixel_boxed i)
      (fun j => hc j.val) (fun j => hs j.val j.property)
      (fun j k h p hj hk => h (Subtype.ext (hu _ _ p hj hk)))

theorem cells_bound (a : Density) (J : Finset ι) (S : Finset (Grid 160))
    (f : ι → Grid 160) (P Q : ι → Set (ℝ × ℝ))
    (h : ∀ j ∈ J, 0 < a.g (f j) → f j ∈ S)
    (hsub : ∀ j, P j ⊆ Q j) (hc : ∀ j, Convex ℝ (Q j))
    (hs : ∀ j, Q j ⊆ pixel (f j)) (hu : ∀ j k p, p ∈ Q j → p ∈ Q k → j = k) :
    ∑ j ∈ J, a.g (f j) * spanLength z c (P j) t ≤
      ∑ i ∈ S, a.g i * spanLength z c (pixel i) t := by
  let T := J.filter fun j => 0 < a.g (f j)
  have ht : ∀ j ∈ T, f j ∈ S := fun j hj =>
    h j (mem_filter.mp hj).1 (mem_filter.mp hj).2
  calc
    _ = ∑ j ∈ T, a.g (f j) * spanLength z c (P j) t := by
      symm
      refine sum_subset (filter_subset _ _) fun j hj hj' => ?_
      have hz : a.g (f j) = 0 := le_antisymm
        (le_of_not_gt fun he => hj' (mem_filter.mpr ⟨hj,he⟩)) (a.nonneg _)
      rw [hz,zero_mul]
    _ ≤ _ := by
      rw [← sum_fiberwise_of_maps_to (s := T) (g := f) ht]
      refine sum_le_sum fun i _ => ?_
      let U := T.filter fun j => f j = i
      calc
        _ = ∑ j ∈ U, a.g i * spanLength z c (P j) t := by
          refine sum_congr rfl fun j hj => ?_
          rw [(mem_filter.mp hj).2]
        _ ≤ _ := by
          rw [← mul_sum]
          refine mul_le_mul_of_nonneg_left (fibre_span z c t U i P Q hsub hc ?_ hu) (a.nonneg _)
          intro j hj
          rw [← (mem_filter.mp hj).2]
          exact hs j

end NTL157.Node

#print axioms NTL157.Node.pixel_boxed
#print axioms NTL157.Node.fibre_span
#print axioms NTL157.Node.cells_bound
