import NTL157.NodePair

/-! Alternatives to a pair of faces. Use a pixel-width fallback if the
chosen face is ill-conditioned, or a separating wall to omit an empty bin. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

variable {D : Shape} {v : Table.Role} {c : Chart} {U : Moving} {l r : ℝ}

theorem constant_surface (w : Wts) (hw : Simplex w) (u x : ℝ) :
    surface w u (fun _ _ => x) = x := by
  have he : mix u x x = x := by unfold mix; ring
  simp only [surface,he,blend,← sum_mul,hw.2,one_mul]

theorem vacant (h : ∀ w z, Fold.Pivot D v w z → ∀ t, l < t → t < r →
    ∀ s, rayAt z c t s ∉ U z) : Box D v c l r U (fun _ _ => 0) := by
  intro w z hp t hl hr
  rw [constant_surface w hp.simple]
  exact spanLength_le z c t le_rfl fun a _ ha _ => (h w z hp t hl hr a ha).elim

theorem parallel_skip (f cap : AffineKey) (hw : Wall D v U f cap)
    (hl : gradient f c l = 0) (hr : gradient f c r = 0)
    (hn : ∀ i, slack D f cap i < 0) : Box D v c l r U (fun _ _ => 0) := by
  apply vacant
  intro w z hp t ht ht' s hs
  have he := face_bound hp.simple hp.point f cap c ht ht' s (hw w z hp _ hs)
  simp only [hl,hr,mix,mul_zero,add_zero,zero_mul] at he
  have hi : blend w (slack D f cap) < 0 := by
    have ex : ∃ i, 0 < w i := by
      by_contra! h
      have h' : ∑ i, w i ≤ 0 := sum_nonpos fun i _ => h i
      rw [hp.simple.2] at h'
      exact (by norm_num : ¬ (1:ℝ) ≤ 0) h'
    obtain ⟨i,hi⟩ := ex
    exact sum_neg' (fun j _ => mul_nonpos_of_nonneg_of_nonpos (hp.simple.1 j) (hn j).le)
      ⟨i,mem_univ i,mul_neg_of_pos_of_neg hi (hn i)⟩
  exact hi.not_ge he

theorem pixel_bound (i : Grid 160) (a b : ℝ) {z : ℝ × ℝ} {t : ℝ}
    (ha : inCell i (rayAt z c t a).1 (rayAt z c t a).2)
    (hb : inCell i (rayAt z c t b).1 (rayAt z c t b).2) : b-a ≤ 1/160 := by
  rcases c with ⟨x,y⟩
  cases x <;> cases y <;> norm_num [inCell,rayAt] at ha hb <;> linarith

theorem wide (i : Grid 160) (hi : ∀ w z, Fold.Pivot D v w z → ∀ q ∈ U z, inCell i q.1 q.2) :
    Box D v c l r U (fun _ _ => 1/160) := by
  intro w z hp t hl hr
  rw [constant_surface w hp.simple]
  refine spanLength_le z c t (by norm_num) fun a b ha hb => ?_
  exact pixel_bound (c := c) (z := z) (t := t) i a b (hi w z hp _ ha) (hi w z hp _ hb)

end NTL157.Node

#print axioms NTL157.Node.constant_surface
#print axioms NTL157.Node.vacant
#print axioms NTL157.Node.parallel_skip
#print axioms NTL157.Node.pixel_bound
#print axioms NTL157.Node.wide
