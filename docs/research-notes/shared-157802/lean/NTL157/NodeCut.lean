import NTL157.NodeSlope
import NTL157.NodeClip

/-! A pair of signed rows is added before interpolation. Only on the fine
interval is the resulting affine bound clipped at zero and rounded up. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Node
open Tune NoThreeLine GridLine Finset
open scoped Classical

open Angle Knot Mirror Fold GridLine.Design

def cutSheet (X : Signed) (k m : ℕ) (τ : ℝ) : Sheet :=
  fun i e => (clipped (X i 0) (X i 1) (k+e.val) m:ℝ)/τ

theorem cut_nonneg (X : Signed) (k m : ℕ) {τ : ℝ} (ht : 0 < τ)
    {w : Wts} (hw : Simplex w) {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1) :
    0 ≤ surface w u (cutSheet X k m τ) := by
  unfold surface blend
  refine sum_nonneg fun i _ => mul_nonneg (hw.1 i) ?_
  have h (e) : 0 ≤ cutSheet X k m τ i e := div_nonneg (Nat.cast_nonneg _) ht.le
  exact add_nonneg (mul_nonneg (sub_nonneg.mpr hu') (h 0)) (mul_nonneg hu (h 1))

theorem nested_mix (x y a b u : ℝ) :
    mix (mix u a b) x y = mix u (mix a x y) (mix b x y) := by
  unfold mix
  ring

theorem cut_majorant (X : Signed) {k m : ℕ} (hk : k < m) {τ : ℝ} (ht : 0 < τ)
    {w : Wts} (hw : Simplex w) {u : ℝ} (hu : 0 ≤ u) (hu' : u ≤ 1) :
    surface w (subpos k m u) (unscale X τ) ≤ surface w u (cutSheet X k m τ) := by
  unfold surface blend
  refine sum_le_sum fun i _ => mul_le_mul_of_nonneg_left ?_ (hw.1 i)
  simp only [subpos,nested_mix]
  exact mix_ge hu hu' (clip_scaled (X i 0) (X i 1) hk.le (by omega) ht)
    (clip_scaled (X i 0) (X i 1) (Nat.succ_le_of_lt hk) (by omega) ht)

def joined (X Y : Signed) : Signed := fun i e => X i e + Y i e

theorem surface_joined (w : Wts) (u : ℝ) (X Y : Signed) (τ : ℝ) :
    surface w u (unscale X τ) + surface w u (unscale Y τ) =
      surface w u (unscale (joined X Y) τ) := by
  unfold surface blend
  rw [← sum_add_distrib]
  refine sum_congr rfl fun i _ => ?_
  simp only [unscale,joined,mix,Int.cast_add]
  ring

end NTL157.Node

#print axioms NTL157.Node.cut_nonneg
#print axioms NTL157.Node.nested_mix
#print axioms NTL157.Node.cut_majorant
#print axioms NTL157.Node.surface_joined
