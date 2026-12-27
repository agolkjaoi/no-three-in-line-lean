import NTL157.DiscountTarget
import NTL157.TuneInput
import NTL157.TuneMod

/-! A symmetric height cutoff charges each unordered pair once.
The two orientations give identical coefficients even when only
one endpoint has the label of the pivot. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Tune
open Finset NoThreeLine GridLine
open scoped Classical

theorem discount_swap (v i j : Table.Role) :
    Table.discount v i j = Table.discount v j i := by
  unfold Table.discount
  by_cases h : Table.group i = Table.group j
  · simp only [h,if_true,min_comm (Table.width i)]
  · simp only [if_neg h,if_neg (Ne.symm h),min_comm (Table.width i)]

def lineRisk {n : ℕ} (x : Grid n) (d : Dir) (S : Finset (Grid n))
    (f : Grid n → ℝ) (r : Grid n → Table.Role) :=
  (∑ y ∈ S, ∑ z ∈ S, if y ≠ z ∧ (ht d:ℝ) ≤
    (n:ℝ)^(1-(Table.discount (r x) (r y) (r z):ℝ)/Table.F) then f y*f z else 0)/2

variable {n : ℕ} {x : Grid n} {d : Dir}

theorem lineRisk_oriented {S : Finset (Grid n)} (h : S ⊆ line x d)
    (f : Grid n → ℝ) (r : Grid n → Table.Role) :
    lineRisk x d S f r =
      ∑ p ∈ oriented x d S, if (ht d:ℝ) ≤
        (n:ℝ)^(1-(Table.discount (r x) (r p.1) (r p.2):ℝ)/Table.F)
        then f p.1*f p.2 else 0 := by
  let b (y z : Grid n) := (ht d:ℝ) ≤
    (n:ℝ)^(1-(Table.discount (r x) (r y) (r z):ℝ)/Table.F)
  let g (y z : Grid n) := if y ≠ z ∧ front x d y z then
    (if b y z then f y*f z else 0) else 0
  have split (y) (hy : y ∈ S) (z) (hz : z ∈ S) :
      (if y ≠ z ∧ b y z then f y*f z else 0) = g y z + g z y := by
    by_cases he : y = z
    · simp [he,g]
    have hb : b z y = b y z := by unfold b; rw [discount_swap (r x) (r z) (r y)]
    have iff := front_iff (h hy) (h hz) he
    by_cases hf : front x d y z
    · simp [g,he,Ne.symm he,hf,iff.mp hf]
    · have hr : front x d z y := by by_contra hh; exact hf (iff.mpr hh)
      simp [g,he,Ne.symm he,hf,hr,hb,mul_comm]
  rw [oriented,sum_filter,sum_product]
  change (∑ y ∈ S, ∑ z ∈ S, if y ≠ z ∧ b y z then f y*f z else 0)/2 =
    ∑ y ∈ S, ∑ z ∈ S, g y z
  have hh : (∑ y ∈ S, ∑ z ∈ S, if y ≠ z ∧ b y z then f y*f z else 0) =
      ∑ y ∈ S, ∑ z ∈ S, (g y z + g z y) :=
    sum_congr rfl fun y hy => sum_congr rfl fun z hz => split y hy z hz
  rw [hh]
  simp only [sum_add_distrib]
  rw [sum_comm (f := fun y z => g z y)]
  ring

end NTL157.Tune

#print axioms NTL157.Tune.discount_swap
#print axioms NTL157.Tune.lineRisk_oriented
