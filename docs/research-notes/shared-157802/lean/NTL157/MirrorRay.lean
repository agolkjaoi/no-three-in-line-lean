import NTL157.AngleLength

/-! The signed radial parameter reverses on the two negative charts.
Reversing the order of the two witnesses preserves their difference. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle

def flipChart : Chart ≃ Chart where
  toFun c := (!c.1,c.2)
  invFun c := (!c.1,c.2)
  left_inv c := by simp
  right_inv c := by simp

def pull (V : Set (ℝ × ℝ)) := {w : ℝ × ℝ | w.swap ∈ V}

variable (z : ℝ × ℝ) (c : Chart) (t : ℝ)

theorem swap_ray (s : ℝ) :
    (rayAt z c t s).swap = rayAt z.swap (flipChart c) t (if c.2 then -s else s) := by
  rcases c with ⟨i,j⟩
  cases i <;> cases j <;> simp [rayAt,flipChart]

theorem pull_lengths (V : Set (ℝ × ℝ)) :
    lengths z c (pull V) t = lengths z.swap (flipChart c) V t := by
  unfold lengths
  congr 1
  ext d
  simp only [Set.mem_setOf_eq,pull,swap_ray]
  cases c.2
  · simp
  · simp only [if_true]
    constructor <;> rintro ⟨a,b,ha,hb,rfl⟩
    · exact ⟨-b,-a,hb,ha,by ring⟩
    · exact ⟨-b,-a,by simpa only [neg_neg] using hb,by simpa only [neg_neg] using ha,by ring⟩

theorem pull_span (V : Set (ℝ × ℝ)) :
    spanLength z c (pull V) t = spanLength z.swap (flipChart c) V t := by
  simp only [spanLength,pull_lengths]

end NTL157.Mirror

#print axioms NTL157.Mirror.swap_ray
#print axioms NTL157.Mirror.pull_lengths
#print axioms NTL157.Mirror.pull_span
