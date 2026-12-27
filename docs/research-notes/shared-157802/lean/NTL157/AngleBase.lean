import NTL157.TunePicture

/-! The numerator is the second coordinate of a slope index.
Every chart has positive second coordinate in the board convention. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open NoThreeLine GridLine Finset
open scoped Classical

abbrev Chart := Bool × Bool
abbrev Index := ℕ × ℕ

def slopes (n : ℕ) : Finset Index :=
  (Icc 1 n ×ˢ Icc 1 n).filter fun k => k.2 < k.1 ∧ k.1.Coprime k.2

def slope (k : Index) : ℝ := (k.2:ℝ) / k.1

def ray (c : Chart) (k : Index) : Dir :=
  let x : ℤ := if c.1 then k.1 else k.2
  (if c.2 then -x else x, if c.1 then k.2 else k.1)

def eligible (n : ℕ) (β : ℝ) :=
  (slopes n).filter fun k => (k.1:ℝ) ≤ (n:ℝ)^β

def primitive (n : ℕ) (β : ℝ) (f : ℝ → ℝ) :=
  ∑ k ∈ eligible n β, f (slope k) / (k.1:ℝ)^2

theorem mem_slopes {n : ℕ} {k : Index} :
    k ∈ slopes n ↔ 1 ≤ k.1 ∧ k.1 ≤ n ∧ 1 ≤ k.2 ∧ k.2 < k.1 ∧ k.1.Coprime k.2 := by
  simp only [slopes,mem_filter,mem_product,mem_Icc]
  constructor
  · rintro ⟨⟨ha,hb⟩,hc⟩; exact ⟨ha.1,ha.2,hb.1,hc⟩
  · rintro ⟨ha,hb,hc,hd,he⟩; exact ⟨⟨⟨ha,hb⟩,hc,hd.le.trans hb⟩,hd,he⟩

theorem slope_inside {n : ℕ} {k : Index} (h : k ∈ slopes n) :
    0 < slope k ∧ slope k < 1 := by
  obtain ⟨hp,_,hq,hl,_⟩ := mem_slopes.mp h
  unfold slope
  exact ⟨by positivity, (div_lt_one (by positivity : 0 < (k.1:ℝ))).mpr (by exact_mod_cast hl)⟩

end NTL157.Angle

#print axioms NTL157.Angle.mem_slopes
#print axioms NTL157.Angle.slope_inside
