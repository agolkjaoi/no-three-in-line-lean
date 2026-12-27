import NTL157.TilingBudget
import NTL157.LabelDomains

/-! # D5. A structural tiling proves the main-domain comparison

A skipped code has zero price. The stitched pieces need only cover
the remaining codes in the chosen set. The resulting inequality holds
for every integer intercept and phase, without excluding any draw.
-/
set_option autoImplicit false
noncomputable section
namespace NTL157.GridLine.Design.Labels
open Finset NoThreeLine
open scoped Classical

variable {n M P : ℕ} [Fact M.Prime] {E : Type}
    {a : Design n (2001*M*P) M E} {l : Labels a} {x : Grid n}
    {s : Shift.Batch} {W : Fin s.k → Dir}

namespace Tiling
variable (h : l.Tiling x s W) (hs : s.Checks M (a.site x).radius)
include h hs

variable (b : Short.Batch)

theorem tile_cost (j : Fin s.k) (z : ℤ) (θ : ZMod M) :
    (∑ c ∈ s.tile W j, l.term b x c z θ) ≤
      (s.piece j).cost (s.rule (s.key j)) z θ := by
  rw [s.sum_tile W hs,Shift.Piece.cost,mul_sum]
  refine sum_le_sum fun i hi => ?_
  have hm : (s.piece j).signedCode (W j) i ∈ s.tile W j := mem_image_of_mem _ hi
  exact (h.match_data j _ hm).term_le ((s.piece j).positive (hs.fits j) hi).1 b z θ

theorem cost (z : ℤ) (θ : ZMod M) :
    (∑ c ∈ s.tiles W, l.term b x c z θ) ≤ s.cost z θ := by
  rw [Shift.Batch.tiles,sum_biUnion h.disjoint]
  exact sum_le_sum fun j _ => h.tile_cost hs b j z θ

theorem main {S : Finset Code}
    (cover : ∀ c ∈ S, l.Skip x b (a.tag x c) ∨ c ∈ s.tiles W)
    (z : ℤ) (θ : ZMod M) :
    (∑ c ∈ S, l.term b x c z θ) ≤ s.cost z θ := by
  refine le_trans ?_ (h.cost hs b z θ)
  let U := S.filter fun c => c ∈ s.tiles W
  have hsub : U ⊆ s.tiles W := fun c hc => (mem_filter.mp hc).2
  refine le_trans ?_ (sum_le_sum_of_subset_of_nonneg hsub (fun _ _ _ =>
    l.term_nn b x _ z θ))
  unfold U
  rw [sum_filter]
  refine sum_le_sum fun c hc => ?_
  split
  · exact le_rfl
  · rename_i hm
    rw [term,kernel,if_pos ((cover c hc).resolve_right hm),mul_zero]

theorem domains {I : Finset Code} (sub : I ⊆ a.codes x)
    (safe : ∀ c ∈ I, 8 < c.1 ∨ l.Covered x b (a.tag x c))
    (cover : ∀ c ∈ a.codes x \ I, l.Skip x b (a.tag x c) ∨ c ∈ s.tiles W) :
    l.Domains b s x I :=
  ⟨sub,safe,fun z _ θ => h.main hs b cover z θ⟩

end Tiling

end NTL157.GridLine.Design.Labels

#print axioms NTL157.GridLine.Design.Labels.Tiling.tile_cost
#print axioms NTL157.GridLine.Design.Labels.Tiling.cost
#print axioms NTL157.GridLine.Design.Labels.Tiling.main
#print axioms NTL157.GridLine.Design.Labels.Tiling.domains
