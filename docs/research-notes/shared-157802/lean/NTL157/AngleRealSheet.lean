import Mathlib.Analysis.Convex.Basic
import NTL157.AngleSheet
import NTL157.TuneSpan

/-! A convex piece yields a radial sheet. In each coordinate of the chart
separately the parametrization is affine, including at the origin. -/
set_option autoImplicit false
noncomputable section
namespace NTL157.Angle
open Tune NoThreeLine

variable {n : ℕ}

def point (x : Grid n) (c : Chart) (t s : ℝ) : ℝ × ℝ :=
  (centre x.1 + s * (if c.2 then -1 else 1) * (if c.1 then 1 else t),
   centre x.2 + s * (if c.1 then t else 1))

structure Region (x : Grid n) (c : Chart) where
  set : Set (ℝ × ℝ)
  convex : Convex ℝ set
  chord : ℝ → ℝ
  nn : ∀ t, 0 < t → t < 1 → 0 ≤ chord t
  span : ∀ t, 0 < t → t < 1 → ∀ a b, point x c t a ∈ set → point x c t b ∈ set →
    b-a ≤ chord t

variable {x : Grid n} {c : Chart}

private theorem convex_between {s : Set (ℝ × ℝ)} (hs : Convex ℝ s) (f : ℝ → ℝ × ℝ)
    (hf : ∀ a b u : ℝ, u • f a + (1-u) • f b = f (u*a + (1-u)*b))
    {a b d : ℝ} (hab : a ≤ b) (hbd : b ≤ d) (ha : f a ∈ s) (hd : f d ∈ s) : f b ∈ s := by
  obtain ⟨u,v,hu,hv,he,hb⟩ := Icc_subset_segment (show b ∈ Set.Icc a d from ⟨hab,hbd⟩)
  have hm := hs ha hd hu hv he
  have hv' : v = 1-u := by linarith only [he]
  subst v
  rw [smul_eq_mul, smul_eq_mul] at hb
  rw [hf,hb] at hm
  exact hm

def Region.sheet (r : Region x c) : Sheet n where
  hit t j := point x c t ((j:ℝ)/n) ∈ r.set
  chord := r.chord
  nn := r.nn
  across j := by
    intro a b d _ hab hbd _ ha hd
    refine convex_between r.convex (fun t => point x c t ((j:ℝ)/n)) ?_ hab hbd ha hd
    intro t z u
    apply Prod.ext <;> simp [point] <;> split_ifs <;> ring
  along t _ _ i j k hij hjk hi hk := by
    have ha : (i:ℝ)/n ≤ (j:ℝ)/n :=
      div_le_div_of_nonneg_right (by exact_mod_cast hij) (Nat.cast_nonneg _)
    have hb : (j:ℝ)/n ≤ (k:ℝ)/n :=
      div_le_div_of_nonneg_right (by exact_mod_cast hjk) (Nat.cast_nonneg _)
    refine convex_between r.convex (point x c t) ?_ ha hb hi hk
    intro a b u
    apply Prod.ext <;> simp [point] <;> split_ifs <;> ring
  span t ht ht' j k hj hk := by
    have hn : 0 < (n:ℝ) := Nat.cast_pos.mpr (Nat.zero_lt_of_lt x.1.isLt)
    have h := r.span t ht ht' ((j:ℝ)/n) ((k:ℝ)/n) hj hk
    rwa [← sub_div, div_le_iff₀ hn, mul_comm (r.chord t)] at h

end NTL157.Angle

#print axioms NTL157.Angle.Region.sheet
