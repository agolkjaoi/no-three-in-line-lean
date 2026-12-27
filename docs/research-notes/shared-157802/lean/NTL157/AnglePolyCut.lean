import NTL157.AngleReal

/-! The extension sends a board centre to its original index coordinates.
A lexicographic test keeps the open half-space together with a convex
condition on its boundary. This includes strict and weak faces. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Tune NoThreeLine GridLine.Design

def extendKey (n : ℕ) (f : AffineKey) (z : ℝ × ℝ) : ℝ :=
  f.X * (n*z.1 - 1/2) + f.Y * (n*z.2 - 1/2) + f.Z

def cutFace (n : ℕ) (f : Face) (z : ℝ × ℝ) : Prop :=
  extendKey n f.key z < f.bound ∨ (extendKey n f.key z = f.bound ∧ f.strict = false)

def cutPrior (n : ℕ) (z : ℝ × ℝ) : List AffineKey → List ℝ → Prop
  | f::fs, b::bs => extendKey n f z < b ∨ (extendKey n f z = b ∧ cutPrior n z fs bs)
  | _, _ => False

private theorem cut_convex (n : ℕ) (f : AffineKey) (b : ℝ) {P : ℝ × ℝ → Prop}
    (h : Convex ℝ {z | P z}) :
    Convex ℝ {z | extendKey n f z < b ∨ (extendKey n f z = b ∧ P z)} := by
  intro x hx y hy u w hu hw hsum
  rcases hu.eq_or_lt with he | hu
  · have hw' : w = 1 := by linarith only [he,hsum]
    simpa only [← he,hw',zero_smul,one_smul,zero_add] using hy
  rcases hw.eq_or_lt with he | hw
  · have hu' : u = 1 := by linarith only [he,hsum]
    simpa only [← he,hu',zero_smul,one_smul,add_zero] using hx
  simp only [Set.mem_setOf_eq] at hx hy ⊢
  have hv : extendKey n f (u • x + w • y) = u*extendKey n f x + w*extendKey n f y := by
    have he : w = 1-u := by linarith only [hsum]
    simp [extendKey,he]
    ring
  have hb : u*b + w*b = b := by rw [← add_mul, hsum, one_mul]
  rw [hv]
  rcases hx with hx|⟨ex,px⟩
  · have hl : extendKey n f y ≤ b := hy.elim le_of_lt (fun g => g.1.le)
    exact Or.inl ((add_lt_add_of_lt_of_le (mul_lt_mul_of_pos_left hx hu)
      (mul_le_mul_of_nonneg_left hl hw.le)).trans_eq hb)
  rcases hy with hy | ⟨ey,py⟩
  · rw [ex]
    exact Or.inl ((add_lt_add_right (mul_lt_mul_of_pos_left hy hw) _).trans_eq hb)
  · rw [ex,ey]
    exact Or.inr ⟨hb,h px py hu.le hw.le hsum⟩

theorem cutFace_convex (n : ℕ) (f : Face) : Convex ℝ {z | cutFace n f z} :=
  cut_convex n f.key f.bound (P := fun _ => f.strict = false) (fun _ hx _ _ _ _ _ _ _ => hx)

theorem cutPrior_convex (n : ℕ) (fs : List AffineKey) (bs : List ℝ) :
    Convex ℝ {z | cutPrior n z fs bs} := by
  induction fs generalizing bs with
  | nil => simp [cutPrior,convex_empty]
  | cons f fs ih =>
    cases bs with
    | nil => simp [cutPrior,convex_empty]
    | cons b bs => exact cut_convex n f b (P := fun z => cutPrior n z fs bs) (ih bs)

end NTL157.Angle

#print axioms NTL157.Angle.cutFace_convex
#print axioms NTL157.Angle.cutPrior_convex
