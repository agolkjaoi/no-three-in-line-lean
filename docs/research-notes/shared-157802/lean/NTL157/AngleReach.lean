import NTL157.AngleSheet
import NTL157.AngleGroups
import NTL157.AngleCharts

/-! Reaching every board predecessor suffices. Additional hits and
endpoints are allowed if the sheet still satisfies its chord bounds.
The two chart signs use the signed line index of the board direction. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Tune GridLine NoThreeLine Finset
open scoped Classical

variable {n u : ℕ}

def Reaches (p : Picture n) (v : Pieces u) (x : Grid n) (c : Chart)
    (i : Fin u) (S : Sheet n) : Prop :=
  ∀ k ∈ slopes n, ∀ y ∈ crowd p v x (ray c k) i,
    S.hit (slope k) (idx x (ray c k) y * (k.1:ℤ))

namespace Reaches

variable {p : Picture n} {v : Pieces u} {x : Grid n} {c : Chart}
    {i j : Fin u} {S T : Sheet n}

theorem bound (h : Reaches p v x c i S) {k : Index} (hk : k ∈ slopes n) :
    count p v x (ray c k) i ≤ S.F (slope k) / k.1 + 1/(n:ℝ) := by
  have sub : crowd p v x (ray c k) i ⊆ line x (ray c k) := by
    intro y hy
    exact (mem_erase.mp (mem_filter.mp (mem_filter.mp hy).1).1).2
  have hn : 1 ≤ n := Nat.zero_lt_of_lt x.1.isLt
  have hi := slope_inside hk
  unfold count
  rw [← card_image_of_injOn ((index_inj x (ray c k)).mono sub)]
  refine thin hn (mem_slopes.mp hk).1 (S.hit (slope k)) (S.along _ hi.1 hi.2) _ ?_
  intro r hr
  obtain ⟨y,hy,rfl⟩ := mem_image.mp hr
  refine ⟨mem_Ico.mpr ?_, h k hk y hy⟩
  have he : (idx x (ray c k) y * (k.1:ℤ)).natAbs < n := by
    rw [Int.natAbs_mul,Int.natAbs_natCast,← ray_height c hk]
    exact GridLine.length (spec (sub hy))
  omega

private theorem expand {a b : ℝ} (ha : a ≤ 2) (hb : b ≤ 2) (n r : ℕ) :
    (a/r+1/(n:ℝ)) * (b/r+1/(n:ℝ)) ≤
      a*b/(r:ℝ)^2 + (4 / ((n:ℝ)*r) + 1 / (n:ℝ)^2) := by
  calc
    _ = a*b/(r:ℝ)^2 + ((a+b) / ((n:ℝ)*r) + 1 / (n:ℝ)^2) := by ring
    _ ≤ _ := add_le_add le_rfl (add_le_add
      (div_le_div_of_nonneg_right (by linarith only [ha,hb]) (by positivity)) le_rfl)

theorem pair (h : Reaches p v x c i S) (g : Reaches p v x c j T) (β : ℝ) :
    (∑ k ∈ slopes n, if (k.1:ℝ) ≤ (n:ℝ)^β then
      count p v x (ray c k) i * count p v x (ray c k) j else 0) ≤
      primitive n β (fun t => S.F t * T.F t) + 5 := by
  have hn : 1 ≤ n := Nat.zero_lt_of_lt x.1.isLt
  refine le_trans ?_ (add_le_add le_rfl (rounding hn))
  rw [primitive,eligible,sum_filter,← sum_add_distrib]
  refine sum_le_sum fun k hk => ?_
  by_cases hβ : (k.1:ℝ) ≤ (n:ℝ)^β
  · rw [if_pos hβ,if_pos hβ]
    have hf := S.F_bounds (slope k)
    have hb := g.bound hk
    exact (mul_le_mul (h.bound hk) hb (by unfold count; positivity)
      (add_nonneg (div_nonneg hf.1 (Nat.cast_nonneg _)) (by positivity))).trans
        (expand hf.2 (T.F_bounds _).2 n k.1)
  · rw [if_neg hβ,if_neg hβ]
    positivity

end Reaches

end NTL157.Angle

#print axioms NTL157.Angle.Reaches.bound
#print axioms NTL157.Angle.Reaches.pair
