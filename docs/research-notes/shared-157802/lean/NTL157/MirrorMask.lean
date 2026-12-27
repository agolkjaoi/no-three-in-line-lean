import NTL157.MirrorShape

/-! The vertex test may retain a band touching the lower threshold.
Every band realized in the closed triangle is retained, even when its
witness is on an edge or the triangle is degenerate. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Mirror
open Angle Knot GridLine.Design Finset
open scoped Classical

def mask (D : Shape) (f : AffineKey) (j : Fin 4) : Prop :=
  let low := fun k : Fin 3 => ∃ i, cut k ≤ evalKey f (D.vertex i)
  let high := fun k : Fin 3 => ∃ i, evalKey f (D.vertex i) < cut k
  if j.val = 0 then high 0 else
  if j.val = 1 then low 0 ∧ high 1 else
  if j.val = 2 then low 1 ∧ high 2 else low 2

theorem eval_atW (D : Shape) (f : AffineKey) (b : Fin 3 → ℝ) (hs : ∑ i, b i = 1) :
    evalKey f (D.atW b) = ∑ i, b i * evalKey f (D.vertex i) := by
  calc
    _ = ∑ i, (f.X * (b i * D.x i) + f.Y * (b i * D.y i) + b i * f.Z) := by
      rw [sum_add_distrib,sum_add_distrib,← mul_sum,← mul_sum,← sum_mul,hs,one_mul]
      rfl
    _ = _ := by
      refine sum_congr rfl fun i _ => ?_
      simp only [evalKey,Shape.vertex]
      ring

theorem mask_cover (D : Shape) (f : AffineKey) (j : Fin 4) (z : ℝ × ℝ)
    (h : D.has z) (hwin : window j (evalKey f z)) : mask D f j := by
  obtain ⟨b,⟨hb,hs⟩,rfl⟩ := h
  have below (k : Fin 3) (hv : evalKey f (D.atW b) < cut k) :
      ∃ i, evalKey f (D.vertex i) < cut k := by
    by_contra he
    apply (not_le.mpr hv)
    rw [eval_atW D f b hs]
    calc
      cut k = ∑ i, b i * cut k := by rw [← sum_mul,hs,one_mul]
      _ ≤ _ := sum_le_sum fun i _ =>
        mul_le_mul_of_nonneg_left (le_of_not_gt (fun hi => he ⟨i,hi⟩)) (hb i)
  have above (k : Fin 3) (hv : cut k < evalKey f (D.atW b)) :
      ∃ i, cut k ≤ evalKey f (D.vertex i) := by
    by_contra he
    apply (not_le.mpr hv)
    rw [eval_atW D f b hs]
    calc
      _ ≤ ∑ i, b i * cut k := sum_le_sum fun i _ =>
        mul_le_mul_of_nonneg_left (le_of_not_gt (fun hi => he ⟨i,hi.le⟩)) (hb i)
      _ = cut k := by rw [← sum_mul,hs,one_mul]
  fin_cases j
  · exact below 0 hwin
  · exact ⟨above 0 hwin.1,below 1 hwin.2⟩
  · exact ⟨above 1 hwin.1,below 2 hwin.2⟩
  · exact above 2 hwin

end NTL157.Mirror

#print axioms NTL157.Mirror.eval_atW
#print axioms NTL157.Mirror.mask_cover
