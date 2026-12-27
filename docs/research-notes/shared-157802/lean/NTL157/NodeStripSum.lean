import NTL157.NodeStrip

/-! A per-slab maximum is needed only for triangles that meet the current
ray inside the clock cut. Empty intersections contribute zero. This
argument applies to the entire slope interval used by a strip certificate. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical
open Angle Knot Mirror Fold GridLine.Design

variable {v : Table.Role} {c : Chart} {t : ℝ} {z : ℝ × ℝ}

theorem slab_price (q : Tri) (m : ℝ) (hm : 0 ≤ m)
    (h : ∀ s, rayAt z c t s ∈ sharedZone v q z → actual.g q.1 ≤ m) :
    actual.g q.1 * spanLength z c (sharedZone v q z) t ≤ m * spanLength z c (openTri q) t := by
  have hb := tri_boxed q
  have hsub := shared_sub_tri v q z
  by_cases he : ∃ s, rayAt z c t s ∈ sharedZone v q z
  · obtain ⟨s,hs⟩ := he
    exact mul_le_mul (h s hs) (span_subset z c t hb hsub)
      (spanLength_nn z c t (fun p hp => hb p (hsub hp))) hm
  · have hn : spanLength z c (sharedZone v q z) t ≤ 0 :=
      spanLength_le z c t le_rfl fun s _ hs _ => (he ⟨s,hs⟩).elim
    exact (mul_nonpos_of_nonneg_of_nonpos (actual.nonneg q.1) hn).trans
      (mul_nonneg hm (spanLength_nn z c t hb))

theorem slab_weighted (J : Finset Tri) (M : Fin 160 → ℝ) (hn : ∀ i, 0 ≤ M i)
    (h : ∀ q : Tri, ∀ s, rayAt z c t s ∈ sharedZone v q z → actual.g q.1 ≤ M (slab c q)) :
    ∑ q ∈ J, actual.g q.1 * spanLength z c (sharedZone v q z) t ≤ (∑ i, M i) / 160 := by
  have ht : ∀ q ∈ J, slab c q ∈ (univ : Finset (Fin 160)) :=
    fun _ _ => mem_univ _
  rw [← sum_fiberwise_of_maps_to (s := J) (g := slab c) ht]
  calc
    _ ≤ ∑ i, M i * (1/160) := by
      refine sum_le_sum fun i _ => ?_
      calc
        _ ≤ ∑ q ∈ J.filter (fun q => slab c q = i), M i * spanLength z c (openTri q) t := by
          refine sum_le_sum fun q hq => slab_price q _ (hn i) ?_
          rw [← (mem_filter.mp hq).2]
          exact h q
        _ ≤ _ := by
          rw [← mul_sum]
          exact mul_le_mul_of_nonneg_left (slab_span z c t i _ fun _ h' => (mem_filter.mp h').2) (hn i)
    _ = _ := by rw [← sum_mul]; ring

theorem strip_bound {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ} {b : ℕ}
    (M : Fin 160 → ℝ) (hn : ∀ i, 0 ≤ M i) (hs : (∑ i, M i) / 160 ≤ (b:ℝ)/Fold.ticks)
    (h : ∀ w z, Fold.Pivot D v w z → ∀ t, l < t → t < r →
      ∀ q : Tri, ∀ s, rayAt z c t s ∈ sharedZone v q z → actual.g q.1 ≤ M (slab c q)) :
    Fold.Strip D v c l r b := by
  intro w z hp t hl hr
  rw [shared_sum z hp.role c t]
  exact (slab_weighted univ M hn (h w z hp t hl hr)).trans hs

end NTL157.Node

#print axioms NTL157.Node.slab_price
#print axioms NTL157.Node.slab_weighted
#print axioms NTL157.Node.strip_bound
