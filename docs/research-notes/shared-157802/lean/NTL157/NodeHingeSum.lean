import NTL157.NodeGroup
import NTL157.NodeHinge

/-! Connection to the mixed pass. The omitted group must have a valid
signed-knot decomposition in units of the chosen scale. The endpoint and
slope corrections then supply its entire sheet. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def bulkSheet (k : ℕ) (V : Ends) (d : ℝ) : Sheet :=
  fun i e => correctedInt k V i e / d

theorem bulk_surface (w : Wts) (u : ℝ) (k : ℕ) (V : Ends) (d : ℝ) :
    surface w u (bulkSheet k V d) = surface w u (correctedInt k V) / d := by
  unfold surface blend bulkSheet
  simp only [div_eq_mul_inv,sum_mul]
  refine sum_congr rfl fun i _ => ?_
  unfold mix
  ring

variable {ι κ : Type} [DecidableEq ι]
    {D : Shape} {v : Table.Role} {c : Chart} {l r : ℝ}

theorem group_of_hinges (I S : Finset ι) (g : ι → ℝ) (R : ι → ℝ × ℝ → Set (ℝ × ℝ))
    (K : Finset κ) (m : κ → ℝ) (active : κ → Bool) (E : κ → Sheet)
    {k : ℕ} (hk : 0 < k) {d : ℝ} (hd : 0 < d) (V : Ends)
    (hx : ∀ i, hingeSum K m active E i 0 ≤ (k:ℝ)*V i 0)
    (hy : ∀ i, hingeSum K m active E i 1 ≤ ((k:ℝ)+1)*V i 1)
    (h : ∀ w z, Fold.Pivot D v w z → ∀ t, l < t → t < r →
      ∑ j ∈ I.filter (fun j => j ∉ S), g j * spanLength z c (R j z) t ≤
        (∑ j ∈ K, m j * max 0 (surface w (unitAt l r t) (E j))) /
          ((k:ℝ)+unitAt l r t) / d) :
    GroupBound D v c l r I S g R (bulkSheet k V d) := by
  intro w z hp t hl hr
  obtain ⟨hu,hu'⟩ := unit_range hl hr
  rw [bulk_surface]
  exact (h w z hp t hl hr).trans (div_le_div_of_nonneg_right
    (hinge_integer K m active E w hp.simple hk hu hu' V hx hy) hd.le)

end NTL157.Node

#print axioms NTL157.Node.bulk_surface
#print axioms NTL157.Node.group_of_hinges
