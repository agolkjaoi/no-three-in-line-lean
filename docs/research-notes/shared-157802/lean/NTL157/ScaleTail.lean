import NTL157.LineTransfer
import NTL157.Handoff

/-! One upper tail of the original mean suffices. The threshold includes
the original low-direction risk. This avoids supplying an independent
high-risk budget or separate deterministic and exceptional charges. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Plane.Plan
open Finset NoThreeLine
open scoped Classical

variable {n L M : ℕ} [Fact M.Prime] [NeZero L] {E I : Type} [Fintype E]
    (p : Plan n L E (ZMod M) I) (x : Grid n)

def Tail (B : ℝ) : Prop :=
  p.outer x (fun u z => if B < p.originalMean x u z then 1 else 0) ≤
    p.size x * (tol/6)

theorem tail_nonneg [Nonempty E] {B : ℝ} (h : p.Tail x B) : 0 ≤ B := by
  have hw : 0 < ((p.site x).window.card:ℝ) := by
    by_contra! hc
    have ht := congrArg (fun t : ℝ => t * (p.site x).gain)
      (le_antisymm hc (Nat.cast_nonneg _))
    rw [(p.site x).window_gain,zero_mul] at ht
    exact (Nat.cast_pos.mpr (Fintype.card_pos (α := ZMod L)) : (0:ℝ) < _).ne' ht
  have hs : 0 < p.size x := mul_pos hw (Nat.cast_pos.mpr Fintype.card_pos)
  have hn (u : ZMod L) (z : E) : 0 ≤ p.originalMean x u z := by
    refine sum_nonneg fun i _ => div_nonneg (sum_nonneg fun v _ => ?_) (Nat.cast_nonneg _)
    have h0 := ((p.ray x i).bounds (p.site x) p.lift p.site 1 u z v).1
    exact le_trans h0 (min_le_left _ _)
  by_contra! hb
  have ht (u : ZMod L) (z : E) := lt_of_lt_of_le hb (hn u z)
  have ha : p.size x ≤ p.size x * (tol/6) := by
    unfold Tail outer at h
    simpa only [if_pos (ht _ _),sum_const,card_univ,nsmul_eq_mul,mul_one,size] using h
  exact (not_le_of_gt (mul_lt_of_lt_one_right hs (by norm_num [tol]))) ha

theorem tail_input (ht : 0 < p.T x) (h : p.Tail x (p.B x)) :
    p.MeanInput tol x := by
  refine ⟨fun u z => p.B x < p.originalMean x u z,fun _ _ => 0,0,ht,
    fun _ _ _ => le_rfl,?_,?_⟩
  · intro u _ z hz
    simpa only [add_zero] using le_of_not_gt hz
  · have zero : p.outer x (fun _ _ => 0) = 0 := by simp [outer]
    rw [zero,zero_add,sub_zero]
    exact mul_le_mul_of_nonneg_left h ht.le

end NTL157.Plane.Plan

#print axioms NTL157.Plane.Plan.tail_nonneg
#print axioms NTL157.Plane.Plan.tail_input
